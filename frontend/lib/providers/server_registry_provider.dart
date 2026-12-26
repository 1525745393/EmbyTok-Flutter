// 服务器注册表：多服务器统一管理（Emby / Plex / 群晖 Audio Station）
//
// - ServerProfile：服务器配置（不含密码，密码按 server_password_<id> 存安全存储）
// - ServerRegistryNotifier：列表 CRUD + 激活 + 默认 + 内外网地址
// - 网络模式：auto（内网优先）/ internal / external，resolveUrl() 统一解析
//
// 设计：不重写 authProvider / synologyAuthProvider 的会话逻辑，
// 注册表只负责「配置管理」，激活切换时由调用方用凭据调对应登录。

import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../utils/logger.dart';
import 'auth_provider.dart' show secureStorageProvider;
import 'service_mode_provider.dart' show AppServiceMode;

/// 服务器类型（与服务模式正交：服务模式决定首页内容，类型决定登录协议）
enum ServerKind {
  emby('Emby', 'emby'),
  jellyfin('Jellyfin', 'jellyfin'),
  plex('Plex', 'plex'),
  synology('群晖音乐', 'synology');

  const ServerKind(this.label, this.storageValue);

  final String label;
  final String storageValue;

  static ServerKind fromStorage(String? value) {
    return switch (value) {
      'plex' => ServerKind.plex,
      'jellyfin' => ServerKind.jellyfin,
      'synology' => ServerKind.synology,
      _ => ServerKind.emby,
    };
  }
}

/// 网络模式：地址选择策略
enum NetworkMode {
  auto('自动', 'auto'),
  internal('内网', 'internal'),
  external('外网', 'external');

  const NetworkMode(this.label, this.storageValue);

  final String label;
  final String storageValue;

  static NetworkMode fromStorage(String? value) {
    return switch (value) {
      'internal' => NetworkMode.internal,
      'external' => NetworkMode.external,
      _ => NetworkMode.auto,
    };
  }
}

/// 类型 → 默认服务归属的兜底映射。
///
/// 归属与类型正交、可在表单内独立修改；此映射仅用于：新增条目未指定归属时
/// 的默认值，以及旧版本/损坏 JSON 缺少归属字段时的迁移兜底。
AppServiceMode defaultServiceForKind(ServerKind kind) =>
    kind == ServerKind.synology ? AppServiceMode.music : AppServiceMode.video;

/// 解析持久化归属值；非法/缺失时按类型兜底。
AppServiceMode _resolveService(String? value, ServerKind kind) {
  if (value == AppServiceMode.music.storageValue) return AppServiceMode.music;
  if (value == AppServiceMode.video.storageValue) return AppServiceMode.video;
  return defaultServiceForKind(kind);
}

/// 服务器配置条目
class ServerProfile {

  const ServerProfile({
    required this.id,
    required this.kind,
    required this.name,
    required this.url,
    this.internalUrl,
    this.externalUrl,
    required this.username,
    this.networkMode = NetworkMode.auto,
    this.isDefault = false,
    required this.lastUsed,
    this.libraryIds = const <String>[],
    this.service = AppServiceMode.video,
  });

  factory ServerProfile.fromJson(Map<String, dynamic> json) {
    final kind = ServerKind.fromStorage(json['kind'] as String?);
    return ServerProfile(
      id: json['id'] as String? ?? '',
      kind: kind,
      name: json['name'] as String? ?? '',
      url: json['url'] as String? ?? '',
      internalUrl: json['internalUrl'] as String?,
      externalUrl: json['externalUrl'] as String?,
      username: json['username'] as String? ?? '',
      networkMode: NetworkMode.fromStorage(json['networkMode'] as String?),
      isDefault: json['isDefault'] as bool? ?? false,
      lastUsed: DateTime.tryParse(json['lastUsed'] as String? ?? '') ??
          DateTime.now(),
      libraryIds:
          (json['libraryIds'] as List?)?.whereType<String>().toList() ??
              const <String>[],
      service: _resolveService(json['service'] as String?, kind),
    );
  }
  final String id;
  final ServerKind kind;

  /// 显示名称（如「家里的 Emby」）
  final String name;

  /// 主地址（必填，也是 auto 模式下内网优先的兜底）
  final String url;

  /// 内网地址（可选，auto 模式优先使用）
  final String? internalUrl;

