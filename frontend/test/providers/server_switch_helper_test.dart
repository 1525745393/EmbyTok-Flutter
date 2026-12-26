// 注册表服务器切换编排回归测试（P1-1 / 阶段 1-B 3b-2）
//
// 背景：登录页快速切换曾在登录目标之前先清理对端会话，目标登录失败时
// 当前可用会话已被销毁（用户被踢回登录页）。服务器管理页已修为「先登录
// 成功再清对端」，本批次把编排收敛到 server_switch_helpers.switchRegistryServer，
// 本文件固定顺序不变量：
// - 目标登录失败（无密码 / 抛错）→ 对端会话必须保留、对端 logout 不得被调用；
// - 目标登录成功 → 仅切激活态与服务模式联动，**保留对端类型会话**（阶段 1-B
//   多会话并行：对端会话后台保留，不再跨类型登出）。

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:embytok_flutter/models/models.dart';
import 'package:embytok_flutter/providers/auth_provider.dart';
import 'package:embytok_flutter/providers/embytok_service_provider.dart';
import 'package:embytok_flutter/providers/server_registry_provider.dart';
import 'package:embytok_flutter/providers/service_mode_provider.dart';
import 'package:embytok_flutter/providers/syno_accounts_provider.dart';
import 'package:embytok_flutter/providers/synology_auth_provider.dart';
import 'package:embytok_flutter/providers/synology_music_provider.dart';
import 'package:embytok_flutter/services/synology_audio_api.dart';
import 'package:embytok_flutter/views/server_switch_helpers.dart';

import '../mocks/mock_services.dart';

/// 只做内存读写的安全存储桩
class _FakeSecureStorage implements FlutterSecureStorage {
  _FakeSecureStorage(this._values);

  final Map<String, String> _values;

  @override
  Future<String?> read(
          {required String key,
          dynamic iOptions,
          dynamic aOptions,
          dynamic lOptions,
          dynamic webOptions,
          dynamic mOptions,
          dynamic wOptions}) async =>
      _values[key];

  @override
  Future<void> write(
      {required String key,
      String? value,
      dynamic iOptions,
      dynamic aOptions,
      dynamic lOptions,
      dynamic webOptions,
      dynamic mOptions,
      dynamic wOptions}) async {
    if (value == null) {
      _values.remove(key);
    } else {
      _values[key] = value;
    }
  }

