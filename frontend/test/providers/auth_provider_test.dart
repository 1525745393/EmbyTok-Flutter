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
      apiClient.onUnauthorized?.call();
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
      apiClient.onUnauthorized?.call();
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

    test('从 SharedPreferences 恢复登录状态', () async {
      final config = {
        'backend_url': 'http://backend.example.com',
        'emby_server_url': 'http://emby.example.com',
        'user_id': 'user-456',
        'user_name': 'restored_user',
        'access_token': 'restored-token',
      };

      // 实现层从独立键 kStorageKeyEmbyServerUrl / kStorageKeyUser 读取，
      // kStorageKeyConfig 仅用于旧 token 迁移，故需同时设置这三个键
      SharedPreferences.setMockInitialValues({
        kStorageKeyConfig: json.encode(config),
        kStorageKeyEmbyServerUrl: 'http://emby.example.com',
        kStorageKeyUser: json.encode({
          'backend_url': 'http://backend.example.com',
          'user_id': 'user-456',
          'user_name': 'restored_user',
        }),
      });

      container = createContainer();

      // 先触发 AuthNotifier 创建，启动 _loadFromStorage() 异步恢复流程；
      // Riverpod provider 懒加载，不在此时读取则延迟期间 Notifier 尚未创建
      container.read(authProvider);

      await Future.delayed(const Duration(milliseconds: 100));

      final state = container.read(authProvider);
      expect(state.isAuthenticated, true);
      expect(state.user, isNotNull);
      expect(state.user!.id, 'user-456');
      expect(state.user!.name, 'restored_user');
      expect(state.user!.accessToken, 'restored-token');
      expect(state.backendUrl, 'http://backend.example.com');
      expect(state.embyServerUrl, 'http://emby.example.com');
    });

    test('SharedPreferences 配置损坏时忽略错误', () async {
      // 设置无效的 JSON
      SharedPreferences.setMockInitialValues({
        kStorageKeyConfig: 'invalid json {{{',
      });

      container = createContainer();

      await Future.delayed(const Duration(milliseconds: 100));

      final state = container.read(authProvider);
      expect(state.isAuthenticated, false);
      expect(state.user, isNull);
    });
  });

  group('AuthProvider 持久化测试', () {
    late MockEmbytokService mockService;
    late MockFlutterSecureStorage mockSecureStorage;
    late ProviderContainer container;

    setUp(() {
      SharedPreferences.setMockInitialValues({});
      mockService = MockEmbytokService();
      mockSecureStorage = MockFlutterSecureStorage();
    });

    tearDown(() {
      container.dispose();
    });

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

    test('5.1 损坏 JSON 数据恢复：格式错误的 JSON 不崩溃', () async {
      SharedPreferences.setMockInitialValues({
        kStorageKeyConfig: 'invalid json {{{',
        kStorageKeyEmbyServerUrl: 'http://emby.example.com',
        kStorageKeyUser: 'not valid json {{{',
      });

      container = createContainer();

      await Future.delayed(const Duration(milliseconds: 100));

      final state = container.read(authProvider);
      expect(state.isAuthenticated, false);
      expect(state.user, isNull);
      expect(state.error, isNull);
    });

    test('5.2 缺少 token 字段时降级：进入未登录状态', () async {
      mockSecureStorage.setValue(kStorageKeyAccessToken, '');

      SharedPreferences.setMockInitialValues({
        kStorageKeyEmbyServerUrl: 'http://emby.example.com',
        kStorageKeyUser: json.encode({
          'backend_url': 'http://backend.example.com',
          'user_id': 'user-123',
          'user_name': 'testuser',
        }),
      });

      container = createContainer();

      await Future.delayed(const Duration(milliseconds: 100));

      final state = container.read(authProvider);
      expect(state.isAuthenticated, false);
      expect(state.user, isNull);
    });

    test('5.3 旧数据迁移：从 SharedPreferences 迁移到 flutter_secure_storage', () async {
      final oldConfig = {
        'backend_url': 'http://backend.example.com',
        'emby_server_url': 'http://emby.example.com',
        'user_id': 'user-migrate',
        'user_name': 'migrated_user',
        'access_token': 'migrated-token-123',
      };

      SharedPreferences.setMockInitialValues({
        kStorageKeyConfig: json.encode(oldConfig),
        kStorageKeyEmbyServerUrl: 'http://emby.example.com',
        kStorageKeyUser: json.encode({
          'backend_url': 'http://backend.example.com',
          'user_id': 'user-migrate',
          'user_name': 'migrated_user',
        }),
      });

      container = createContainer();

      // 触发 AuthNotifier 创建，启动异步 _loadFromStorage() 恢复流程
      container.read(authProvider);

      await Future.delayed(const Duration(milliseconds: 100));

      final state = container.read(authProvider);
      expect(state.isAuthenticated, true);
      expect(state.user, isNotNull);
      expect(state.user!.id, 'user-migrate');
      expect(state.user!.name, 'migrated_user');
      expect(state.user!.accessToken, 'migrated-token-123');
      expect(state.backendUrl, 'http://backend.example.com');
      expect(state.embyServerUrl, 'http://emby.example.com');
      expect(state.token, 'migrated-token-123');

      expect(
        mockSecureStorage.getValue(kStorageKeyAccessToken),
        'migrated-token-123',
      );

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.containsKey(kStorageKeyConfig), false);
      expect(prefs.containsKey(kStorageKeyEmbyServerUrl), true);
      expect(
          prefs.getString(kStorageKeyEmbyServerUrl), 'http://emby.example.com');
      expect(prefs.containsKey(kStorageKeyUser), true);
    });

    test('5.3.2 旧数据迁移：只执行一次', () async {
      final oldConfig = {
        'backend_url': 'http://backend.example.com',
        'emby_server_url': 'http://emby.example.com',
        'user_id': 'user-migrate',
        'user_name': 'migrated_user',
        'access_token': 'migrated-token-123',
      };

      SharedPreferences.setMockInitialValues({
        kStorageKeyConfig: json.encode(oldConfig),
        kStorageKeyEmbyServerUrl: 'http://emby.example.com',
        kStorageKeyUser: json.encode({
          'backend_url': 'http://backend.example.com',
          'user_id': 'user-migrate',
          'user_name': 'migrated_user',
        }),
      });

      container = createContainer();

      // 触发 AuthNotifier 创建，启动异步 _loadFromStorage() 恢复流程
      container.read(authProvider);

      await Future.delayed(const Duration(milliseconds: 100));

      final firstState = container.read(authProvider);
      expect(firstState.isAuthenticated, true);

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.containsKey(kStorageKeyConfig), false);
      expect(
        mockSecureStorage.getValue(kStorageKeyAccessToken),
        'migrated-token-123',
      );

      container.dispose();

      final newMockStorage = MockFlutterSecureStorage();
      newMockStorage.setValue(kStorageKeyAccessToken, 'migrated-token-123');

      SharedPreferences.setMockInitialValues({
        kStorageKeyEmbyServerUrl: 'http://emby.example.com',
        kStorageKeyUser: json.encode({
          'backend_url': 'http://backend.example.com',
          'user_id': 'user-migrate',
          'user_name': 'migrated_user',
        }),
      });

      container = ProviderContainer(
        overrides: [
          embytokServiceProvider.overrideWithValue(mockService),
          secureStorageProvider.overrideWithValue(newMockStorage),
          authProvider.overrideWith(
            (ref) => AuthNotifier(ref),
          ),
        ],
      );

      // 触发第二个 AuthNotifier 创建
      container.read(authProvider);

      await Future.delayed(const Duration(milliseconds: 100));

      final secondState = container.read(authProvider);
      expect(secondState.isAuthenticated, true);
      expect(secondState.token, 'migrated-token-123');
      expect(secondState.user!.id, 'user-migrate');
    });

    test('5.4 secure_storage 读取失败降级：不崩溃', () async {
      mockSecureStorage.setShouldThrowOnRead(true);

      SharedPreferences.setMockInitialValues({
        kStorageKeyEmbyServerUrl: 'http://emby.example.com',
        kStorageKeyUser: json.encode({
          'backend_url': 'http://backend.example.com',
          'user_id': 'user-123',
          'user_name': 'testuser',
        }),
      });

      container = createContainer();

      await Future.delayed(const Duration(milliseconds: 100));

      final state = container.read(authProvider);
      expect(state.error, isNull);
      expect(state.isLoading, false);
      expect(state.isAuthenticated, false);
    });

    test('5.4.2 secure_storage 读取失败：旧数据仍可迁移', () async {
      mockSecureStorage.setShouldThrowOnRead(true);
      mockSecureStorage.setShouldThrowOnWrite(false);

      final oldConfig = {
        'backend_url': 'http://backend.example.com',
        'emby_server_url': 'http://emby.example.com',
        'user_id': 'user-fallback',
        'user_name': 'fallback_user',
        'access_token': 'fallback-token',
      };

      SharedPreferences.setMockInitialValues({
        kStorageKeyConfig: json.encode(oldConfig),
        kStorageKeyEmbyServerUrl: 'http://emby.example.com',
        kStorageKeyUser: json.encode({
          'backend_url': 'http://backend.example.com',
          'user_id': 'user-fallback',
          'user_name': 'fallback_user',
        }),
      });

      container = createContainer();

      // 触发 AuthNotifier 创建，启动异步 _loadFromStorage() 恢复流程
      container.read(authProvider);

      await Future.delayed(const Duration(milliseconds: 100));

      final state = container.read(authProvider);
      expect(state.isAuthenticated, true);
      expect(state.user!.id, 'user-fallback');
      expect(state.token, 'fallback-token');
      expect(
        mockSecureStorage.getValue(kStorageKeyAccessToken),
        'fallback-token',
      );
    });

    test('5.4.3 secure_storage 写入失败：登录失败并抛出异常', () async {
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

      mockSecureStorage.setShouldThrowOnWrite(true);

      container = createContainer();

      await Future.delayed(const Duration(milliseconds: 50));

      final notifier = container.read(authProvider.notifier);

      expect(
        () => notifier.login(
          'http://emby.example.com',
          'testuser',
          'password',
          backendUrl: 'http://backend.example.com',
        ),
        throwsA(isA<Exception>()),
      );
    });

    test('5.5 登出清除数据完整性：所有存储都被清除', () async {
      mockSecureStorage.setValue(kStorageKeyAccessToken, 'logout-token');

      SharedPreferences.setMockInitialValues({
        kStorageKeyEmbyServerUrl: 'http://emby.example.com',
        kStorageKeyUser: json.encode({
          'backend_url': 'http://backend.example.com',
          'user_id': 'user-logout',
          'user_name': 'logout_user',
        }),
      });

      container = createContainer();

      // 触发 AuthNotifier 创建，启动异步 _loadFromStorage() 恢复流程
      container.read(authProvider);

      await Future.delayed(const Duration(milliseconds: 100));

      expect(container.read(authProvider).isAuthenticated, true);
      expect(
          mockSecureStorage.getValue(kStorageKeyAccessToken), 'logout-token');

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.containsKey(kStorageKeyEmbyServerUrl), true);
      expect(prefs.containsKey(kStorageKeyUser), true);

      final notifier = container.read(authProvider.notifier);
      await notifier.logout();

      final state = container.read(authProvider);
      expect(state.isAuthenticated, false);
      expect(state.user, isNull);
      expect(state.backendUrl, isNull);
      expect(state.embyServerUrl, isNull);
      expect(state.token, isNull);

      expect(mockSecureStorage.getValue(kStorageKeyAccessToken), isNull);
      expect(prefs.containsKey(kStorageKeyEmbyServerUrl), false);
      expect(prefs.containsKey(kStorageKeyUser), false);
      expect(prefs.containsKey(kStorageKeyConfig), false);
    });

    test('5.5.2 登出时 secure_storage 删除失败：仍能正常登出', () async {
      mockSecureStorage.setValue(kStorageKeyAccessToken, 'test-token');
      mockSecureStorage.setShouldThrowOnDelete(true);

      SharedPreferences.setMockInitialValues({
        kStorageKeyEmbyServerUrl: 'http://emby.example.com',
        kStorageKeyUser: json.encode({
          'backend_url': 'http://backend.example.com',
          'user_id': 'user-123',
          'user_name': 'testuser',
        }),
      });

      container = createContainer();

      // 触发 AuthNotifier 创建，启动异步 _loadFromStorage() 恢复流程
      container.read(authProvider);

      await Future.delayed(const Duration(milliseconds: 100));

      expect(container.read(authProvider).isAuthenticated, true);

      final notifier = container.read(authProvider.notifier);
      await notifier.logout();

      final state = container.read(authProvider);
      expect(state.isAuthenticated, false);
      expect(state.user, isNull);
    });

    test('5.6 部分数据损坏：user JSON 损坏但 token 和 url 正常时已登录', () async {
      mockSecureStorage.setValue(kStorageKeyAccessToken, 'partial-token');

      SharedPreferences.setMockInitialValues({
        kStorageKeyEmbyServerUrl: 'http://emby.example.com',
        kStorageKeyUser: 'corrupted user json {{{',
      });

      container = createContainer();

      // 触发 AuthNotifier 创建，启动异步 _loadFromStorage() 恢复流程
      container.read(authProvider);

      await Future.delayed(const Duration(milliseconds: 100));

      final state = container.read(authProvider);
      expect(state.isAuthenticated, true);
      expect(state.user, isNull);
      expect(state.embyServerUrl, 'http://emby.example.com');
      expect(state.token, 'partial-token');
      expect(state.error, isNull);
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

    test('logoutSession 移除当前台后回到未登录，其余槽保留', () async {
      final notifier = await loginTwoServers();

      await notifier.logoutSession('srv-b');

      expect(container.read(authProvider).isAuthenticated, isFalse);
      expect(notifier.activeSessionId, isNull);
      expect(notifier.isSessionOnline('srv-a'), isTrue);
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
      sharedApiClient.onUnauthorized?.call();
      await Future.delayed(const Duration(milliseconds: 50));

      // 失效台被移除，当前回到未登录
      expect(notifier.isSessionOnline('srv-b'), isFalse);
      expect(container.read(authProvider).isAuthenticated, isFalse);
      // 另一台 A 槽不受影响
      expect(notifier.isSessionOnline('srv-a'), isTrue);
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

    /// 预置旧单槽（secure token + prefs url/user），可选注册表条目。
    void primeLegacySlot({
      required String url,
      required String username,
      required String userId,
      required String token,
      String? backendUrl,
      List<Map<String, dynamic>>? registry,
    }) {
      mockSecureStorage.setValue(kStorageKeyAccessToken, token);
      final values = <String, Object>{
        kStorageKeyEmbyServerUrl: url,
        kStorageKeyUser: json.encode({
          'backend_url': backendUrl,
          'user_id': userId,
          'user_name': username,
        }),
      };
      if (registry != null) {
        values[kStorageKeyServerRegistry] = json.encode(registry);
      }
      SharedPreferences.setMockInitialValues(values);
    }

    test('旧单槽恢复后迁移落桶：无匹配条目用归一化 url 键', () async {
      primeLegacySlot(
        url: 'http://emby.example.com',
        username: 'u1',
        userId: 'uid-1',
        token: 'tok-1',
        backendUrl: 'http://backend.example.com',
      );

      container = createContainer();
      container.read(authProvider);
      await Future.delayed(const Duration(milliseconds: 100));

      final state = container.read(authProvider);
      expect(state.isAuthenticated, true);
      expect(state.token, 'tok-1');

      final prefs = await SharedPreferences.getInstance();
      expect(
          prefs.containsKey(sessionPrefKey('http://emby.example.com')), true);
      expect(
        mockSecureStorage.getValue(sessionTokenKey('http://emby.example.com')),
        'tok-1',
      );
    });

    test('旧单槽迁移按注册表端点+用户名匹配到条目 id 键', () async {
      primeLegacySlot(
        url: 'http://emby.example.com:8096',
        username: 'u1',
        userId: 'uid-1',
        token: 'tok-1',
        registry: [
          {
            'id': 'srv-abc',
            'kind': 'emby',
            'url': 'http://emby.example.com:8096',
            'username': 'u1',
            'name': 'nas',
            'lastUsed': '2026-01-01T00:00:00.000',
          },
        ],
      );

      container = createContainer();
      container.read(authProvider);
      await Future.delayed(const Duration(milliseconds: 100));

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.containsKey(sessionPrefKey('srv-abc')), true);
      expect(mockSecureStorage.getValue(sessionTokenKey('srv-abc')), 'tok-1');
      expect(container.read(authProvider).embyServerUrl,
          'http://emby.example.com:8096');
    });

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
      final prefs = await SharedPreferences.getInstance();
      expect(
          prefs.containsKey(sessionPrefKey('http://emby.example.com')), false);
      expect(prefs.containsKey(sessionPrefKey('srv-abc')), true);
      expect(mockSecureStorage.getValue(sessionTokenKey('srv-abc')), 'tok-1');
    });
  });
}
