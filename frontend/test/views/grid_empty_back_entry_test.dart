// 网格空态「返回视频流」入口回归测试
//
// 背景：未选择媒体库 / 无视频时，网格（PosterGridView）进入空态 early-return，
// 顶部工具栏与网格 Header（含「视频流」切换按钮）都不渲染，用户被困在网格形态、
// 回不到视频流首页。修复：空态 EmptyStateCard 补「返回视频流」按钮，点击切回 feed。
//
// 本测试断言：
// 1. 网格空态渲染「返回视频流」操作按钮；
// 2. 点击后 viewMode 从 grid 切回 feed。

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:embytok_flutter/models/models.dart';
import 'package:embytok_flutter/providers/providers.dart';
import 'package:embytok_flutter/utils/app_preferences.dart';
import 'package:embytok_flutter/widgets/poster_grid_view.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('网格空态显示「返回视频流」按钮，点击切回 feed', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          // 库列表为空，避免 FutureProvider 走真实 service 拉取
          libraryListProvider.overrideWith((ref) async => <Library>[]),
        ],
        child: const MaterialApp(home: PosterGridView()),
      ),
    );
    await tester.pump();

    // 空态应提供返回视频流的入口
    expect(find.text('返回视频流'), findsOneWidget);

    // 前置：切到 grid；点击按钮后应回到 feed
    final container = ProviderScope.containerOf(
      tester.element(find.byType(PosterGridView)),
    );
    container.read(viewModeProvider.notifier).setMode(ViewMode.grid);
    await tester.pump();

    await tester.tap(find.text('返回视频流'));
    await tester.pump();

    expect(container.read(viewModeProvider), ViewMode.feed);
  });
}
