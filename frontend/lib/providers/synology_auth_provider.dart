// 群晖 Audio Station 认证状态管理
//
// 独立于 Emby 的 authProvider：
// - 群晖使用独立的 sid 会话（非 Emby token）
// - 登录信息（serverUrl + account）持久化到 SharedPreferences，
//   sid 会话存安全存储（FlutterSecureStorage，替代早期明文存储）
// - 会话恢复后可直接浏览/播放音乐

import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../services/artist_info_service.dart';
import '../services/synology_audio_api.dart';
import '../utils/logger.dart';
import 'auth_provider.dart' show secureStorageProvider;
import 'server_registry_provider.dart'
    show kStorageKeyServerRegistry, sameEndpoint, matchesAccountIdentity;
import 'service_mode_provider.dart';
import 'syno_accounts_provider.dart';

/// 群晖认证状态
class SynologyAuthState {
  const SynologyAuthState({
    this.isLoggedIn = false,
    this.serverUrl,
    this.account,
    this.sid,
    this.isLoading = false,
    this.error,
  });
  final bool isLoggedIn;
  final String? serverUrl;
  final String? account;
  final String? sid;
  final bool isLoading;
  final String? error;

  SynologyAuthState copyWith({
    bool? isLoggedIn,
    String? serverUrl,
    String? account,
    String? sid,
    bool? isLoading,
    String? error,
  }) {
    return SynologyAuthState(
      isLoggedIn: isLoggedIn ?? this.isLoggedIn,
      serverUrl: serverUrl ?? this.serverUrl,
      account: account ?? this.account,
      sid: sid ?? this.sid,
      isLoading: isLoading ?? this.isLoading,
      error: error ?? this.error,
    );
  }
}

/// 单个群晖会话（内部多槽模型，#170 批次 A1）。
///
/// 会话按归属标识存入多槽 map，对外 [SynologyAuthState] 仍由当前激活槽派生，
/// 既有消费点（isLoggedIn/serverUrl/account/sid/api）透明兼容。
class _SynoSession {
  const _SynoSession({
    required this.id,
    required this.serverUrl,
    required this.account,
    required this.sid,
    this.deviceId,
  });
  final String id;
  final String serverUrl;
  final String account;
  final String sid;

  /// OTP 设备 ID（登录响应 did）；随槽归属，切槽 / 恢复时回填 API，
  /// 避免多台 2FA 账号互切后单例字段被覆盖或缺失。可空（旧桶 / 免密恢复无 did）。
  final String? deviceId;
}

/// 分桶持久化前缀：prefs 元信息桶 + secure sid 桶（多会话隔离）。
const _kSessionPrefix = 'syno_session_';

String _sessionPrefKey(String key) => '$_kSessionPrefix$key';
String _sessionSidKey(String key) => 'syno_sid_secure_$key';

class SynologyAuthNotifier extends StateNotifier<SynologyAuthState> {
  SynologyAuthNotifier(this._ref) : super(const SynologyAuthState()) {
    _api = _ref.read(synologyAudioApiProvider);
    _secureStorage = _ref.read(secureStorageProvider);
    _restore();
  }
  final Ref _ref;
  late final SynologyAudioApi _api;
  late final FlutterSecureStorage _secureStorage;

  /// 多会话槽：key 为会话归属标识。阶段 A1 内部模型，对外仅暴露当前激活槽派生态。
  final Map<String, _SynoSession> _sessions = {};

  /// 当前激活会话槽标识；对外 SynologyAuthState 由此槽派生。
  String? _currentId;

  /// 跨槽的 UI 瞬态（加载中 / 错误提示），不属于某个会话。
  bool _isLoading = false;
  String? _error;

  /// 全局登出防重入：并发 401 / 续期回调 / 退出操作可能重复触发 logout，
  /// 第二次直接返回，避免重复清桶与解除 API 绑定。与视频侧 `_loggingOut` 对齐。
  bool _loggingOut = false;

  SynologyAudioApi get api => _api;

  /// 由当前激活会话槽派生对外状态；isLoading/error 为跨槽瞬态字段。
  SynologyAuthState _derive() {
    final s = _sessions[_currentId];
    return SynologyAuthState(
      isLoggedIn: s != null,
      serverUrl: s?.serverUrl,
      account: s?.account,
      sid: s?.sid,
      isLoading: _isLoading,
      error: _error,
    );
  }