  /// 外网地址（可选，external 模式使用）
  final String? externalUrl;

  final String username;
  final NetworkMode networkMode;
  final bool isDefault;
  final DateTime lastUsed;

  /// 该服务器记忆的媒体库 ID（媒体库多选变更时写回，切换激活服务器时恢复）
  final List<String> libraryIds;

  /// 服务归属：视频服务 / 音乐服务。与类型正交、可在表单内独立修改，
  /// 决定登录/切换后进入的首页模式，以及弹窗按当前模式过滤的口径。
  final AppServiceMode service;

  /// 按网络模式解析实际连接地址（auto：内网优先，无内网地址用主地址）
  /// 同时防御性补全 http:// 协议（用户可能只填 IP/主机名）
  String resolveUrl() {
    final raw = switch (networkMode) {
      NetworkMode.internal => (internalUrl?.isNotEmpty ?? false)
          ? internalUrl!
          : url,
      NetworkMode.external => (externalUrl?.isNotEmpty ?? false)
          ? externalUrl!
          : url,
      NetworkMode.auto => (internalUrl?.isNotEmpty ?? false) ? internalUrl! : url,
    };
    return _ensureScheme(raw);
  }

  /// auto 模式下的候选地址列表（内网优先，外网兜底）
  List<String> resolveCandidates() {
    final list = <String>[];
    switch (networkMode) {
      case NetworkMode.internal:
        if (internalUrl?.isNotEmpty ?? false) list.add(_ensureScheme(internalUrl!));
        list.add(_ensureScheme(url));
        break;
      case NetworkMode.external:
        if (externalUrl?.isNotEmpty ?? false) list.add(_ensureScheme(externalUrl!));
        list.add(_ensureScheme(url));
        break;
      case NetworkMode.auto:
        if (internalUrl?.isNotEmpty ?? false) list.add(_ensureScheme(internalUrl!));
        if (externalUrl?.isNotEmpty ?? false) list.add(_ensureScheme(externalUrl!));
        list.add(_ensureScheme(url));
    }
    // 去重
    return list.toSet().toList();
  }

  /// 无协议前缀时补 http://；空/空白返回空串（端口由各 API 层按类型补默认值）。
  /// 暴露为静态公共口径，登录页 / 桥接 / 服务器管理页三处落库统一调用，避免
  /// 同一规范化逻辑各处各写一套导致存储口径不一致。
  static String ensureScheme(String? url) {
    if (url == null || url.trim().isEmpty) return '';
    final u = url.trim();
    if (u.startsWith('http://') || u.startsWith('https://')) return u;
    return 'http://$u';
  }

  static String _ensureScheme(String url) => ensureScheme(url);

  /// 校验地址补全协议后能否解析出非空 host（主机名/IP）。用于添加/编辑表单
  /// 的地址格式前置校验，拦截空协议、纯端口、乱填等非法地址；与 ensureScheme
  /// 同一规范化口径。
  static bool isValidAddress(String url) =>
      Uri.tryParse(ensureScheme(url))?.host.isNotEmpty ?? false;

  ServerProfile copyWith({
    String? name,
    String? url,
    String? internalUrl,
    String? externalUrl,
    String? username,
    NetworkMode? networkMode,
    bool? isDefault,
    DateTime? lastUsed,
    List<String>? libraryIds,
    AppServiceMode? service,
  }) {
    return ServerProfile(
      id: id,
      kind: kind,
      name: name ?? this.name,
      url: url ?? this.url,
      internalUrl: internalUrl ?? this.internalUrl,
      externalUrl: externalUrl ?? this.externalUrl,
      username: username ?? this.username,
      networkMode: networkMode ?? this.networkMode,
      isDefault: isDefault ?? this.isDefault,
      lastUsed: lastUsed ?? this.lastUsed,
      libraryIds: libraryIds ?? this.libraryIds,
      service: service ?? this.service,
    );
  }

  // ---- 序列化（密码/sid 不入 JSON） ----

  Map<String, dynamic> toJson() => {
        'id': id,
        'kind': kind.storageValue,
        'name': name,
        'url': url,
        'internalUrl': internalUrl,
        'externalUrl': externalUrl,
        'username': username,
        'networkMode': networkMode.storageValue,
        'isDefault': isDefault,
        'lastUsed': lastUsed.toIso8601String(),
        'libraryIds': libraryIds,
        'service': service.storageValue,
      };
}

