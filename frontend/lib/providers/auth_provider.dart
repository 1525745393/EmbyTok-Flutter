// 认证状态管理：用户登录状态、Token、服务地址等

import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/models.dart';
import '../services/embytok_service.dart';
import '../utils/constants.dart';
import '../utils/logger.dart';
import 'cache_providers.dart';
import 'embytok_service_provider.dart';
import 'server_registry_provider.dart'
    show kStorageKeyServerRegistry,
        kStorageKeyActiveServerId,
        activeServerIdProvider,
        sameEndpoint;

// 认证状态类
class AuthState {
  const AuthState({
    this.isAuthenticated = false,
    this.user,
    this.backendUrl,
    this.embyServerUrl,
    this.token,
    this.loginName,
    this.isLoading = false,
    this.error,
  });
  final bool isAuthenticated;
  final User? user;
  final String? backendUrl;
  final String? embyServerUrl;
  final String? token;

  /// 登录时输入的账号名（登录名）；对外状态从当前激活槽派生，供槽定位/账号比对。
  final String? loginName;
  final bool isLoading;
  // error 使用 Object? 以兼容 String 与 AppError 两种错误形式，
  // 避免调用方传入 String 时触发类型转换异常
  final Object? error;

  // sentinel：用于区分"未传参"和"传了 null"，使 copyWith(error: null) 能正确清除 error
  static const Object _sentinel = Object();

  AuthState copyWith({
    bool? isAuthenticated,
    User? user,
    String? backendUrl,
    String? embyServerUrl,
    String? token,
    String? loginName,
    bool? isLoading,
    Object? error = _sentinel,
  }) {
    return AuthState(
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
      user: user ?? this.user,
      backendUrl: backendUrl ?? this.backendUrl,
      embyServerUrl: embyServerUrl ?? this.embyServerUrl,
      token: token ?? this.token,
      loginName: loginName ?? this.loginName,
      isLoading: isLoading ?? this.isLoading,
      // 不再强制转换为 AppError?，保留原始错误类型（String / AppError / null）
      error: identical(error, _sentinel) ? this.error : error,
    );
  }
}

/// 单个媒体服务器会话（内部多槽模型）。
///
/// 阶段 1 内部改造：会话按归属标识存入多槽 map，对外 [AuthState] 仍由当前激活槽
/// 派生，既有消费点（只读 isAuthenticated/user/backendUrl/embyServerUrl/token）
/// 透明兼容。阶段 1-B 起归属键切换为注册表条目 id；当前阶段先用服务器地址。
class _VideoSession {
  const _VideoSession({
    required this.id,
    required this.embyServerUrl,
    this.backendUrl,
    this.user,
    this.token,
    this.loginName,
  });
  final String id;
  final String embyServerUrl;
  final String? backendUrl;
  final User? user;
  final String? token;

  /// 登录时输入的账号名（登录名）。Emby 返回的 [User.name] 可能是显示名，
  /// 与登录名不一致；槽定位/注册表匹配优先用登录名，缺失时回退显示名。
  final String? loginName;
}

/// 安全存储 Provider：提供 FlutterSecureStorage 实例
///
/// 测试时可 override 为 Mock 实现
final secureStorageProvider = Provider<FlutterSecureStorage>((ref) {
  return const FlutterSecureStorage();
});

// 认证 Notifier
class AuthNotifier extends StateNotifier<AuthState> {
  AuthNotifier(this._ref) : super(const AuthState()) {
    _service = _ref.read(embytokServiceProvider);
    _secureStorage = _ref.read(secureStorageProvider);
    // 移动端专项 #2：Emby API 返回 401（token 过期/失效）时自动登出，
    // GoRouter redirect 基于 isAuthenticated 会随即跳回登录页。
    // P2 修复（登录界面审查 F1）：login() 执行期间的 401 是「登录请求自身」
    // 的凭证校验失败（密码错/账号不存在），不是会话失效——此时若旧服务器仍
    // 处于已登录态，无条件 logout() 会把原服务器会话一起清掉（切换服务器
    // 失败反被登出）。用 _loggingIn 标志排除这段窗口。
    // 测试环境 mock service 也可通过 apiClient 桩替换；回调按请求端点定位
    // 失效槽，避免旧台迟到 401 误清其他并行在线槽。
    _service.apiClient.onUnauthorized = (String? baseUrl) {
      if (_loggingIn) return;
      if (!state.isAuthenticated) return;
      // 按请求端点定位失效槽；端点匹配不到再回退当前槽。
      unawaited(_expireSessionByEndpoint(baseUrl));
    };
    _loadFromStorage();
  }
  final Ref _ref;
  late final EmbytokService _service;
  late final FlutterSecureStorage _secureStorage;
  bool _loggingOut = false;

