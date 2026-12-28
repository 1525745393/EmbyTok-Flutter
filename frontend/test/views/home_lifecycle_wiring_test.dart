/// 首页骨架「生命周期接线层」回归测试
///
/// 背景：
/// - 纯函数决策（离开前台 pause / 回前台条件 play / 过渡态 / 三引擎句柄 /
///   controller=null 等）已由 lifecycle_autopause_test.dart 全覆盖。
/// - 本文件补接线层缺口：HomeScaffold 混入 WidgetsBindingObserver 后，
///   didChangeAppLifecycleState 回调在真实 widget 树中被触发时，
///   ① 不抛异常、页面存活；② 切后台（resumed → paused）调用视频池
///   disposeAll 释放预加载资源；③ 回前台（paused → resumed）不崩溃。
///
/// 不重复纯函数决策断言，只校验 observer 注册与接线分支。
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:embytok_flutter/app.dart';
import 'package:embytok_flutter/models/models.dart';
import 'package:embytok_flutter/providers/providers.dart';
import 'package:embytok_flutter/views/home_scaffold.dart';

/// 测试用视频池：继承真实 VideoPoolService，覆盖 disposeAll 仅计数，
/// 避免在测试环境触发真实控制器释放批次。
class _FakeVideoPool extends VideoPoolService {
  _FakeVideoPool() : super();

  int disposeAllCalls = 0;

  @override
  Future<void> disposeAll() async {
    disposeAllCalls++;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('切后台 → 释放视频池；回前台 → 不崩溃且页面存活', (tester) async {
    final pool = _FakeVideoPool();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authProvider.overrideWith(
            (ref) => _FakeAuthNotifier(
              ref,
              const AuthState(
                isAuthenticated: true,
                user: User(
                  id: 'test-user',
                  name: 'test',
                  accessToken: 'test-token',
                ),
                embyServerUrl: 'http://emby.example.com',
                token: 'test-token',
              ),
            ),
          ),
          videoPoolProvider.overrideWithValue(pool),
        ],
        child: const EmbyTokApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(HomeScaffold), findsOneWidget);

    // 先注入 resumed，确保 _lastLifecycleState 落到 resumed（首帧若为 null
    // 会在 prev==null 分支直接返回，不影响后续断言）。
    tester.binding
        .handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();

    // 切后台：resumed → inactive。框架生命周期状态机不允许 resumed 直跳
    // paused，合法后台首跳为 inactive；HomeScaffold 以「非 resumed」判定后台，
    // 走 wasForeground && !isForeground 分支，调用 disposeAll 释放预加载池。
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull,
        reason: '切后台回调不得抛异常');
    expect(pool.disposeAllCalls, greaterThanOrEqualTo(1),
        reason: '切后台应释放视频预加载池');

    // 回前台：inactive → resumed（框架合法过渡）。纯函数决策由既有测试覆盖，
    // 这里只校验接线不崩。
    tester.binding
        .handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull,
        reason: '回前台回调不得抛异常');
    expect(find.byType(HomeScaffold), findsOneWidget,
        reason: '回前台后首页骨架仍存活');

    // 清理后台 Timer：卸载 App + 推进虚拟时间，避免 !timersPending。
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 2));
  });
}

/// 测试用 AuthNotifier：跳过 _loadFromStorage 异步加载，直接注入已登录态。
class _FakeAuthNotifier extends AuthNotifier {
  _FakeAuthNotifier(super.ref, AuthState initialState) {
    state = initialState;
  }
}
