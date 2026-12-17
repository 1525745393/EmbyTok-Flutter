// AuthNotifier 状态机测试：验证登录、登出的状态流转

import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:embytok_flutter/models/models.dart';
import 'package:embytok_flutter/providers/auth_provider.dart';
import 'package:embytok_flutter/providers/embytok_service_provider.dart';
import 'package:embytok_flutter/providers/server_registry_provider.dart';
import 'package:embytok_flutter/services/api_client.dart';
import 'package:embytok_flutter/utils/constants.dart';

import '../mocks/mock_services.dart';
import '../mocks/mock_secure_storage.dart';

void main() {
  // 初始化测试绑定：FlutterSecureStorage 依赖平台通道，必须先初始化 binding
  TestWidgetsFlutterBinding.ensureInitialized();

  group('AuthState', () {
    test('初始状态正确', () {
      const state = AuthState();
      expect(state.isAuthenticated, false);
      expect(state.user, isNull);
      expect(state.backendUrl, isNull);
      expect(state.embyServerUrl, isNull);
      expect(state.token, isNull);
      expect(state.isLoading, false);
      expect(state.error, isNull);
    });

    test('copyWith 正确更新字段', () {
      const original = AuthState();
      const user = User(id: 'user-1', name: 'test', accessToken: 'token');

      final updated = original.copyWith(
        isAuthenticated: true,
        user: user,
        backendUrl: 'http://backend',
        embyServerUrl: 'http://emby',
        token: 'token',
        isLoading: true,
        error: 'error',
      );

      expect(updated.isAuthenticated, true);
      expect(updated.user, user);
      expect(updated.backendUrl, 'http://backend');
      expect(updated.embyServerUrl, 'http://emby');
      expect(updated.token, 'token');
      expect(updated.isLoading, true);
      expect(updated.error, 'error');
    });

    test('copyWith 未指定字段保持原值', () {
      const user = User(id: 'user-1', name: 'test', accessToken: 'token');
      const original = AuthState(
        isAuthenticated: true,
        user: user,
        backendUrl: 'http://backend',
      );

      final updated = original.copyWith(isLoading: true);

      expect(updated.isAuthenticated, true);
      expect(updated.user, user);
      expect(updated.backendUrl, 'http://backend');
      expect(updated.isLoading, true);
    });
  });

  group('AuthNotifier', () {
    late MockEmbytokService mockService;
    // 注入 mock secure storage，避免触发真实平台通道调用
    late MockFlutterSecureStorage mockSecureStorage;
    late ProviderContainer container;

    setUp(() {
      // 设置 SharedPreferences 初始值（空）
      SharedPreferences.setMockInitialValues({});
      mockService = MockEmbytokService();
      mockSecureStorage = MockFlutterSecureStorage();
    });

    tearDown(() {
      container.dispose();
    });

    // 统一创建带 secure storage override 的容器
    ProviderContainer createContainer() {
      return ProviderContainer(
        overrides: [
          embytokServiceProvider.overrideWithValue(mockService),
          secureStorageProvider.overrideWithValue(mockSecureStorage),
          authProvider.overrideWith(
            (ref) => AuthNotifier(ref),
          ),
        ],
      );
    }

    test('初始状态：isAuthenticated = false, user = null', () async {
      container = createContainer();

      await Future.delayed(const Duration(milliseconds: 100));

      final state = container.read(authProvider);
      expect(state.isAuthenticated, false);
      expect(state.user, isNull);
      expect(state.isLoading, false);
      expect(state.error, isNull);
    });

    test('login() 成功：状态正确更新', () async {
      const testUser = User(
        id: 'user-123',
        name: 'testuser',
        accessToken: 'test-token',
      );

      // mock login 使用命名参数调用
      when(mockService.login(
        embyServerUrl: anyNamed('embyServerUrl'),
        username: anyNamed('username'),
        password: anyNamed('password'),
      )).thenAnswer((_) async => testUser);

      container = createContainer();

      await Future.delayed(const Duration(milliseconds: 50));

      final notifier = container.read(authProvider.notifier);
      // 当前 API 签名: login(embyServerUrl, username, password, {backendUrl})
      await notifier.login(
        'http://emby.example.com',
        'testuser',
        'password',
        backendUrl: 'http://backend.example.com',
      );

      final state = container.read(authProvider);

      expect(state.isAuthenticated, true);
      expect(state.user, isNotNull);
      expect(state.user!.id, 'user-123');
      expect(state.user!.name, 'testuser');
      expect(state.user!.accessToken, 'test-token');
      expect(state.backendUrl, 'http://backend.example.com');
      expect(state.embyServerUrl, 'http://emby.example.com');
      expect(state.token, 'test-token');
      expect(state.isLoading, false);
      expect(state.error, isNull);

      // 验证 service 被正确调用
      verify(mockService.login(
        embyServerUrl: 'http://emby.example.com',
        username: 'testuser',
        password: 'password',
      )).called(1);
    });

    test('移动端专项#2：已登录态触发 onUnauthorized 自动登出', () async {
      // 固定同一个 ApiClient 桩，AuthNotifier 构造时注入回调
      final apiClient = ApiClient();
      when(mockService.apiClient).thenReturn(apiClient);

      const testUser = User(
        id: 'user-123',
        name: 'testuser',
        accessToken: 'test-token',
      );
      when(mockService.login(
        embyServerUrl: anyNamed('embyServerUrl'),
        username: anyNamed('username'),
        password: anyNamed('password'),
      )).thenAnswer((_) async => testUser);

      container = createContainer();
      await Future.delayed(const Duration(milliseconds: 50));

      final notifier = container.read(authProvider.notifier);
      await notifier.login('http://emby.example.com', 'testuser', 'password',
          backendUrl: 'http://backend.example.com');
      expect(container.read(authProvider).isAuthenticated, true);

      // 模拟 Emby API 返回 401 → 自动登出
      apiClient.onUnauthorized?.call(null);
      await Future.delayed(const Duration(milliseconds: 50));

      expect(container.read(authProvider).isAuthenticated, false,
          reason: '401 应自动登出并回到未登录态');
      expect(container.read(authProvider).user, isNull);
    });

    test('移动端专项#2：未登录态 401 不触发登出（登录失败防护）', () async {
      final apiClient = ApiClient();
      when(mockService.apiClient).thenReturn(apiClient);

      container = createContainer();
      await Future.delayed(const Duration(milliseconds: 100));

      // 未登录（登录页密码错误等 401 场景）时回调不应清空状态
      apiClient.onUnauthorized?.call(null);
      await Future.delayed(const Duration(milliseconds: 50));

      expect(container.read(authProvider).isAuthenticated, false);
      expect(container.read(authProvider).error, isNull,
          reason: '未登录时 401 不应触发登出，保留登录错误提示');
    });

    test('login() 失败：error 包含错误信息', () async {
      when(mockService.login(
        embyServerUrl: anyNamed('embyServerUrl'),
        username: anyNamed('username'),
        password: anyNamed('password'),
      )).thenThrow(Exception('网络错误'));

      container = createContainer();

      await Future.delayed(const Duration(milliseconds: 50));

      final notifier = container.read(authProvider.notifier);

      expect(
        () => notifier.login(
          'http://emby.example.com',
          'testuser',
          'wrong-password',
          backendUrl: 'http://backend.example.com',
        ),
        throwsA(isA<Exception>()),
      );

      await Future.delayed(const Duration(milliseconds: 50));

      final state = container.read(authProvider);
      expect(state.isAuthenticated, false);
      expect(state.user, isNull);
      expect(state.isLoading, false);
      // AuthState.error 为 Object?，实现层将异常包装为 AppError
      // AppError.wrap(Exception) → AppError.unknown，message 为默认提示
      expect(state.error, isA<AppError>());
    });

    test('login() 失败：字符串错误信息', () async {
      when(mockService.login(
        embyServerUrl: anyNamed('embyServerUrl'),
        username: anyNamed('username'),
        password: anyNamed('password'),
      )).thenThrow('用户名或密码错误');

      container = createContainer();

      await Future.delayed(const Duration(milliseconds: 50));

      final notifier = container.read(authProvider.notifier);

      expect(
        () => notifier.login(
          'http://emby.example.com',
          'testuser',
          'wrong-password',
          backendUrl: 'http://backend.example.com',
        ),
        throwsA('用户名或密码错误'),
      );

      await Future.delayed(const Duration(milliseconds: 50));

      final state = container.read(authProvider);
      expect(state.isAuthenticated, false);
      // AppError.wrap('用户名或密码错误') → AppError.unknown(message: '用户名或密码错误')
      expect((state.error as AppError).message, '用户名或密码错误');
    });

    test('logout()：清除状态', () async {
      const testUser = User(
        id: 'user-123',
        name: 'testuser',
        accessToken: 'test-token',
      );

      when(mockService.login(
        embyServerUrl: anyNamed('embyServerUrl'),
        username: anyNamed('username'),
        password: anyNamed('password'),
      )).thenAnswer((_) async => testUser);

      container = createContainer();

      await Future.delayed(const Duration(milliseconds: 50));

      final notifier = container.read(authProvider.notifier);

      // 先登录
      await notifier.login(
        'http://emby.example.com',
        'testuser',
        'password',
        backendUrl: 'http://backend.example.com',
      );

      // 验证已登录
      expect(container.read(authProvider).isAuthenticated, true);

      // 执行登出
      await notifier.logout();

      final state = container.read(authProvider);
      expect(state.isAuthenticated, false);
      expect(state.user, isNull);
      expect(state.backendUrl, isNull);
      expect(state.embyServerUrl, isNull);
      expect(state.token, isNull);
    });
  });

  group('多会话槽隔离（阶段 1-B）', () {
    late MockEmbytokService mockService;
    late MockFlutterSecureStorage mockSecureStorage;
    late ProviderContainer container;

    setUp(() {
      SharedPreferences.setMockInitialValues({});
      mockService = MockEmbytokService();
      mockSecureStorage = MockFlutterSecureStorage();
    });

    tearDown(() => container.dispose());

    ProviderContainer createContainer() => ProviderContainer(
          overrides: [
            embytokServiceProvider.overrideWithValue(mockService),
            secureStorageProvider.overrideWithValue(mockSecureStorage),
            authProvider.overrideWith((ref) => AuthNotifier(ref)),
          ],
        );

    void stubLoginFor(String url, User user) {
      when(mockService.login(
        embyServerUrl: url,
        username: anyNamed('username'),
        password: anyNamed('password'),
      )).thenAnswer((_) async => user);
    }

    /// 依次登录 srv-a / srv-b 两台，返回 notifier。
    Future<AuthNotifier> loginTwoServers() async {
      const a = User(id: 'ua', name: 'user-a', accessToken: 'tok-a');
      const b = User(id: 'ub', name: 'user-b', accessToken: 'tok-b');
      stubLoginFor('http://a.example.com', a);
      stubLoginFor('http://b.example.com', b);

      container = createContainer();
      await Future.delayed(const Duration(milliseconds: 50));
      final notifier = container.read(authProvider.notifier);
      await notifier.login('http://a.example.com', 'user-a', 'pw',
          serverId: 'srv-a');
      await notifier.login('http://b.example.com', 'user-b', 'pw',
          serverId: 'srv-b');
      return notifier;
    }

    test('登录两台后两槽共存，当前指向第二台', () async {
      final notifier = await loginTwoServers();

      final state = container.read(authProvider);
      expect(
        notifier.onlineSessionIds(),
        containsAll(['srv-a', 'srv-b']),
      );
      expect(notifier.isSessionOnline('srv-a'), isTrue);
      expect(notifier.isSessionOnline('srv-b'), isTrue);
      expect(notifier.activeSessionId, 'srv-b');
      expect(state.embyServerUrl, 'http://b.example.com');
      expect(state.token, 'tok-b');
    });

    test('logoutSession 仅移除目标台，另一台仍在线', () async {
      final notifier = await loginTwoServers();

      await notifier.logoutSession('srv-a');

      expect(notifier.isSessionOnline('srv-a'), isFalse);
      expect(notifier.isSessionOnline('srv-b'), isTrue);
      final state = container.read(authProvider);
      expect(state.isAuthenticated, isTrue);
      expect(state.embyServerUrl, 'http://b.example.com');
    });

    test('logoutSession 移除当前台后自动提升剩余在线台', () async {
      final notifier = await loginTwoServers();

      await notifier.logoutSession('srv-b');

      // 剩余 srv-a 被提升为当前槽，不应落在未登录态。
      expect(notifier.isSessionOnline('srv-a'), isTrue);
      expect(container.read(authProvider).isAuthenticated, isTrue);
      expect(notifier.activeSessionId, 'srv-a');
      expect(container.read(authProvider).embyServerUrl, 'http://a.example.com');
    });

    test('switchTo 切回已在线台并恢复其凭据', () async {
      final notifier = await loginTwoServers();

      notifier.switchTo('srv-a');

      expect(notifier.activeSessionId, 'srv-a');
      final state = container.read(authProvider);
      expect(state.embyServerUrl, 'http://a.example.com');
      expect(state.token, 'tok-a');
      expect(state.user!.id, 'ua');
    });

    test('switchTo 不存在的槽保持现状', () async {
      final notifier = await loginTwoServers();

      notifier.switchTo('srv-none');

      expect(notifier.activeSessionId, 'srv-b');
    });

    test('401 仅失效当前台，另一台会话槽保留', () async {
      final sharedApiClient = ApiClient(baseUrl: 'http://server-a.example.com');
      when(mockService.apiClient).thenReturn(sharedApiClient);
      const a = User(id: 'ua', name: 'user-a', accessToken: 'tok-a');
      const b = User(id: 'ub', name: 'user-b', accessToken: 'tok-b');
      stubLoginFor('http://a.example.com', a);
      stubLoginFor('http://b.example.com', b);

      container = createContainer();
      await Future.delayed(const Duration(milliseconds: 50));
      final notifier = container.read(authProvider.notifier);
      await notifier.login('http://a.example.com', 'user-a', 'pw',
          serverId: 'srv-a');
      await notifier.login('http://b.example.com', 'user-b', 'pw',
          serverId: 'srv-b');
      expect(notifier.activeSessionId, 'srv-b');

      // 当前台 B 触发 401
      sharedApiClient.onUnauthorized?.call(null);
      await Future.delayed(const Duration(milliseconds: 50));

      // 失效台被移除，剩余 A 槽提升为当前，不落在未登录态。
      expect(notifier.isSessionOnline('srv-b'), isFalse);
      expect(container.read(authProvider).isAuthenticated, isTrue);
      expect(notifier.activeSessionId, 'srv-a');
      // 另一台 A 槽不受影响
      expect(notifier.isSessionOnline('srv-a'), isTrue);
    });

    test('旧台迟到 401 按端点只失效旧台，当前台保留', () async {
      final sharedApiClient = ApiClient(baseUrl: 'http://server-a.example.com');
      when(mockService.apiClient).thenReturn(sharedApiClient);
      const a = User(id: 'ua', name: 'user-a', accessToken: 'tok-a');
      const b = User(id: 'ub', name: 'user-b', accessToken: 'tok-b');
      stubLoginFor('http://a.example.com', a);
      stubLoginFor('http://b.example.com', b);

      container = createContainer();
      await Future.delayed(const Duration(milliseconds: 50));
      final notifier = container.read(authProvider.notifier);
      await notifier.login('http://a.example.com', 'user-a', 'pw',
          serverId: 'srv-a');
      await notifier.login('http://b.example.com', 'user-b', 'pw',
          serverId: 'srv-b');
      expect(notifier.activeSessionId, 'srv-b');

      // 旧台 A 的迟到 401，带上 A 端点；只应失效 A 槽，当前 B 槽保留。
      sharedApiClient.onUnauthorized?.call('http://a.example.com');
      await Future.delayed(const Duration(milliseconds: 50));

      expect(notifier.isSessionOnline('srv-a'), isFalse);
      expect(notifier.isSessionOnline('srv-b'), isTrue);
      expect(container.read(authProvider).isAuthenticated, isTrue);
      expect(notifier.activeSessionId, 'srv-b');
    });

    test('槽定位按登录名匹配：User.name 为显示名时仍能命中在线槽', () async {
      // 登录返回的 User.name 是 Emby 显示名，与登录名不一致；槽定位应优先
      // 用登录名（loginName），不能只比显示名导致按槽定位失败。
      const user = User(id: 'ua', name: '显示名A', accessToken: 'tok-a');
      stubLoginFor('http://a.example.com', user);

      container = createContainer();
      await Future.delayed(const Duration(milliseconds: 50));
      final notifier = container.read(authProvider.notifier);
      await notifier.login('http://a.example.com', 'login-a', 'pw',
          serverId: 'srv-a');

      expect(
        notifier.findOnlineSession(
            serverUrl: 'http://a.example.com', username: 'login-a'),
        'srv-a',
        reason: '登录名应能命中在线槽',
      );
      final prefs = await SharedPreferences.getInstance();
      final bucket = json.decode(prefs.getString(sessionPrefKey('srv-a'))!)
          as Map<String, dynamic>;
      expect(bucket['login_name'], 'login-a');
    });

    test('切槽/登出后激活指针 activeServerId 同步持久化', () async {
      final notifier = await loginTwoServers();

      // 登录第二台后指针指向当前台 srv-b
      expect(container.read(activeServerIdProvider), 'srv-b');

      notifier.switchTo('srv-a');
      expect(container.read(activeServerIdProvider), 'srv-a',
          reason: '切槽后指针应跟随到目标槽');

      await notifier.logoutSession('srv-b');
      expect(container.read(activeServerIdProvider), 'srv-a',
          reason: '登出当前台提升剩余槽后指针指向提升槽');

      await notifier.logout();
      expect(container.read(activeServerIdProvider), isNull,
          reason: '全退后指针应清空');
    });
  });

  group('分桶持久化（阶段 1 批次 2）', () {
    late MockEmbytokService mockService;
    late MockFlutterSecureStorage mockSecureStorage;
    late ProviderContainer container;

    setUp(() {
      SharedPreferences.setMockInitialValues({});
      mockService = MockEmbytokService();
      mockSecureStorage = MockFlutterSecureStorage();
    });

    tearDown(() => container.dispose());

    ProviderContainer createContainer() => ProviderContainer(
          overrides: [
            embytokServiceProvider.overrideWithValue(mockService),
            secureStorageProvider.overrideWithValue(mockSecureStorage),
            authProvider.overrideWith((ref) => AuthNotifier(ref)),
          ],
        );

    test('损坏的分桶 JSON 跳过且不崩溃', () async {
      SharedPreferences.setMockInitialValues({
        sessionPrefKey('srv-bad'): 'not json {{{',
      });

      container = createContainer();
      container.read(authProvider);
      await Future.delayed(const Duration(milliseconds: 100));

      expect(container.read(authProvider).isAuthenticated, false);
    });

    test('多桶恢复后按激活指针定位当前台', () async {
      mockSecureStorage.setValue(sessionTokenKey('srv-a'), 'tok-a');
      mockSecureStorage.setValue(sessionTokenKey('srv-b'), 'tok-b');
      SharedPreferences.setMockInitialValues({
        sessionPrefKey('srv-a'): json.encode({
          'server_url': 'http://a.example.com',
          'backend_url': null,
          'user_id': 'ua',
          'user_name': 'user-a',
        }),
        sessionPrefKey('srv-b'): json.encode({
          'server_url': 'http://b.example.com',
          'backend_url': null,
          'user_id': 'ub',
          'user_name': 'user-b',
        }),
        kStorageKeyActiveServerId: 'srv-b',
      });

      container = createContainer();
      container.read(authProvider);
      await Future.delayed(const Duration(milliseconds: 100));

      final notifier = container.read(authProvider.notifier);
      expect(notifier.onlineSessionIds(), containsAll(['srv-a', 'srv-b']));
      expect(notifier.activeSessionId, 'srv-b');
      expect(
          container.read(authProvider).embyServerUrl, 'http://b.example.com');
    });

    test('无激活指针时兜底按注册表最近使用时间选槽', () async {
      mockSecureStorage.setValue(sessionTokenKey('srv-a'), 'tok-a');
      mockSecureStorage.setValue(sessionTokenKey('srv-b'), 'tok-b');
      SharedPreferences.setMockInitialValues({
        sessionPrefKey('srv-a'): json.encode({
          'server_url': 'http://a.example.com',
          'backend_url': null,
          'user_id': 'ua',
          'user_name': 'user-a',
        }),
        sessionPrefKey('srv-b'): json.encode({
          'server_url': 'http://b.example.com',
          'backend_url': null,
          'user_id': 'ub',
          'user_name': 'user-b',
        }),
        kStorageKeyServerRegistry: json.encode([
          {
            'id': 'srv-a',
            'kind': 'emby',
            'url': 'http://a.example.com',
            'username': 'user-a',
            'lastUsed': '2026-01-01T00:00:00.000',
          },
          {
            'id': 'srv-b',
            'kind': 'emby',
            'url': 'http://b.example.com',
            'username': 'user-b',
            'lastUsed': '2026-03-01T00:00:00.000',
          },
        ]),
      });

      container = createContainer();
      container.read(authProvider);
      await Future.delayed(const Duration(milliseconds: 100));

      final notifier = container.read(authProvider.notifier);
      expect(notifier.onlineSessionIds(), containsAll(['srv-a', 'srv-b']));
      expect(notifier.activeSessionId, 'srv-b', reason: '无激活指针时应选注册表最近使用的槽');
      expect(
          container.read(authProvider).embyServerUrl, 'http://b.example.com');
    });

    test('注册表无有效时间戳时兜底回退首槽且不崩溃', () async {
      mockSecureStorage.setValue(sessionTokenKey('srv-a'), 'tok-a');
      mockSecureStorage.setValue(sessionTokenKey('srv-b'), 'tok-b');
      SharedPreferences.setMockInitialValues({
        sessionPrefKey('srv-a'): json.encode({
          'server_url': 'http://a.example.com',
          'backend_url': null,
          'user_id': 'ua',
          'user_name': 'user-a',
        }),
        sessionPrefKey('srv-b'): json.encode({
          'server_url': 'http://b.example.com',
          'backend_url': null,
          'user_id': 'ub',
          'user_name': 'user-b',
        }),
        kStorageKeyServerRegistry: json.encode([
          {
            'id': 'srv-a',
            'url': 'http://a.example.com',
            'username': 'user-a',
            'lastUsed': '',
          },
          {
            'id': 'srv-b',
            'url': 'http://b.example.com',
            'username': 'user-b',
            'lastUsed': '',
          },
        ]),
      });

      container = createContainer();
      container.read(authProvider);
      await Future.delayed(const Duration(milliseconds: 100));

      final notifier = container.read(authProvider.notifier);
      expect(notifier.onlineSessionIds(), containsAll(['srv-a', 'srv-b']));
      expect(container.read(authProvider).isAuthenticated, isTrue,
          reason: '时间戳缺失应回退首槽，不应落在未认证态');
    });

    test('logoutSession 仅删目标桶，另一台桶保留', () async {
      const a = User(id: 'ua', name: 'user-a', accessToken: 'tok-a');
      const b = User(id: 'ub', name: 'user-b', accessToken: 'tok-b');
      when(mockService.login(
        embyServerUrl: 'http://a.example.com',
        username: anyNamed('username'),
        password: anyNamed('password'),
      )).thenAnswer((_) async => a);
      when(mockService.login(
        embyServerUrl: 'http://b.example.com',
        username: anyNamed('username'),
        password: anyNamed('password'),
      )).thenAnswer((_) async => b);

      container = createContainer();
      await Future.delayed(const Duration(milliseconds: 50));
      final notifier = container.read(authProvider.notifier);
      await notifier.login('http://a.example.com', 'user-a', 'pw',
          serverId: 'srv-a');
      await notifier.login('http://b.example.com', 'user-b', 'pw',
          serverId: 'srv-b');

      await notifier.logoutSession('srv-a');

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.containsKey(sessionPrefKey('srv-a')), false);
      expect(mockSecureStorage.getValue(sessionTokenKey('srv-a')), isNull);
      expect(prefs.containsKey(sessionPrefKey('srv-b')), true);
      expect(mockSecureStorage.getValue(sessionTokenKey('srv-b')), 'tok-b');
    });

    test('rekeySession 把 url 临时槽重挂到 id 槽', () async {
      const u = User(id: 'uid', name: 'user-a', accessToken: 'tok-1');
      when(mockService.login(
        embyServerUrl: 'http://emby.example.com',
        username: anyNamed('username'),
        password: anyNamed('password'),
      )).thenAnswer((_) async => u);

      container = createContainer();
      await Future.delayed(const Duration(milliseconds: 50));
      final notifier = container.read(authProvider.notifier);
      // 未传 serverId → 先用 url 临时槽
      await notifier.login('http://emby.example.com', 'user-a', 'pw');

      await notifier.rekeySession(notifier.activeSessionId!, 'srv-abc');

      expect(notifier.activeSessionId, 'srv-abc');
      // 激活指针同步重挂到条目 id，避免重启后指针仍指向已删除的 url 临时槽
      expect(container.read(activeServerIdProvider), 'srv-abc');
      final prefs = await SharedPreferences.getInstance();
      expect(
          prefs.containsKey(sessionPrefKey('http://emby.example.com')), false);
      expect(prefs.containsKey(sessionPrefKey('srv-abc')), true);
      expect(mockSecureStorage.getValue(sessionTokenKey('srv-abc')), 'tok-1');
    });
  });
}