/// 存储键
const kStorageKeyServerRegistry = 'server_registry_v1';
const kStorageKeyActiveServerId = 'active_server_id';

/// 密码存储 key（安全存储，按服务器 id 隔离）
String serverPasswordKey(String id) => 'server_password_$id';

/// 群晖 sid 存储 key（安全存储，按服务器 id 隔离；替代明文 SharedPreferences）
String serverSynoSidKey(String id) => 'server_syno_sid_$id';

/// 判断两个 URL 是否指向同一端点（host + 端口一致，忽略协议/尾斜杠差异）。
///
/// 统一注册表与群晖账号列表两处的去重口径，避免字符串精确比较把
/// `http://nas:5000` 与 `https://nas:5000` 误判为两个账号。
bool sameEndpoint(String a, String b) {
  try {
    final ua = Uri.parse(a);
    final ub = Uri.parse(b);
    return ua.host == ub.host && ua.port == ub.port;
  } catch (_) {
    return a.trim() == b.trim();
  }
}

/// 判断「账号 + 端点」是否同一身份：账号精确相等，端点按 host+端口归一化。
/// 注册表条目、群晖账号列表查重与双向同步联动统一复用，避免各处手写遍历口径分叉。
bool matchesAccountIdentity(
    String? userA, String? urlA, String? userB, String? urlB) {
  if (userA == null || userA.isEmpty || userB == null || userB.isEmpty) {
    return false;
  }
  return userA == userB && sameEndpoint(urlA ?? '', urlB ?? '');
}

/// 服务器注册表 Provider
final serverRegistryProvider =
    StateNotifierProvider<ServerRegistryNotifier, List<ServerProfile>>(
  (ref) => ServerRegistryNotifier(ref),
);

/// 当前激活的服务器 id（null = 未激活）
final activeServerIdProvider = StateNotifierProvider<ActiveServerNotifier, String?>(
  (ref) => ActiveServerNotifier(),
);

/// 当前激活的服务器配置（watch 注册表 + 激活 id）
final activeServerProvider = Provider<ServerProfile?>((ref) {
  final id = ref.watch(activeServerIdProvider);
  if (id == null) return null;
  final servers = ref.watch(serverRegistryProvider);
  for (final s in servers) {
    if (s.id == id) return s;
  }
  return null;
});

class ServerRegistryNotifier extends StateNotifier<List<ServerProfile>> {

  ServerRegistryNotifier(this._ref) : super(const []) {
    _secureStorage = _ref.read(secureStorageProvider);
    _loadFromStorage();
  }
  final Ref _ref;
  late final FlutterSecureStorage _secureStorage;

  /// 启动加载为异步 fire-and-forget：加载返回前若已有写入，晚到的加载不得再
  /// 用旧存储值覆盖内存状态。任一写入方法置位，[reload] 显式重载时解除。
  bool _manualSet = false;