  @override
  Future<void> delete(
      {required String key,
      dynamic iOptions,
      dynamic aOptions,
      dynamic lOptions,
      dynamic webOptions,
      dynamic mOptions,
      dynamic wOptions}) async {
    _values.remove(key);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// 记录 logout 调用的 Emby 认证桩，可预置已登录态与在线槽。
class _FakeEmbyAuth extends AuthNotifier {
  _FakeEmbyAuth(super.ref);

  int logoutCalls = 0;
  final Set<String> onlineKeys = <String>{};
  String? switchedKey;
  int loginCalls = 0;

  /// 当前激活槽键（兜底按槽登出定位用）。
  String? currentKey;

  /// 多槽内存会话（key → 槽），支撑 findOnlineSession / logoutSession。
  final Map<String, _Slot> slots = {};
  int logoutSessionCalls = 0;
  final List<String> loggedOutKeys = [];

  @override
  String? get activeSessionId => currentKey;

  static String _norm(String url) => url.trim().replaceAll(RegExp(r'/+$'), '');

  @override
  bool isSessionOnline(String key) =>
      onlineKeys.contains(key) || slots.containsKey(key);

  @override
  String? findOnlineSession(
      {required String serverUrl, required String username}) {
    final norm = _norm(serverUrl);
    for (final s in slots.values) {
      if (_norm(s.url) == norm && s.account == username) return s.id;
    }
    return null;
  }

  @override
  Future<void> logoutSession(String key) async {
    logoutSessionCalls++;
    loggedOutKeys.add(key);
    slots.remove(key);
    onlineKeys.remove(key);
    if (slots.isEmpty) state = const AuthState();
  }

  @override
  void switchTo(String key) {
    switchedKey = key;
    state = const AuthState(
      isAuthenticated: true,
      embyServerUrl: 'http://emby2.test:8096',
    );
  }

  @override
  Future<void> login(String embyServerUrl, String username, String password,
      {String? backendUrl, String? serverId}) async {
    loginCalls++;
  }

  @override
  Future<void> logout() async {
    logoutCalls++;
    state = const AuthState();
  }
}

/// 群晖桩内存会话槽（L-5 回归用）。
class _Slot {
  const _Slot(this.id, this.url, this.account);
  final String id;
  final String url;
  final String account;
}

/// 记录 logout 调用的群晖认证桩，可预置已登录态与在线槽。
class _FakeSynoAuth extends SynologyAuthNotifier {
  _FakeSynoAuth(super.ref);

  int logoutCalls = 0;
  final Set<String> onlineKeys = <String>{};
  String? switchedKey;
  int restoreCalls = 0;
  int loginCalls = 0;

  /// 当前激活槽键（兜底按槽登出定位用）。
  String? currentKey;

  /// 多槽内存会话（key → 槽），支撑 findOnlineSession / logoutSession。
  final Map<String, _Slot> slots = {};
  int logoutSessionCalls = 0;
  final List<String> loggedOutKeys = [];

  @override
  String? get activeSessionId => currentKey;

  static String _norm(String url) => url.trim().replaceAll(RegExp(r'/+$'), '');

  @override
  bool isSessionOnline(String key) =>
      onlineKeys.contains(key) || slots.containsKey(key);

  @override
  String? findOnlineSession(
      {required String serverUrl, required String account}) {
    final norm = _norm(serverUrl);
    for (final s in slots.values) {
      if (_norm(s.url) == norm && s.account == account) return s.id;
    }
    return null;
  }

  @override
  Future<void> logoutSession(String key) async {
    logoutSessionCalls++;
    loggedOutKeys.add(key);
    slots.remove(key);
    onlineKeys.remove(key);
    if (slots.isEmpty) state = const SynologyAuthState();
  }

  @override
  void switchTo(String key) {
    switchedKey = key;
    state = const SynologyAuthState(
      isLoggedIn: true,
      serverUrl: 'http://nas.test:5000',
      account: 'nas-user',
      sid: 'sid',
    );
  }

  @override
  Future<void> restoreSession({
    required String serverUrl,
    required String account,
    required String sid,
    String? serverId,
    String? deviceId,
  }) async {
    restoreCalls++;
  }

  @override
  Future<void> login({
    required String serverUrl,
    required String account,
    required String password,
    String? otpCode,
    String? serverId,
  }) async {
    loginCalls++;
  }

  @override
  Future<void> logout() async {
    logoutCalls++;
    state = const SynologyAuthState();
  }
}

/// 群晖 API fake：restoreSession no-op，getGenres 返回空列表视为校验通过。
class _FakeSynoAudioApi extends SynologyAudioApi {
  @override
  void restoreSession(
      {required String serverUrl,
      required String sid,
      String? account,
      String? deviceId}) {}

  @override
  Future<List<AudioGenre>> getGenres({int offset = 0, int limit = 200}) async =>
      [];
}

/// 群晖 API fake：getGenres 抛错，模拟 sid 恢复后校验不通过（会话已失效）。
class _FailingGenresApi extends SynologyAudioApi {
  @override
  Future<List<AudioGenre>> getGenres({int offset = 0, int limit = 200}) =>
      throw Exception('sid 已失效');
}

/// 音乐库 no-op notifier：loadHomeData 不触网，避免编排重载走到真实 API。
class _NoopMusicNotifier extends SynologyMusicNotifier {
  _NoopMusicNotifier(super.ref);

  @override
  Future<void> loadHomeData({bool force = false}) async {}
}

/// 记录 reset / loadHomeData 调用次序的音乐桩，用于校验删除清理先 reset 再重载。
class _RecordingMusicNotifier extends SynologyMusicNotifier {
  _RecordingMusicNotifier(super.ref);

  final List<String> callOrder = <String>[];

  @override
  void reset() => callOrder.add('reset');

  @override
  Future<void> loadHomeData({bool force = false}) async {
    callOrder.add('loadHomeData');
  }
}

ServerProfile _profile({
  required String id,
  required ServerKind kind,
  required String url,
  required String username,
}) {
  return ServerProfile(
    id: id,
    kind: kind,
    name: id,
    url: url,
    username: username,
    lastUsed: DateTime(2026, 1, 1),
    service: defaultServiceForKind(kind),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late WidgetRef capturedRef;
  _FakeEmbyAuth? embyAuth;
  _FakeSynoAuth? synoAuth;
  _RecordingMusicNotifier? musicRecording;

  Widget buildHost({
    required _FakeSecureStorage storage,
    bool withEmby = false,
    bool withSyno = false,
    bool withSynoApi = false,
    bool withMusicNoop = false,
    bool withMusicRecording = false,
    MockEmbytokService? mockService,
    SynologyAudioApi? synoApi,
  }) {
    return ProviderScope(
      overrides: [
        secureStorageProvider.overrideWithValue(storage),
        if (withEmby)
          authProvider.overrideWith((ref) => embyAuth = _FakeEmbyAuth(ref)),
        if (withSyno)
          synologyAuthProvider
              .overrideWith((ref) => synoAuth = _FakeSynoAuth(ref)),
        if (withSynoApi)
          synologyAudioApiProvider
              .overrideWith((ref) => synoApi ?? _FakeSynoAudioApi()),
        if (withMusicRecording)
          synologyMusicProvider.overrideWith((ref) {
            musicRecording = _RecordingMusicNotifier(ref);
            return musicRecording!;
          }),
        if (withMusicNoop)
          synologyMusicProvider.overrideWith((ref) => _NoopMusicNotifier(ref)),
        if (mockService != null)
          embytokServiceProvider.overrideWithValue(mockService),
        serviceModeProvider.overrideWith((ref) => ServiceModeNotifier()),
      ],
      child: MaterialApp(
        home: Consumer(
          builder: (context, ref, _) {
            capturedRef = ref;
            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }

  testWidgets('跨类型切群晖失败（无保存密码）：返回 missingPassword、对端 Emby 会话保留', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final storage = _FakeSecureStorage({});

    await tester.pumpWidget(buildHost(storage: storage, withEmby: true));
    await tester.pumpAndSettle();
    capturedRef.read(authProvider);
    embyAuth!.state = const AuthState(
      isAuthenticated: true,
      embyServerUrl: 'http://emby.test:8096',
      token: 'tok',
    );

    await capturedRef.read(serverRegistryProvider.notifier).add(
          _profile(
            id: 'srv_nas',
            kind: ServerKind.synology,
            url: 'http://nas.test:5000',
            username: 'nas-user',
          ),
        );
    final nas = capturedRef.read(serverRegistryProvider).single;

    // P3-1：群晖无保存密码与视频类口径一致，返回 missingPassword 专用结果，不抛异常
    final outcome = await switchRegistryServer(capturedRef, nas, storage);
    expect(outcome, ServerSwitchOutcome.missingPassword);

    // 顺序不变量：对端 Emby 会话不得被清理
    expect(embyAuth!.logoutCalls, 0, reason: '目标登录失败时不得先 purge 对端会话');
    expect(capturedRef.read(authProvider).isAuthenticated, isTrue);
  });

  testWidgets('跨类型切视频失败（无保存密码）：对端群晖会话保留', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final storage = _FakeSecureStorage({});

    await tester.pumpWidget(buildHost(storage: storage, withSyno: true));
    await tester.pumpAndSettle();
    capturedRef.read(synologyAuthProvider);
    synoAuth!.state = const SynologyAuthState(
      isLoggedIn: true,
      serverUrl: 'http://nas.test:5000',
      account: 'nas-user',
      sid: 'sid',
    );

    await capturedRef.read(serverRegistryProvider.notifier).add(
          _profile(
            id: 'srv_emby2',
            kind: ServerKind.emby,
            url: 'http://emby2.test:8096',
            username: 'emby-user2',
          ),
        );
    final emby2 = capturedRef.read(serverRegistryProvider).single;

    final outcome = await switchRegistryServer(capturedRef, emby2, storage);

    expect(outcome, ServerSwitchOutcome.missingPassword);
    expect(synoAuth!.logoutCalls, 0, reason: '无保存密码返回前不得清理对端群晖会话');
    expect(capturedRef.read(synologyAuthProvider).isLoggedIn, isTrue);
  });

  testWidgets('成功跨类型切换：保留对端群晖会话、更新激活态并联动视频模式', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final storage = _FakeSecureStorage({
      serverPasswordKey('srv_emby2'): 'emby-pass',
    });
    final mockService = MockEmbytokService();
    when(mockService.login(
      embyServerUrl: anyNamed('embyServerUrl'),
      username: anyNamed('username'),
      password: anyNamed('password'),
    )).thenAnswer((_) async =>
        const User(id: 'u1', name: 'emby-user2', accessToken: 'tok'));

    await tester.pumpWidget(buildHost(
      storage: storage,
      withSyno: true,
      mockService: mockService,
    ));
    await tester.pumpAndSettle();
    capturedRef.read(synologyAuthProvider);
    synoAuth!.state = const SynologyAuthState(
      isLoggedIn: true,
      serverUrl: 'http://nas.test:5000',
      account: 'nas-user',
      sid: 'sid',
    );
    await capturedRef
        .read(serviceModeProvider.notifier)
        .setMode(AppServiceMode.music);

    await capturedRef.read(serverRegistryProvider.notifier).add(
          _profile(
            id: 'srv_emby2',
            kind: ServerKind.emby,
            url: 'http://emby2.test:8096',
            username: 'emby-user2',
          ),
          password: 'emby-pass',
        );
    final emby2 = capturedRef.read(serverRegistryProvider).single;

    final outcome = await switchRegistryServer(capturedRef, emby2, storage);

    expect(outcome, ServerSwitchOutcome.switched);
    // 阶段 1-B：跨类型切换保留对端群晖会话，不登出
    expect(synoAuth!.logoutCalls, 0, reason: '多会话并行下切换到视频不应登出后台群晖会话');
    expect(capturedRef.read(synologyAuthProvider).isLoggedIn, isTrue);
    // 激活态切到目标
    expect(capturedRef.read(activeServerIdProvider), 'srv_emby2');
    // 模式联动到视频
    expect(capturedRef.read(serviceModeProvider), AppServiceMode.video);
  });

  testWidgets('成功跨类型切群晖：保留对端 Emby 会话、更新激活态并联动音乐模式', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final storage = _FakeSecureStorage({
      serverSynoSidKey('srv_nas'): 'sid',
    });

    await tester.pumpWidget(buildHost(
      storage: storage,
      withEmby: true,
      withSyno: true,
      withSynoApi: true,
    ));
    await tester.pumpAndSettle();
    capturedRef.read(authProvider);
    embyAuth!.state = const AuthState(
      isAuthenticated: true,
      embyServerUrl: 'http://emby.test:8096',
      token: 'tok',
    );
    await capturedRef
        .read(serviceModeProvider.notifier)
        .setMode(AppServiceMode.video);

    await capturedRef.read(serverRegistryProvider.notifier).add(
          _profile(
            id: 'srv_nas',
            kind: ServerKind.synology,
            url: 'http://nas.test:5000',
            username: 'nas-user',
          ),
        );
    final nas = capturedRef.read(serverRegistryProvider).single;

    final outcome = await switchRegistryServer(capturedRef, nas, storage);

    expect(outcome, ServerSwitchOutcome.switched);
    // 阶段 1-B：跨类型切换保留对端 Emby 会话，不登出
    expect(embyAuth!.logoutCalls, 0, reason: '多会话并行下切换到群晖不应登出后台视频会话');
    expect(capturedRef.read(authProvider).isAuthenticated, isTrue);
    // 激活态切到群晖目标
    expect(capturedRef.read(activeServerIdProvider), 'srv_nas');
    // 模式联动到音乐
    expect(capturedRef.read(serviceModeProvider), AppServiceMode.music);
  });

  testWidgets('群晖 sid 恢复校验失败且无保存密码：清除失效 sid 后返回 missingPassword', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final storage = _FakeSecureStorage({
      serverSynoSidKey('srv_nas'): 'dead-sid',
    });

    await tester.pumpWidget(buildHost(
      storage: storage,
      withSyno: true,
      withSynoApi: true,
      synoApi: _FailingGenresApi(),
    ));
    await tester.pumpAndSettle();
    capturedRef.read(synologyAuthProvider);

    await capturedRef.read(serverRegistryProvider.notifier).add(
          _profile(
            id: 'srv_nas',
            kind: ServerKind.synology,
            url: 'http://nas.test:5000',
            username: 'nas-user',
          ),
        );
    final nas = capturedRef.read(serverRegistryProvider).single;

    final outcome = await switchRegistryServer(capturedRef, nas, storage);
    expect(outcome, ServerSwitchOutcome.missingPassword);

    // 失效 sid 必须从注册表清除，下次切换不再拿失效 sid 做无效恢复校验。
    expect(await storage.read(key: serverSynoSidKey('srv_nas')), isNull,
        reason: 'sid 校验失败后注册表保存的失效 sid 应被清除');
  });

  // ---- P1-2：删除注册表服务器时清掉匹配的活会话 ----

  testWidgets('删除当前已登录的 Emby 服务器：登出视频会话', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final storage = _FakeSecureStorage({});

    await tester.pumpWidget(buildHost(storage: storage, withEmby: true));
    await tester.pumpAndSettle();
    capturedRef.read(authProvider);
    embyAuth!.currentKey = 'srv_emby';
    embyAuth!.state = const AuthState(
      isAuthenticated: true,
      embyServerUrl: 'http://emby.test:8096',
      token: 'tok',
    );

    final server = _profile(
      id: 'srv_emby',
      kind: ServerKind.emby,
      url: 'http://emby.test:8096',
      username: 'emby-user',
    );

    await logoutMatchingSession(capturedRef, server);

    expect(embyAuth!.logoutSessionCalls, 1, reason: '兜底按槽登出当前视频槽');
    expect(embyAuth!.loggedOutKeys, ['srv_emby']);
    expect(embyAuth!.logoutCalls, 0, reason: '兜底不得调全局 logout');
    expect(capturedRef.read(authProvider).isAuthenticated, isFalse);
  });

  testWidgets('删除另一台并行 Emby：按槽登出目标槽，不连带清其他在线视频槽', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final storage = _FakeSecureStorage({});

    await tester.pumpWidget(buildHost(storage: storage, withEmby: true));
    await tester.pumpAndSettle();
    capturedRef.read(authProvider);

    const slotA = 'url::http://emby-a.test:8096::alice';
    embyAuth!.slots[slotA] =
        const _Slot(slotA, 'http://emby-a.test:8096', 'alice');
    embyAuth!.slots['srv_emby_b'] =
        const _Slot('srv_emby_b', 'http://emby-b.test:8096', 'bob');
    embyAuth!.onlineKeys
      ..add(slotA)
      ..add('srv_emby_b');
    embyAuth!.state = const AuthState(
      isAuthenticated: true,
      embyServerUrl: 'http://emby-a.test:8096',
      token: 'tok-a',
    );

    final server = _profile(
      id: 'srv_emby_a',
      kind: ServerKind.emby,
      url: 'http://emby-a.test:8096',
      username: 'alice',
    );

    await logoutMatchingSession(capturedRef, server);

    expect(embyAuth!.logoutSessionCalls, 1);
    expect(embyAuth!.loggedOutKeys, [slotA]);
    expect(embyAuth!.logoutCalls, 0, reason: '不得全局 logout 连带清掉其他并行视频槽');
    expect(
      embyAuth!.findOnlineSession(
          serverUrl: 'http://emby-b.test:8096', username: 'bob'),
      'srv_emby_b',
      reason: '另一台并行视频槽必须保留',
    );
  });