  /// 登录请求进行中标志：见构造器内 onUnauthorized 回调的说明
  bool _loggingIn = false;

  /// 多会话槽：key 为会话归属标识。阶段 1 内部模型，对外仅暴露当前激活槽派生态。
  final Map<String, _VideoSession> _sessions = {};

  /// 当前激活会话槽标识；对外 AuthState 由此槽派生。
  String? _currentId;

  /// 跨槽的 UI 瞬态（加载中 / 错误提示），不属于某个会话。
  bool _isLoading = false;
  Object? _error;

  /// 由当前激活会话槽派生对外状态；isLoading/error 为跨槽瞬态字段。
  AuthState _derive() {
    final s = _sessions[_currentId];
    return AuthState(
      isAuthenticated: s != null,
      user: s?.user,
      backendUrl: s?.backendUrl,
      embyServerUrl: s?.embyServerUrl,
      token: s?.token,
      loginName: s?.loginName,
      isLoading: _isLoading,
      error: _error,
    );
  }

  /// 归一化会话键：去尾部斜杠（与登录入参清理一致）。
  static String _sessionKey(String serverUrl) =>
      serverUrl.trim().replaceAll(RegExp(r'/+$'), '');

  // 从本地存储恢复登录状态
  Future<void> _loadFromStorage() async {
    try {
      AppLogger.debug('从本地存储恢复登录状态');
      final prefs = await SharedPreferences.getInstance();

      // 分桶为唯一持久化恢复来源；桶为空即视为未登录。
      await _restoreFromBuckets(prefs);
      // 上次以本地媒体库模式使用：重启后注入本地 mock 会话，免登录恢复。
      if (prefs.getBool(kStorageKeyLocalMode) ?? false) {
        enterLocalMode();
      }
      if (_sessions.isNotEmpty) {
        AppLogger.info('分桶会话恢复成功', data: {'count': _sessions.length});
      }
    } catch (e) {
      AppLogger.error('恢复登录状态失败', error: e);
    }
  }

  /// 扫描 `embytok_session_*` 分桶重建内存多会话；按激活指针定 current，
  /// 指针缺失或失效时取唯一槽。损坏桶 / 缺 token / 缺 url 跳过，不崩溃。
  Future<void> _restoreFromBuckets(SharedPreferences prefs) async {
    for (final prefKey in prefs.getKeys()) {
      if (!prefKey.startsWith(kStorageKeySessionPrefix)) continue;
      final raw = prefs.getString(prefKey);
      if (raw == null || raw.isEmpty) continue;
      try {
        final map = json.decode(raw) as Map<String, dynamic>;
        final url = map['server_url'] as String?;
        if (url == null || url.isEmpty) continue;
        final key = prefKey.substring(kStorageKeySessionPrefix.length);
        String? token;
        try {
          token = await _secureStorage.read(key: sessionTokenKey(key));
        } catch (_) {
          // 单个桶读取失败跳过，不影响其他桶
        }
        if (token == null || token.isEmpty) continue;
        final user = User(
          id: map['user_id'] as String? ?? '',
          name: map['user_name'] as String? ?? '',
          accessToken: token,
        );
        _sessions[key] = _VideoSession(
          id: key,
          embyServerUrl: url,
          backendUrl: map['backend_url'] as String?,
          user: user,
          token: token,
          loginName: map['login_name'] as String?,
        );
      } catch (_) {
        // 损坏 JSON 桶跳过
      }
    }
    if (_sessions.isEmpty) return;
    final activeId = prefs.getString(kStorageKeyActiveServerId);
    if (activeId != null && _sessions.containsKey(activeId)) {
      _currentId = activeId;
    } else {
      // 激活指针缺失 / 失效：按注册表最近使用时间选槽，避免 Map 首槽顺序不确定。
      _currentId = _pickMostRecentVideoSession(prefs) ?? _sessions.keys.first;
    }
    state = _derive();
  }