  /// 归一化会话键：去尾部斜杠。
  static String _sessionKey(String url) =>
      url.trim().replaceAll(RegExp(r'/+$'), '');

  /// 解析槽键：优先注册表条目 id；未提供时回退 `url::account`。
  static String _resolveKey({
    String? serverId,
    required String url,
    required String account,
  }) =>
      (serverId != null && serverId.trim().isNotEmpty)
          ? serverId.trim()
          : '${_sessionKey(url)}::$account';

  /// 从本地存储恢复群晖会话（分桶为唯一持久化来源）
  Future<void> _restore() async {
    try {
      // 等待凭据 provider 构造期异步加载落定，避免读到空 current 导致
      // 启动选槽匹配失败、回退到最近使用槽（启动时序竞态）。
      await _ref.read(synoAccountsProvider.notifier).ensureLoaded();
      final prefs = await SharedPreferences.getInstance();
      await _restoreFromBuckets(prefs);
      if (_sessions.isNotEmpty) {
        AppLogger.info('群晖分桶会话恢复成功', data: {'count': _sessions.length});
      }
    } catch (e) {
      AppLogger.error('恢复群晖会话失败', error: e);
    }
  }

  /// 扫描 `syno_session_*` 分桶重建内存多会话；按凭据层当前账号定 current，
  /// 无匹配取首槽。损坏桶 / 缺 sid 跳过，不崩溃。
  Future<void> _restoreFromBuckets(SharedPreferences prefs) async {
    for (final prefKey in prefs.getKeys()) {
      if (!prefKey.startsWith(_kSessionPrefix)) continue;
      final raw = prefs.getString(prefKey);
      if (raw == null || raw.isEmpty) continue;
      try {
        final map = json.decode(raw) as Map<String, dynamic>;
        final url = map['server_url'] as String?;
        final account = map['account'] as String? ?? '';
        final deviceId = map['device_id'] as String?;
        if (url == null || url.isEmpty) continue;
        final key = prefKey.substring(_kSessionPrefix.length);
        String? sid;
        try {
          sid = await _secureStorage.read(key: _sessionSidKey(key));
        } catch (_) {
          // 单个桶读取失败跳过，不影响其他桶
        }
        if (sid == null || sid.isEmpty) continue;
        _sessions[key] = _SynoSession(
          id: key,
          serverUrl: url,
          account: account,
          sid: sid,
          deviceId: deviceId,
        );
      } catch (_) {
        // 损坏 JSON 桶跳过
      }
    }
    if (_sessions.isEmpty) return;
    final cur = _ref.read(synoAccountsProvider).current;
    if (cur != null) {
      for (final s in _sessions.values) {
        // 同时比对账号与端点：同用户名两台 NAS 不能只凭用户名挂错槽。
        if (matchesAccountIdentity(
            s.account, s.serverUrl, cur.username, cur.serverUrl)) {
          _currentId = s.id;
          break;
        }
      }
    }
    // 凭据当前账号未匹配：按注册表最近使用时间选槽，避免 Map 首槽顺序不确定。
    _currentId ??= _pickMostRecentSynoSession(prefs) ?? _sessions.keys.first;
    final active = _sessions[_currentId]!;
    _api.restoreSession(
        serverUrl: active.serverUrl,
        sid: active.sid,
        account: active.account,
        deviceId: active.deviceId);
    state = _derive();
  }

  /// 兜底选槽：在可匹配注册表条目的在线槽里，取注册表 lastUsed
  /// 最近使用的槽键；注册表缺失 / 无有效时间戳 / 全部匹配不上时返回 null，
  /// 由调用方回退首槽。匹配口径：id 相等，或端点归一化相等且账号一致。
  String? _pickMostRecentSynoSession(SharedPreferences prefs) {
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
                matchesAccountIdentity(pUser, pUrl, s.account, s.serverUrl));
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

  /// 重新从本地存储恢复会话（测试用）
  Future<void> reloadSid() => _restore();

  /// 会话元信息 JSON（server_url + account + 可选 device_id）。
  Map<String, dynamic> _sessionToJson(_SynoSession s) => {
        'server_url': s.serverUrl,
        'account': s.account,
        if (s.deviceId != null) 'device_id': s.deviceId,
      };