  testWidgets('删除当前已登录视频走兜底：按槽登出当前槽，不连带其他并行视频槽', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final storage = _FakeSecureStorage({});

    await tester.pumpWidget(buildHost(storage: storage, withEmby: true));
    await tester.pumpAndSettle();
    capturedRef.read(authProvider);

    // 另一台并行在线槽（保留）；当前槽未在 slots 中登记（历史/旧镜像），
    // find 定位不到，走 host 匹配兜底按槽登出。
    const slotOther = 'srv_emby_b';
    embyAuth!.slots[slotOther] =
        const _Slot(slotOther, 'http://emby-b.test:8096', 'bob');
    embyAuth!.onlineKeys.add(slotOther);
    embyAuth!.currentKey = 'srv_emby_c';
    embyAuth!.state = const AuthState(
      isAuthenticated: true,
      embyServerUrl: 'http://emby-c.test:8096',
      token: 'tok-c',
    );

    final server = _profile(
      id: 'srv_emby_c',
      kind: ServerKind.emby,
      url: 'http://emby-c.test:8096',
      username: 'alice',
    );

    await logoutMatchingSession(capturedRef, server);

    expect(embyAuth!.logoutSessionCalls, 1);
    expect(embyAuth!.loggedOutKeys, ['srv_emby_c']);
    expect(embyAuth!.logoutCalls, 0, reason: '兜底不得全局 logout 连带清掉其他并行视频槽');
    expect(
      embyAuth!.findOnlineSession(
          serverUrl: 'http://emby-b.test:8096', username: 'bob'),
      slotOther,
      reason: '另一台并行视频槽必须保留',
    );
  });

  testWidgets('删除当前已登录的群晖服务器：登出群晖会话', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final storage = _FakeSecureStorage({});

    await tester.pumpWidget(buildHost(storage: storage, withSyno: true));
    await tester.pumpAndSettle();
    capturedRef.read(synologyAuthProvider);
    synoAuth!.currentKey = 'srv_nas';
    synoAuth!.state = const SynologyAuthState(
      isLoggedIn: true,
      serverUrl: 'http://nas.test:5000',
      account: 'nas-user',
      sid: 'sid',
    );

    final server = _profile(
      id: 'srv_nas',
      kind: ServerKind.synology,
      url: 'http://nas.test:5000',
      username: 'nas-user',
    );

    await logoutMatchingSession(capturedRef, server);

    expect(synoAuth!.logoutSessionCalls, 1, reason: '兜底按槽登出当前群晖槽');
    expect(synoAuth!.loggedOutKeys, ['srv_nas']);
    expect(synoAuth!.logoutCalls, 0, reason: '兜底不得调全局 logout');
    expect(capturedRef.read(synologyAuthProvider).isLoggedIn, isFalse);
  });

  testWidgets('登出另一台并行群晖：按槽登出目标槽，不连带清其他在线群晖槽', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final storage = _FakeSecureStorage({});

    await tester.pumpWidget(buildHost(storage: storage, withSyno: true));
    await tester.pumpAndSettle();
    capturedRef.read(synologyAuthProvider);

    // 两台群晖并行在线：A(alice@nas-a)、B(bob@nas-b)。A 用旧 url 槽键模拟 id 未命中。
    const slotA = 'url::http://nas-a.test:5000::alice';
    synoAuth!.slots[slotA] =
        const _Slot(slotA, 'http://nas-a.test:5000', 'alice');
    synoAuth!.slots['srv_nas_b'] =
        const _Slot('srv_nas_b', 'http://nas-b.test:5000', 'bob');
    synoAuth!.onlineKeys
      ..add(slotA)
      ..add('srv_nas_b');
    synoAuth!.state = const SynologyAuthState(
      isLoggedIn: true,
      serverUrl: 'http://nas-a.test:5000',
      account: 'alice',
      sid: 'sid-a',
    );

    // 注册表目标条目 id 与 A 槽键不同（旧 url 槽 / 历史数据），走 id 未命中后的定位兜底。
    final server = _profile(
      id: 'srv_nas_a',
      kind: ServerKind.synology,
      url: 'http://nas-a.test:5000',
      username: 'alice',
    );

    await logoutRegistrySession(capturedRef, server);

    // 目标槽按槽登出；全局 logout 未被调用，B 槽保留。
    expect(synoAuth!.logoutSessionCalls, 1);
    expect(synoAuth!.loggedOutKeys, [slotA]);
    expect(synoAuth!.logoutCalls, 0, reason: '不得全局 logout 连带清掉其他并行群晖槽');
    expect(
      synoAuth!.findOnlineSession(
          serverUrl: 'http://nas-b.test:5000', account: 'bob'),
      'srv_nas_b',
      reason: '另一台并行群晖槽必须保留',
    );
  });

  testWidgets('删除当前已登录群晖走兜底：按槽登出当前槽，不连带其他并行群晖槽', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final storage = _FakeSecureStorage({});

    await tester.pumpWidget(buildHost(storage: storage, withSyno: true));
    await tester.pumpAndSettle();
    capturedRef.read(synologyAuthProvider);

    // 另一台并行在线槽（保留）；当前槽未在 slots 中登记（历史/旧镜像），
    // find 定位不到，走 host + 账号匹配兜底按槽登出。
    const slotOther = 'srv_nas_b';
    synoAuth!.slots[slotOther] =
        const _Slot(slotOther, 'http://nas-b.test:5000', 'bob');
    synoAuth!.onlineKeys.add(slotOther);
    synoAuth!.currentKey = 'srv_nas_c';
    synoAuth!.state = const SynologyAuthState(
      isLoggedIn: true,
      serverUrl: 'http://nas-c.test:5000',
      account: 'alice',
      sid: 'sid-c',
    );

    final server = _profile(
      id: 'srv_nas_c',
      kind: ServerKind.synology,
      url: 'http://nas-c.test:5000',
      username: 'alice',
    );

    await logoutMatchingSession(capturedRef, server);

    expect(synoAuth!.logoutSessionCalls, 1);
    expect(synoAuth!.loggedOutKeys, ['srv_nas_c']);
    expect(synoAuth!.logoutCalls, 0, reason: '兜底不得全局 logout 连带清掉其他并行群晖槽');
    expect(
      synoAuth!.findOnlineSession(
          serverUrl: 'http://nas-b.test:5000', account: 'bob'),
      slotOther,
      reason: '另一台并行群晖槽必须保留',
    );
  });

  testWidgets('删除 host 不匹配的服务器：现有会话保留、不登出', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final storage = _FakeSecureStorage({});

    await tester.pumpWidget(
      buildHost(storage: storage, withEmby: true, withSyno: true),
    );
    await tester.pumpAndSettle();
    capturedRef.read(authProvider);
    capturedRef.read(synologyAuthProvider);
    embyAuth!.state = const AuthState(
      isAuthenticated: true,
      embyServerUrl: 'http://other.test:8096',
      token: 'tok',
    );
    synoAuth!.state = const SynologyAuthState(
      isLoggedIn: true,
      serverUrl: 'http://other-nas.test:5000',
      account: 'u',
      sid: 'sid',
    );

    final server = _profile(
      id: 'srv_emby2',
      kind: ServerKind.emby,
      url: 'http://emby2.test:8096',
      username: 'emby-user2',
    );

    await logoutMatchingSession(capturedRef, server);

    expect(embyAuth!.logoutCalls, 0, reason: 'host 不匹配不得登出现有视频会话');
    expect(synoAuth!.logoutCalls, 0, reason: '视频类删除不得登出群晖会话');
    expect(capturedRef.read(authProvider).isAuthenticated, isTrue);
  });

  testWidgets('删除未登录状态下的服务器：不触发登出', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final storage = _FakeSecureStorage({});

    await tester.pumpWidget(
      buildHost(storage: storage, withEmby: true, withSyno: true),
    );
    await tester.pumpAndSettle();
    capturedRef.read(authProvider);
    capturedRef.read(synologyAuthProvider);

    final server = _profile(
      id: 'srv_emby',
      kind: ServerKind.emby,
      url: 'http://emby.test:8096',
      username: 'emby-user',
    );

    await logoutMatchingSession(capturedRef, server);

    expect(embyAuth!.logoutCalls, 0);
    expect(synoAuth!.logoutCalls, 0);
  });

  // ---- 阶段 3-A：目标槽已在线时直接切槽，免一次网络登录/恢复 ----

  testWidgets('视频目标已在线：直接切槽，免保存凭据重登', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final storage = _FakeSecureStorage({}); // 无保存密码

    await tester.pumpWidget(buildHost(storage: storage, withEmby: true));
    await tester.pumpAndSettle();
    capturedRef.read(authProvider);
    embyAuth!.onlineKeys.add('srv_emby2');

    await capturedRef.read(serverRegistryProvider.notifier).add(
          _profile(
            id: 'srv_emby2',
            kind: ServerKind.emby,
            url: 'http://emby2.test:8096',
            username: 'emby-user2',
          ),
        );
    final target = capturedRef.read(serverRegistryProvider).single;

    final outcome = await switchRegistryServer(capturedRef, target, storage);

    expect(outcome, ServerSwitchOutcome.switched);
    expect(embyAuth!.loginCalls, 0, reason: '已在线槽不应走密码登录');
    expect(embyAuth!.switchedKey, 'srv_emby2');
    expect(capturedRef.read(activeServerIdProvider), 'srv_emby2');
    expect(capturedRef.read(serviceModeProvider), AppServiceMode.video);
  });

  testWidgets('群晖目标已在线：直接切槽，免 sid 恢复与密码登录', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final storage = _FakeSecureStorage({});

    await tester.pumpWidget(buildHost(
      storage: storage,
      withSyno: true,
      withSynoApi: true,
    ));
    await tester.pumpAndSettle();
    capturedRef.read(synologyAuthProvider);
    await capturedRef
        .read(serviceModeProvider.notifier)
        .setMode(AppServiceMode.video);
    synoAuth!.onlineKeys.add('srv_nas');

    await capturedRef.read(serverRegistryProvider.notifier).add(
          _profile(
            id: 'srv_nas',
            kind: ServerKind.synology,
            url: 'http://nas.test:5000',
            username: 'nas-user',
          ),
        );
    final target = capturedRef.read(serverRegistryProvider).single;

    final outcome = await switchRegistryServer(capturedRef, target, storage);

    expect(outcome, ServerSwitchOutcome.switched);
    expect(synoAuth!.restoreCalls, 0, reason: '已在线槽不应走 sid 恢复校验');
    expect(synoAuth!.loginCalls, 0, reason: '已在线槽不应走密码登录');
    expect(synoAuth!.switchedKey, 'srv_nas');
    expect(capturedRef.read(activeServerIdProvider), 'srv_nas');
    expect(capturedRef.read(serviceModeProvider), AppServiceMode.music);
  });

  // ---- F-1：编排切群晖台后，凭据层 current 必须跟随到目标账号 ----

  testWidgets('群晖目标已在线直切：凭据层 current 同步到目标账号', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final storage = _FakeSecureStorage({});

    await tester.pumpWidget(buildHost(
      storage: storage,
      withSyno: true,
      withSynoApi: true,
      withMusicNoop: true,
    ));
    await tester.pumpAndSettle();
    capturedRef.read(synologyAuthProvider);
    synoAuth!.onlineKeys.add('srv_nas_b');

    // 凭据层预置两个群晖账号：A 为初始 current，B 为待切换目标。
    // 先等构造期异步 `_load()` 落定，避免其回填空 prefs 覆盖写入的 state。
    capturedRef.read(synoAccountsProvider);
    await tester.pump(const Duration(milliseconds: 10));
    final accounts = capturedRef.read(synoAccountsProvider.notifier);
    await accounts.addAccount(
        serverUrl: 'http://nas-a.test:5000',
        username: 'alice',
        password: 'pwd-a');
    final accountB = await accounts.addAccount(
        serverUrl: 'http://nas-b.test:5000',
        username: 'bob',
        password: 'pwd-b');
    // 新账号不抢占 current：初始 current 仍是 A。
    expect(capturedRef.read(synoAccountsProvider).current?.username, 'alice');

    await capturedRef.read(serverRegistryProvider.notifier).add(
          _profile(
            id: 'srv_nas_b',
            kind: ServerKind.synology,
            url: 'http://nas-b.test:5000',
            username: 'bob',
          ),
        );
    final target = capturedRef.read(serverRegistryProvider).single;

    final outcome = await switchRegistryServer(capturedRef, target, storage);

    expect(outcome, ServerSwitchOutcome.switched);
    // 切到目标群晖后 current 必须跟随：否则自动续期按陈旧账号取密码、
    // 历史/歌单/事件/发现偏好落到旧账号分桶。
    expect(capturedRef.read(synoAccountsProvider).current?.accountId,
        accountB.accountId);
  });

  // ---- O-1：兜底登出定位必须含端口，同 host 不同端口不得误登出 ----

  testWidgets('视频兜底：同 host 不同端口不匹配，不误登出当前槽', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final storage = _FakeSecureStorage({});

    await tester.pumpWidget(buildHost(storage: storage, withEmby: true));
    await tester.pumpAndSettle();
    capturedRef.read(authProvider);
    embyAuth!.currentKey = 'srv_emby_c';
    embyAuth!.state = const AuthState(
      isAuthenticated: true,
      embyServerUrl: 'http://emby-c.test:8096',
      token: 'tok-c',
    );

    // 同主机、不同端口的条目（另一台视频服务）。
    final server = _profile(
      id: 'srv_emby_c',
      kind: ServerKind.emby,
      url: 'http://emby-c.test:8097',
      username: 'alice',
    );

    await logoutMatchingSession(capturedRef, server);

    expect(embyAuth!.logoutSessionCalls, 0,
        reason: '端口不同端点不匹配，兜底不得登出当前槽');
    expect(capturedRef.read(authProvider).isAuthenticated, isTrue);
  });

  // ---- O-15：兜底登出必须同账号，同端点不同账号不得误登出 ----

  testWidgets('视频兜底：同端点不同账号不匹配，不误登出当前槽', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final storage = _FakeSecureStorage({});

    await tester.pumpWidget(buildHost(storage: storage, withEmby: true));
    await tester.pumpAndSettle();
    capturedRef.read(authProvider);
    embyAuth!.currentKey = 'srv_emby_c';
    embyAuth!.state = const AuthState(
      isAuthenticated: true,
      embyServerUrl: 'http://emby-c.test:8096',
      loginName: 'bob',
      token: 'tok-c',
    );

    // 同端点、不同账号的条目（另一台视频服务的用户）。
    final server = _profile(
      id: 'srv_emby_c',
      kind: ServerKind.emby,
      url: 'http://emby-c.test:8096',
      username: 'alice',
    );

    await logoutMatchingSession(capturedRef, server);

    expect(embyAuth!.logoutSessionCalls, 0,
        reason: '账号不同，兜底不得登出当前槽');
    expect(capturedRef.read(authProvider).isAuthenticated, isTrue);
  });

  testWidgets('群晖兜底：同 host 不同端口不匹配，不误登出当前槽', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final storage = _FakeSecureStorage({});

    await tester.pumpWidget(buildHost(storage: storage, withSyno: true));
    await tester.pumpAndSettle();
    capturedRef.read(synologyAuthProvider);
    synoAuth!.currentKey = 'srv_nas_c';
    synoAuth!.state = const SynologyAuthState(
      isLoggedIn: true,
      serverUrl: 'http://nas-c.test:5000',
      account: 'alice',
      sid: 'sid-c',
    );

    // 同主机、不同端口、账号相同的条目（另一台群晖）。
    final server = _profile(
      id: 'srv_nas_c',
      kind: ServerKind.synology,
      url: 'http://nas-c.test:5001',
      username: 'alice',
    );

    await logoutMatchingSession(capturedRef, server);

    expect(synoAuth!.logoutSessionCalls, 0,
        reason: '端口不同端点不匹配，兜底不得登出当前槽');
    expect(capturedRef.read(synologyAuthProvider).isLoggedIn, isTrue);
  });

  testWidgets('群晖兜底：同端点不同账号不匹配，不误登出当前槽', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final storage = _FakeSecureStorage({});

    await tester.pumpWidget(buildHost(storage: storage, withSyno: true));
    await tester.pumpAndSettle();
    capturedRef.read(synologyAuthProvider);
    synoAuth!.currentKey = 'srv_nas_c';
    synoAuth!.state = const SynologyAuthState(
      isLoggedIn: true,
      serverUrl: 'http://nas-c.test:5000',
      account: 'bob',
      sid: 'sid-c',
    );

    // 同端点、不同账号的条目（另一台群晖用户）。
    final server = _profile(
      id: 'srv_nas_c',
      kind: ServerKind.synology,
      url: 'http://nas-c.test:5000',
      username: 'alice',
    );

    await logoutMatchingSession(capturedRef, server);

    expect(synoAuth!.logoutSessionCalls, 0,
        reason: '账号不同，兜底不得登出当前槽');
    expect(capturedRef.read(synologyAuthProvider).isLoggedIn, isTrue);
  });

  // ---- O-2：切到凭据层无匹配的群晖条目时，清空 current 避免分桶污染 ----

  testWidgets('群晖切换到无匹配凭据账号：current 被清空落默认桶', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final storage = _FakeSecureStorage({});

    await tester.pumpWidget(buildHost(
      storage: storage,
      withSyno: true,
      withSynoApi: true,
      withMusicNoop: true,
    ));
    await tester.pumpAndSettle();
    capturedRef.read(synologyAuthProvider);
    synoAuth!.onlineKeys.add('srv_nas_b');

    // 凭据层预置账号 A（初始 current）；目标条目 B 不在凭据列表（未记住密码 /
    // 纯注册表登录）。
    capturedRef.read(synoAccountsProvider);
    await tester.pump(const Duration(milliseconds: 10));
    final accounts = capturedRef.read(synoAccountsProvider.notifier);
    await accounts.addAccount(
        serverUrl: 'http://nas-a.test:5000', username: 'alice', password: 'pwd-a');
    expect(capturedRef.read(synoAccountsProvider).current?.username, 'alice');

    await capturedRef.read(serverRegistryProvider.notifier).add(
          _profile(
            id: 'srv_nas_b',
            kind: ServerKind.synology,
            url: 'http://nas-b.test:5000',
            username: 'bob',
          ),
        );
    final target = capturedRef.read(serverRegistryProvider).single;

    final outcome = await switchRegistryServer(capturedRef, target, storage);

    expect(outcome, ServerSwitchOutcome.switched);
    // 凭据层无 B 匹配：清空 current，避免本次会话历史/事件/歌单写到 A 分桶。
    expect(capturedRef.read(synoAccountsProvider).currentAccountId, isNull);
  });

  // ---- O-3：删除清理先 reset 清残留缓存，再重载当前有效会话 ----

  testWidgets('resetSynoMusicAndReload：先 reset 再强制重载', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final storage = _FakeSecureStorage({});

    await tester.pumpWidget(buildHost(
      storage: storage,
      withSyno: true,
      withMusicRecording: true,
    ));
    await tester.pumpAndSettle();

    await resetSynoMusicAndReload(capturedRef);

    expect(musicRecording!.callOrder, ['reset', 'loadHomeData'],
        reason: '删除链路必须先清被删账号残留缓存，再重载当前会话数据');
  });
}