  /// 兜底选槽：在可匹配注册表条目的在线槽里，取注册表 lastUsed
  /// 最近使用的槽键；注册表缺失 / 无有效时间戳 / 全部匹配不上时返回 null，
  /// 由调用方回退首槽。匹配口径：id 相等，或端点归一化相等且用户名一致。
  String? _pickMostRecentVideoSession(SharedPreferences prefs) {
    List<Map<String, dynamic>> profiles;
    try {
      final raw = prefs.getString(kStorageKeyServerRegistry);
      if (raw == null || raw.isEmpty) return null;
      profiles =
          (json.decode(raw) as List).whereType<Map<String, dynamic>>().toList();
    } catch (_) {
      return null;
    }
    String? bestKey;
    DateTime? bestTime;
    for (final entry in _sessions.entries) {
      final s = entry.value;
      for (final p in profiles) {
        final pId = p['id'] as String? ?? '';
        final pUrl = p['url'] as String? ?? '';
        final pUser = p['username'] as String? ?? '';
        final matches = pId == s.id ||
            (pUser.isNotEmpty &&
                pUser == (s.loginName ?? s.user?.name) &&
                sameEndpoint(pUrl, s.embyServerUrl));
        if (!matches) continue;
        final lastUsed = DateTime.tryParse(p['lastUsed'] as String? ?? '');
        if (lastUsed == null) continue;
        if (bestTime == null || lastUsed.isAfter(bestTime)) {
          bestTime = lastUsed;
          bestKey = entry.key;
        }
        break;
      }
    }
    return bestKey;
  }

  /// 会话元信息 JSON（沿用旧 user 槽口径：user_id/user_name/backend_url）。
  Map<String, dynamic> _sessionToJson(_VideoSession s) => {
        'server_url': s.embyServerUrl,
        'backend_url': s.backendUrl,
        'user_id': s.user?.id,
        'user_name': s.user?.name,
        if (s.loginName != null) 'login_name': s.loginName,
      };