  /// 写会话分桶：prefs 元信息 + secure sid。存储失败静默，不影响内存态。
  Future<void> _persistSessionBucket(_SynoSession s) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
          _sessionPrefKey(s.id), json.encode(_sessionToJson(s)));
    } catch (_) {
      // 存储失败静默处理
    }
    try {
      await _secureStorage.write(key: _sessionSidKey(s.id), value: s.sid);
    } catch (_) {
      // 存储失败静默处理
    }
  }

  /// 删除指定会话分桶（prefs 元信息 + secure sid）。
  Future<void> _deleteSessionBucket(String key) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_sessionPrefKey(key));
    } catch (_) {
      // 存储失败静默处理
    }
    try {
      await _secureStorage.delete(key: _sessionSidKey(key));
    } catch (_) {
      // 存储失败静默处理
    }
  }

  /// 清空所有会话分桶（全局登出 / 重置用）。
  ///
  /// 不依赖 secure 全量遍历（readAll 在未注入存储的测试环境会挂起）：
  /// 桶键由 prefs 元信息桶前缀推导，再按键删对应 secure sid。
  Future<void> _deleteAllSessionBuckets() async {
    final keys = <String>[];
    try {
      final prefs = await SharedPreferences.getInstance();
      for (final k in prefs.getKeys().toList()) {
        if (k.startsWith(_kSessionPrefix)) {
          keys.add(k.substring(_kSessionPrefix.length));
          await prefs.remove(k);
        }
      }
    } catch (_) {
      // 存储失败静默处理
    }
    for (final key in keys) {
      try {
        await _secureStorage.delete(key: _sessionSidKey(key));
      } catch (_) {
        // 单个桶删除失败跳过，不影响其他桶
      }
    }
  }

  /// 用已有 sid 恢复会话（服务器切换 / 免密恢复；sid 写入安全存储）
  ///
  /// 供服务器管理页在切换群晖服务器时调用，避免重复输入密码。
  Future<void> restoreSession({
    required String serverUrl,
    required String account,
    required String sid,
    String? serverId, // 注册表条目 id；提供时会话按 id 入槽
    String? deviceId, // OTP 设备 ID；随槽归属，恢复 / 切槽回填 API
  }) async {
    try {
      _api.restoreSession(
          serverUrl: serverUrl, sid: sid, account: account, deviceId: deviceId);
      final session = _SynoSession(
        id: _resolveKey(serverId: serverId, url: serverUrl, account: account),
        serverUrl: serverUrl,
        account: account,
        sid: sid,
        deviceId: deviceId,
      );
      _sessions[session.id] = session;
      _currentId = session.id;
      await _persistSessionBucket(session);
      state = _derive();
      AppLogger.info('群晖 Audio Station 会话恢复', data: {'account': account});
    } catch (e) {
      AppLogger.error('恢复群晖会话失败', error: e);
      rethrow;
    }
  }

  /// 登录 Audio Station
  ///
  /// [otpCode]：两步验证开启时，第一次登录抛 SynologyOtpRequiredException，
  /// UI 提示用户输入验证码后带 otpCode 重试。
  Future<void> login({
    required String serverUrl,
    required String account,
    required String password,
    String? otpCode,
    String? serverId, // 注册表条目 id；提供时会话按 id 入槽，供多会话隔离
  }) async {
    _isLoading = true;
    _error = null;
    state = _derive();
    try {
      final sid = await _api.login(
        serverUrl: serverUrl,
        account: account,
        password: password,
        otpCode: otpCode,
      );
      // 持久化会话：分槽落内存并按槽落桶，分桶为唯一持久化来源。
      final session = _SynoSession(
        id: _resolveKey(
            serverId: serverId,
            url: _api.serverUrl ?? serverUrl,
            account: account),
        serverUrl: _api.serverUrl ?? serverUrl,
        account: account,
        sid: sid,
        deviceId: _api.deviceId,
      );
      _sessions[session.id] = session;
      _currentId = session.id;
      await _persistSessionBucket(session);
      _isLoading = false;
      state = _derive();
      AppLogger.info('群晖 Audio Station 登录成功', data: {'account': account});
    } catch (e, st) {
      AppLogger.error('群晖 Audio Station 登录失败', error: e, stackTrace: st);
      // 登录请求自身失败：保留其他在线槽，仅记录跨槽错误瞬态。
      _isLoading = false;
      _error = e.toString();
      state = _derive();
      rethrow;
    }
  }

  /// 清除当前群晖会话状态与持久化（不触发服务模式切换）：
  ///
  /// 供服务器切换时 sid 失效回退密码登录使用；logout() 会附带
  /// setMode(video) 的模式副作用，切换场景误用会导致服务模式被切走。
  Future<void> clearInvalidSession() async {
    _api.clearSession();
    final expiredId = _currentId;
    if (expiredId != null) {
      _sessions.remove(expiredId);
      await _deleteSessionBucket(expiredId);
    }
    _currentId = null;
    _isLoading = false;
    _error = null;
    // 仍有其他在线槽时提升最近使用槽为当前。
    await _promoteRemainingSession();
    state = _derive();
  }

  /// 退出登录（全局清空所有槽）
  Future<void> logout() async {
    // 防重入：并发多个回调 / 退出操作重复触发时，登出只需执行一次。
    if (_loggingOut) return;
    _loggingOut = true;
    try {
      try {
        await _api.logout();
      } catch (_) {
        // 存储操作失败不影响主流程，静默处理
      }
      await _deleteAllSessionBuckets();
      // 全局登出：清空内存所有会话（按单台登出走 logoutSession）。
      _sessions.clear();
      _currentId = null;
      _isLoading = false;
      _error = null;
      state = _derive();
      // 解除群晖当前账号指针（含持久化 current key），避免 accountScopedKey
      // 按陈旧账号分桶；已保存的账号列表与密码保留，不在登出时清除。
      await _ref.read(synoAccountsProvider.notifier).clearCurrent();
      // 音乐服务模式依赖群晖账号：登出后同步回退视频模式，
      // 否则后续登录其他模式（Emby/本地）后首页仍按音乐模式渲染（异常）
      await _ref.read(serviceModeProvider.notifier).setMode(AppServiceMode.video);
    } finally {
      _loggingOut = false;
    }
  }

  /// 会话过期自动续期（PRD #30）：用当前账号保存的密码重新登录拿新 sid。
  /// 成功返回 true；无保存密码或登录失败返回 false（调用方应引导手动登录）。
  Future<bool> renewSession() async {
    try {
      // 未处于在线槽时无可续期对象，避免落无名 url 副本槽。
      if (_currentId == null) return false;
      final accounts = _ref.read(synoAccountsProvider);
      final cur = accounts.current;
      if (cur == null) return false;
      // 续期前校验当前槽与凭据 current 同账号同端点：并行多台 current 与
      // 当前槽错位时，不能用错账号密码覆盖目标槽，直接放弃续期。
      final current = _sessions[_currentId];
      if (current != null &&
          (!sameEndpoint(current.serverUrl, cur.serverUrl) ||
              current.account != cur.username)) {
        AppLogger.warn('续期跳过：当前槽与凭据当前账号不一致', data: {
          'slot': _currentId,
          'slotAccount': current.account,
          'currentAccount': cur.username,
        });
        return false;
      }
      final pwd = await _ref
          .read(synoAccountsProvider.notifier)
          .readPassword(cur.accountId);
      if (pwd == null || pwd.isEmpty) return false;
      await login(
        serverUrl: cur.serverUrl,
        account: cur.username,
        password: pwd,
        // 沿用当前槽键：续期不落 url::account 副本，避免 id 槽残留过期 sid。
        serverId: _currentId,
      );
      AppLogger.info('群晖会话已自动续期', data: {'account': cur.username});
      return true;
    } catch (e) {
      AppLogger.warn('群晖会话自动续期失败', data: {'err': e.toString()});
      return false;
    }
  }

  /// 当前激活会话槽标识；未登录为 null。
  String? get activeSessionId => _currentId;

  /// 指定槽是否处于在线状态（内存会话存在）。
  bool isSessionOnline(String key) => _sessions.containsKey(key);

  /// 当前槽被移除后，若仍有剩余在线槽，提升最近使用的剩余槽为当前并回填
  /// API 单例；无剩余槽时保持未登录。避免多槽并行时当前台失效后对外误报全退。
  Future<void> _promoteRemainingSession() async {
    if (_currentId != null || _sessions.isEmpty) return;
    String? nextId;
    try {
      final prefs = await SharedPreferences.getInstance();
      nextId = _pickMostRecentSynoSession(prefs);
    } catch (_) {
      nextId = null;
    }
    nextId ??= _sessions.keys.first;
    final s = _sessions[nextId]!;
    _currentId = nextId;
    _api.restoreSession(
        serverUrl: s.serverUrl,
        sid: s.sid,
        account: s.account,
        deviceId: s.deviceId);
    // 提升后的当前槽要与凭据层 current 指针对齐：否则 current 仍指向已失效
    // 账号，后续历史分桶 / 自动续期会按错账号取值。
    await _syncCurrentAccountToSession(s);
  }

  /// 把凭据层当前账号指针对齐到指定会话槽（端点 + 账号匹配）；凭据列表无
  /// 匹配条目时清空 current，避免指针悬空指向已失效账号。
  Future<void> _syncCurrentAccountToSession(_SynoSession s) async {
    try {
      final accounts = _ref.read(synoAccountsProvider);
      String? matchedId;
      for (final a in accounts.accounts) {
        if (matchesAccountIdentity(a.username, a.serverUrl, s.account, s.serverUrl)) {
          matchedId = a.accountId;
          break;
        }
      }
      if (matchedId != null) {
        await _ref.read(synoAccountsProvider.notifier).setCurrent(matchedId);
      } else {
        await _ref.read(synoAccountsProvider.notifier).clearCurrent();
      }
    } catch (_) {
      // 凭据层未就绪 / 同步失败不影响会话态
    }
  }

  /// 按服务器端点 + 账号查找在线槽键；端点归一化口径与视频侧/编排层一致
  /// （host+port，忽略协议/尾斜杠），账号精确匹配；未命中返回 null。
  ///
  /// 供凭据层账号切换在无注册表 id 的情况下定位已有在线会话，避免二次密码重登。
  String? findOnlineSession(
      {required String serverUrl, required String account}) {
    for (final s in _sessions.values) {
      if (matchesAccountIdentity(s.account, s.serverUrl, account, serverUrl)) {
        return s.id;
      }
    }
    return null;
  }

  /// 当前所有在线会话槽标识（不可变）。
  List<String> onlineSessionIds() => List.unmodifiable(_sessions.keys);

  /// 切换当前激活槽到已在线会话；目标槽不存在时保持现状。
  ///
  /// 切槽时把目标会话回填到 API 单例，避免后续请求携带错 sid/账号。
  void switchTo(String key) {
    final s = _sessions[key];
    if (s == null) return;
    _currentId = key;
    _api.restoreSession(
        serverUrl: s.serverUrl,
        sid: s.sid,
        account: s.account,
        deviceId: s.deviceId);
    state = _derive();
  }

  /// 按槽登出：仅移除目标会话，不影响其他在线会话。
  ///
  /// 目标为当前激活槽时一并解除 API 绑定；非当前槽仅移除内存与分桶。
  Future<void> logoutSession(String key) async {
    final removed = _sessions.remove(key);
    if (removed == null) return;
    await _deleteSessionBucket(key);
    if (_currentId == key) {
      _api.clearSession();
      _currentId = null;
      _isLoading = false;
      _error = null;
      // 仍有其他在线槽时提升最近使用槽为当前，避免对外误报全退。
      await _promoteRemainingSession();
    }
    state = _derive();
  }

  /// 登录后注册表条目 id 确定，把 url 临时槽重挂到 id 槽（内存 + 分桶），
  /// 避免同一会话遗留 url 键副本。旧键桶删除、新键桶写入；失败不影响内存态。
  Future<void> rekeySession(String oldKey, String newId) async {
    if (newId.isEmpty || oldKey == newId) return;
    final s = _sessions.remove(oldKey);
    if (s == null) return;
    final rekeyed = _SynoSession(
      id: newId,
      serverUrl: s.serverUrl,
      account: s.account,
      sid: s.sid,
      deviceId: s.deviceId,
    );
    _sessions[newId] = rekeyed;
    if (_currentId == oldKey) _currentId = newId;
    state = _derive();
    await _deleteSessionBucket(oldKey);
    await _persistSessionBucket(rekeyed);
  }
}

/// 群晖 API 客户端 Provider（全局单例）
final synologyAudioApiProvider = Provider<SynologyAudioApi>((ref) {
  return SynologyAudioApi();
});

/// 歌手简介服务 Provider（Wikipedia，带内存缓存）
final artistInfoServiceProvider = Provider<ArtistInfoService>((ref) {
  final service = ArtistInfoService();
  ref.onDispose(service.dispose);
  return service;
});

/// 群晖认证 Provider
final synologyAuthProvider =
    StateNotifierProvider<SynologyAuthNotifier, SynologyAuthState>(
  (ref) => SynologyAuthNotifier(ref),
);
