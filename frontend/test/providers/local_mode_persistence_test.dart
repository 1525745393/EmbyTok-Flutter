// 回归测试：重启后本地媒体库模式不丢失
//
// 缺陷：localModeProvider 原为内存 StateProvider，enterLocalMode 注入的 mock
// 会话也不落盘；App 重启后开关回到 false、无任何会话，路由守卫把用户弹回登录页，
// 每次重开都要重新进入本地模式。
//
// 修复：开关持久化到 SP（kStorageKeyLocalMode）；AuthNotifier 启动恢复时读到
// 该标记则注入本地 mock 会话；服务器登录成功 / 全局登出时清除标记。

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:embytok_flutter/providers/auth_provider.dart';
import 'package:embytok_flutter/providers/embytok_service_provider.dart';
import 'package:embytok_flutter/providers/local_mode_provider.dart';
import 'package:embytok_flutter/utils/constants.dart';

import '../mocks/mock_services.dart';
import '../mocks/mock_secure_storage.dart';

/// 轮询等待条件成立（最多约 1s），避免固定定时在不同机器上抖动。
Future<void> waitFor(bool Function() condition) async {
  for (var i = 0; i < 20; i++) {
    if (condition()) return;
    await Future.delayed(const Duration(milliseconds: 50));
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('本地模式开关持久化', () {
    setUp(() => SharedPreferences.setMockInitialValues({}));

    test('set(true) 落盘后，新实例重启恢复为 true', () async {
      final c1 = ProviderContainer();
      final n1 = c1.read(localModeProvider.notifier);
      await n1.set(true);

      final sp = await SharedPreferences.getInstance();
      expect(sp.getBool(kStorageKeyLocalMode), isTrue);
      c1.dispose();

      // 模拟重启：全新容器重新读盘（先 read 触发 notifier 构造再等待加载）
      final c2 = ProviderContainer();
      c2.read(localModeProvider.notifier);
      await waitFor(() => c2.read(localModeProvider) == true);
      expect(c2.read(localModeProvider), isTrue);
      c2.dispose();
    });

    test('set(false) 移除标记，新实例恢复为 false', () async {
      final c1 = ProviderContainer();
      final n1 = c1.read(localModeProvider.notifier);
      await n1.set(true);
      await n1.set(false);

      final sp = await SharedPreferences.getInstance();
      expect(sp.containsKey(kStorageKeyLocalMode), isFalse);
      c1.dispose();

      final c2 = ProviderContainer();
      c2.read(localModeProvider.notifier);
      await waitFor(() => c2.read(localModeProvider) == false);
      expect(c2.read(localModeProvider), isFalse);
      c2.dispose();
    });
  });

  group('AuthNotifier 启动恢复本地 mock 会话', () {
    late MockEmbytokService mockService;
    late MockFlutterSecureStorage mockSecureStorage;

    ProviderContainer createContainer() {
      return ProviderContainer(
        overrides: [
          embytokServiceProvider.overrideWithValue(mockService),
          secureStorageProvider.overrideWithValue(mockSecureStorage),
          authProvider.overrideWith((ref) => AuthNotifier(ref)),
        ],
      );
    }

    test('标记为 true 时，启动即视为已登录（本地用户）', () async {
      SharedPreferences.setMockInitialValues({kStorageKeyLocalMode: true});
      mockService = MockEmbytokService();
      mockSecureStorage = MockFlutterSecureStorage();

      final container = createContainer();
      await waitFor(() => container.read(authProvider).isAuthenticated);

      final state = container.read(authProvider);
      expect(state.isAuthenticated, isTrue);
      expect(state.user?.name, '本地用户');
      expect(state.embyServerUrl, 'local://');
      container.dispose();
    });

    test('无标记时，启动保持未登录', () async {
      SharedPreferences.setMockInitialValues({});
      mockService = MockEmbytokService();
      mockSecureStorage = MockFlutterSecureStorage();

      final container = createContainer();
      // 给异步恢复留出时间，随后仍应为未登录
      await Future.delayed(const Duration(milliseconds: 100));
      expect(container.read(authProvider).isAuthenticated, isFalse);
      container.dispose();
    });
  });
}