  Future<void> _loadFromStorage() async {
    if (_manualSet) return; // 期间已有写入，不覆盖
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(kStorageKeyServerRegistry);
      if (raw == null || raw.isEmpty) return;
      final list = (json.decode(raw) as List<dynamic>)
          .whereType<Map<String, dynamic>>()
          .map(ServerProfile.fromJson)
          .toList();
      state = list;
      AppLogger.info('服务器注册表恢复', data: {'count': list.length});
    } catch (e) {
      AppLogger.error('恢复服务器注册表失败', error: e);
    }
  }

  /// 按类型 + 用户名 + 端点查重；传了 [service] 时再按归属匹配，命中返回既有条目，否则 null。
  ServerProfile? findExisting({
    required ServerKind kind,
    required String username,
    required String url,
    AppServiceMode? service,
  }) {
    for (final s in state) {
      if (s.kind == kind &&
          matchesAccountIdentity(s.username, s.url, username, url) &&
          (service == null || s.service == service)) {
        return s;
      }
    }
    return null;
  }

  /// 添加服务器（密码可选：记住密码时写入安全存储）
  Future<void> add(ServerProfile profile, {String? password, String? synoSid}) async {
    _manualSet = true;
    final next = [...state, profile];
    state = next;
    await _persist();
    if (password != null && password.isNotEmpty) {
      await _secureStorage.write(
          key: serverPasswordKey(profile.id), value: password);
    }
    if (synoSid != null && synoSid.isNotEmpty) {
      await _secureStorage.write(
          key: serverSynoSidKey(profile.id), value: synoSid);
    }
  }

  /// 更新服务器（密码/sid 可选更新，null 表示不修改）
  Future<void> update(
    ServerProfile updated, {
    String? password,
    bool clearPassword = false,
    String? synoSid,
    bool clearSynoSid = false,
  }) async {
    _manualSet = true;
    state = [
      for (final s in state) s.id == updated.id ? updated : s,
    ];
    await _persist();
    if (clearPassword) {
      await _secureStorage.delete(key: serverPasswordKey(updated.id));
    } else if (password != null && password.isNotEmpty) {
      await _secureStorage.write(
          key: serverPasswordKey(updated.id), value: password);
    }
    if (clearSynoSid) {
      await _secureStorage.delete(key: serverSynoSidKey(updated.id));
    } else if (synoSid != null && synoSid.isNotEmpty) {
      await _secureStorage.write(
          key: serverSynoSidKey(updated.id), value: synoSid);
    }
  }

  /// 删除服务器（同时清理密码/sid 与激活状态）
  Future<void> remove(String id) async {
    _manualSet = true;
    state = [for (final s in state) if (s.id != id) s];
    await _persist();
    try {
      await _secureStorage.delete(key: serverPasswordKey(id));
      await _secureStorage.delete(key: serverSynoSidKey(id));
    } catch (_) {
    // 存储操作失败不影响主流程，静默处理
  }
    // 删除激活的服务器时清除激活状态
    if (_ref.read(activeServerIdProvider) == id) {
      _ref.read(activeServerIdProvider.notifier).setActive(null);
    }
  }

  /// 设为默认（唯一）
  Future<void> setDefault(String id) async {
    _manualSet = true;
    state = [
      for (final s in state)
        s.id == id ? s.copyWith(isDefault: true) : s.copyWith(isDefault: false),
    ];
    await _persist();
  }

  /// 更新该服务器记忆的媒体库 ID（媒体库多选变更写回 / 切换恢复用）
  Future<void> setLibraryIds(String id, List<String> libraryIds) async {
    _manualSet = true;
    state = [
      for (final s in state) s.id == id ? s.copyWith(libraryIds: libraryIds) : s,
    ];
    await _persist();
  }

  /// 更新最近使用时间
  Future<void> touch(String id) async {
    _manualSet = true;
    state = [
      for (final s in state)
        s.id == id ? s.copyWith(lastUsed: DateTime.now()) : s,
    ];
    await _persist();
  }

  /// 重新从本地存储加载（测试用；显式重载解除手动守卫，以存储值为准）
  Future<void> reload() async {
    _manualSet = false;
    await _loadFromStorage();
  }

  Future<void> _persist() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        kStorageKeyServerRegistry,
        json.encode([for (final s in state) s.toJson()]),
      );
    } catch (e) {
      AppLogger.error('保存服务器注册表失败', error: e);
    }
  }
}

/// 激活服务器 id（持久化）
class ActiveServerNotifier extends StateNotifier<String?> {
  ActiveServerNotifier() : super(null) {
    _loadFromStorage();
  }

  /// 启动加载为异步 fire-and-forget：加载返回前已有 setActive 写入时，晚到的
  /// 加载不得覆盖当前激活指针；[reload] 显式重载时解除守卫。
  bool _manualSet = false;

  Future<void> _loadFromStorage() async {
    if (_manualSet) return; // 期间已有写入，不覆盖
    try {
      final prefs = await SharedPreferences.getInstance();
      final id = prefs.getString(kStorageKeyActiveServerId);
      if (id != null && id.isNotEmpty) state = id;
    } catch (_) {
    // 存储操作失败不影响主流程，静默处理
  }
  }

  /// 重新从本地存储加载（测试用；显式重载解除手动守卫，以存储值为准）
  Future<void> reload() async {
    _manualSet = false;
    await _loadFromStorage();
  }

  Future<void> setActive(String? id) async {
    _manualSet = true;
    state = id;
    try {
      final prefs = await SharedPreferences.getInstance();
      if (id == null) {
        await prefs.remove(kStorageKeyActiveServerId);
      } else {
        await prefs.setString(kStorageKeyActiveServerId, id);
      }
    } catch (_) {
    // 存储操作失败不影响主流程，静默处理
  }
  }
}