  /// 写会话分桶：prefs 元信息 + secure token。存储失败静默，不影响内存态。
  Future<void> _persistSessionBucket(_VideoSession s) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
          sessionPrefKey(s.id), json.encode(_sessionToJson(s)));
    } catch (_) {
      // 存储失败静默处理
    }
    try {
      if (s.token != null && s.token!.isNotEmpty) {
        await _secureStorage.write(key: sessionTokenKey(s.id), value: s.token!);
      }
    } catch (_) {
      // 存储失败静默处理
    }
  }

  /// 删除指定会话分桶（prefs 元信息 + secure token）。
  Future<void> _deleteSessionBucket(String key) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(sessionPrefKey(key));
    } catch (_) {
      // 存储失败静默处理
    }
    try {
      await _secureStorage.delete(key: sessionTokenKey(key));
    } catch (_) {
      // 存储失败静默处理
    }
  }

  /// 清空所有会话分桶（全局登出 / 重置用）。
  ///
  /// 不依赖 secure 全量遍历（readAll 在未注入存储的测试环境会挂起）：
  /// 桶键由 prefs 元信息桶前缀推导，再按键删对应 secure token（与群晖侧口径一致）。
  Future<void> _deleteAllSessionBuckets() async {
    final keys = <String>[];
    try {
      final prefs = await SharedPreferences.getInstance();
      for (final k in prefs.getKeys().toList()) {
        if (k.startsWith(kStorageKeySessionPrefix)) {
          keys.add(k.substring(kStorageKeySessionPrefix.length));
          await prefs.remove(k);
        }
      }
    } catch (_) {
      // 存储失败静默处理
    }
    for (final key in keys) {
      try {
        await _secureStorage.delete(key: sessionTokenKey(key));
      } catch (_) {
        // 单个桶删除失败跳过，不影响其他桶
      }
    }
  }

  /// 归一化会话键：优先注册表条目 id；未传 id 时回退服务器地址（去尾部斜杠）。
  static String _resolveKey({String? serverId, required String url}) =>
      (serverId != null && serverId.trim().isNotEmpty)
          ? serverId.trim()
          : _sessionKey(url);

  // 登录：直接调用 Emby 原生 API 并持久化
  Future<void> login(
    String embyServerUrl,
    String username,
    String password, {
    String? backendUrl, // 保留向后兼容
    String? serverId, // 注册表条目 id；提供时会话按 id 入槽，供多会话隔离
  }) async {
    _loggingIn = true;
    _isLoading = true;
    _error = null;
    state = _derive();
    try {
      AppLogger.info('开始登录',
          data: {'serverUrl': embyServerUrl, 'username': username});
      final user = await _service.login(
        embyServerUrl: embyServerUrl,
        username: username,
        password: password,
      );

      // 持久化：分桶按槽 key 落桶（多会话恢复用），分桶为唯一持久化来源。
      final session = _VideoSession(
        id: _resolveKey(serverId: serverId, url: embyServerUrl),
        embyServerUrl: embyServerUrl,
        backendUrl: backendUrl,
        user: user,
        token: user.accessToken,
        loginName: username,
      );
      _sessions[session.id] = session;
      _currentId = session.id;
      _persistActiveId(session.id);
      await _persistSessionBucket(session);
      _isLoading = false;
      state = _derive();
      AppLogger.info('登录成功', data: {'userId': user.id, 'userName': user.name});
    } catch (e, stackTrace) {
      AppLogger.error('登录失败', error: e);
      _isLoading = false;
      _error = AppError.wrap(e, stackTrace: stackTrace);
      state = _derive();
      rethrow;
    } finally {
      _loggingIn = false;
    }
  }

  // 退出登录：清除本地 Token 和内存缓存
  Future<void> logout() async {
    // 防重入：并发多个 401 会并发触发回调，登出只需执行一次
    if (_loggingOut) return;
    _loggingOut = true;
    try {
      AppLogger.info('用户登出');
      await _deleteAllSessionBuckets();
      await _invalidateMemoryCaches();
      // 回收底层 client 凭据，避免全局登出后旧 Token/ baseUrl 残留
      _service.clearAuth();
      // logout 为全局清空（按 id 单台登出走 logoutSession）。
      _sessions.clear();
      _currentId = null;
      _persistActiveId(null);
      _isLoading = false;
      _error = null;
      state = _derive();
    } finally {
      _loggingOut = false;
    }
  }

  /// 登出/失效时清除内存缓存，避免账号切换后数据污染。
  Future<void> _invalidateMemoryCaches() async {
    try {
      _ref.read(cacheControllerProvider).invalidateAll();
    } catch (_) {
      // 存储操作失败不影响主流程，静默处理
    }
  }

  /// 401 会话失效回退路径：端点匹配不到目标槽时，移除当前激活槽，其他在线槽保留。
  ///
  /// 失效台分桶一并清理，其他在线槽分桶保留。按端点定位优先走
  /// [_expireSessionByEndpoint]，本方法仅在端点归一化差异等匹配不到时兜底。
  Future<void> _expireCurrentSession() async {
    final expiredId = _currentId;
    if (expiredId != null) {
      _sessions.remove(expiredId);
      await _deleteSessionBucket(expiredId);
    }
    if (_currentId == expiredId) {
      _currentId = null;
      _isLoading = false;
      _error = null;
      // 仍有其他在线槽时提升最近使用槽为当前。
      await _promoteRemainingSession();
      if (_currentId == null) _persistActiveId(null);
    }
    await _invalidateMemoryCaches();
    state = _derive();
  }

  /// 401 失效：优先按请求端点定位对应会话槽按槽登出；端点匹配不到（旧 url 槽 /
  /// 归一化差异）时回退失效当前激活槽，避免旧台迟到 401 误清其他并行在线槽。
  Future<void> _expireSessionByEndpoint(String? baseUrl) async {
    if (baseUrl != null && baseUrl.isNotEmpty) {
      for (final entry in _sessions.entries) {
        if (sameEndpoint(entry.value.embyServerUrl, baseUrl)) {
          await logoutSession(entry.key);
          return;
        }
      }
    }
    await _expireCurrentSession();
  }

  /// 进入本地媒体库模式：注入 mock 登录状态
  void enterLocalMode() {
    const session = _VideoSession(
      id: 'local',
      embyServerUrl: 'local://',
      user: User(id: 'local_user', name: '本地用户', accessToken: 'local_token'),
      token: 'local_token',
    );
    _sessions[session.id] = session;
    _currentId = session.id;
    state = _derive();
  }

  /// 重置为未登录状态（替代外部直接 .state = const AuthState()）
  void reset() {
    _sessions.clear();
    _currentId = null;
    _persistActiveId(null);
    _isLoading = false;
    _error = null;
    // 回收底层 client 凭据，避免残留旧 Token/ baseUrl
    _service.clearAuth();
    state = _derive();
  }

  /// 当前激活会话槽标识；未登录为 null。供切换、在线态展示与失效定位使用。
  String? get activeSessionId => _currentId;

  /// 同步持久化激活指针：切槽 / 提升剩余槽 / 登出后刷新注册表 active id，
  /// 避免重启恢复时指针陈旧指向已失效槽。存储失败静默，不影响内存态。
  void _persistActiveId(String? id) {
    try {
      _ref.read(activeServerIdProvider.notifier).setActive(id);
    } catch (_) {
      // 注册表未就绪 / 存储失败不影响内存会话态
    }
  }

  /// 指定槽是否处于在线状态（内存会话存在）。
  bool isSessionOnline(String key) => _sessions.containsKey(key);

  /// 当前所有在线会话槽标识（不可变）。
  List<String> onlineSessionIds() => List.unmodifiable(_sessions.keys);

  /// 按服务器端点 + 用户名查找在线槽键；端点归一化后比对，未命中返回 null。
  ///
  /// 供删除/登出编排在无注册表 id 的情况下定位已有在线会话，避免全局 logout
  /// 连带清掉其他并行在线槽。
  String? findOnlineSession(
      {required String serverUrl, required String username}) {
    for (final s in _sessions.values) {
      if (sameEndpoint(s.embyServerUrl, serverUrl) &&
          (s.loginName ?? s.user?.name) == username) {
        return s.id;
      }
    }
    return null;
  }

  /// 切换当前激活槽到已在线会话；目标槽不存在时保持现状。
  void switchTo(String key) {
    if (!_sessions.containsKey(key)) return;
    _currentId = key;
    _persistActiveId(key);
    state = _derive();
  }

  /// 当前槽被移除后，若仍有剩余在线槽，提升最近使用的剩余槽为当前；
  /// 无剩余槽时保持未登录。避免多槽并行时当前台失效后对外误报全退。
  Future<void> _promoteRemainingSession() async {
    if (_currentId != null || _sessions.isEmpty) return;
    String? nextId;
    try {
      final prefs = await SharedPreferences.getInstance();
      nextId = _pickMostRecentVideoSession(prefs);
    } catch (_) {
      nextId = null;
    }
    nextId ??= _sessions.keys.first;
    _currentId = nextId;
    _persistActiveId(nextId);
  }

  /// 按槽登出：仅移除目标会话，不影响其他在线会话。
  ///
  /// 删除目标分桶；目标为当前激活槽时清空当前槽指向，避免残留指向已登出台。
  Future<void> logoutSession(String key) async {
    final removed = _sessions[key];
    _sessions.remove(key);
    await _deleteSessionBucket(key);
    // 按台失效该槽内存缓存，避免已登出台陈旧条目残留；其他在线台 key 不同不受影响。
    final serverUrl = removed?.embyServerUrl;
    if (serverUrl != null && serverUrl.isNotEmpty) {
      try {
        _ref.read(cacheControllerProvider).invalidateServer(serverUrl);
      } catch (_) {
        // 缓存清理失败不影响按槽登出主流程
      }
    }
    if (_currentId == key) {
      _currentId = null;
      _isLoading = false;
      _error = null;
      // 仍有其他在线槽时提升最近使用槽为当前，避免对外误报全退。
      await _promoteRemainingSession();
      // 无剩余槽时提升不会执行，指针需清空；有剩余槽已在提升内持久化。
      if (_currentId == null) _persistActiveId(null);
      state = _derive();
    }
  }

  /// 登录后注册表条目 id 确定，把 url 临时槽重挂到 id 槽（内存 + 分桶），
  /// 避免同一会话遗留 url 键副本。旧键桶删除、新键桶写入；失败不影响内存态。
  Future<void> rekeySession(String oldKey, String newId) async {
    if (newId.isEmpty || oldKey == newId) return;
    final s = _sessions.remove(oldKey);
    if (s == null) return;
    final rekeyed = _VideoSession(
      id: newId,
      embyServerUrl: s.embyServerUrl,
      backendUrl: s.backendUrl,
      user: s.user,
      token: s.token,
      loginName: s.loginName,
    );
    _sessions[newId] = rekeyed;
    if (_currentId == oldKey) {
      _currentId = newId;
      // 同步持久化激活指针到条目 id，避免重启后指针仍指向已删除的 url 临时槽
      _persistActiveId(newId);
    }
    state = _derive();
    await _deleteSessionBucket(oldKey);
    await _persistSessionBucket(rekeyed);
  }
}

/// 顶层认证 Provider：管理整个应用的登录状态、用户信息和访问令牌
///
/// 提供的功能：
/// - [AuthState.isAuthenticated] 是否已登录
/// - [AuthState.embyServerUrl] Emby 服务器地址
/// - [AuthState.token] 访问令牌
/// - [AuthState.user] 当前登录用户信息
final authProvider =
    StateNotifierProvider<AuthNotifier, AuthState>((ref) => AuthNotifier(ref));
