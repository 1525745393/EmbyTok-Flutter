/// 推荐页「滚动触底 → loadMore」链路回归测试
///
/// 背景：
/// - Provider 层分页与竞态已由 recommend provider 测试覆盖。
/// - 本文件补视图层缺口：GridView 滚动到距底 <200px 时，
///   _onScroll 回调在 hasMore && !isLoadingMore && !isLoading 条件下
///   调用 notifier.loadMore()。
///
/// 策略：FakeNotifier 计数 loadMore，注入足量条目撑出可滚动网格，
/// 拖拽到底后断言 loadMore 被触发；不发真实 HTTP 请求。
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:embytok_flutter/models/models.dart';
import 'package:embytok_flutter/providers/providers.dart';
import 'package:embytok_flutter/views/recommend_view.dart';

/// 测试用 RecommendNotifier：绕过真实加载，loadMore 仅计数。
class _FakeRecommendNotifier extends RecommendNotifier {
  _FakeRecommendNotifier(super.ref, RecommendState initial) {
    state = initial;
  }

  int loadMoreCount = 0;

  @override
  Future<void> load() async {}

  @override
  Future<void> refresh() async {}

  @override
  Future<void> loadMore() async {
    loadMoreCount++;
  }
}

void main() {
  testWidgets('滚动到底部应触发 loadMore 分页', (tester) async {
    final items = List.generate(
      30,
      (i) => RecommendItem(
        item: MediaItem(id: '$i', title: '影片 $i', type: 'Movie'),
        source: RecommendSource.suggestions,
      ),
    );
    final initial = RecommendState(
      taggedItems: items,
      displayItems: items,
      hasMore: true,
      isLoading: false,
      isLoadingMore: false,
      error: null,
    );

    late _FakeRecommendNotifier notifier;

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          recommendProvider.overrideWith((ref) {
            notifier = _FakeRecommendNotifier(ref, initial);
            return notifier;
          }),
          libraryListProvider.overrideWith((ref) async {
            // 永不返回，保持 loading，避免触发 LibrarySelector 弹窗
            await Completer<void>().future;
            return const <Library>[];
          }),
        ],
        child: const MaterialApp(home: RecommendView()),
      ),
    );
    await tester.pumpAndSettle();

    final grid = find.byType(GridView);
    final gridScrollable = find.descendant(
      of: grid,
      matching: find.byType(Scrollable),
    );
    expect(grid, findsOneWidget, reason: '推荐页应渲染可滚动网格');
    expect(gridScrollable, findsOneWidget);
    expect(notifier.loadMoreCount, 0);

    // 连续向下拖拽直到网格触底，触发 _onScroll 距底 <200px 分支。
    for (var i = 0; i < 12; i++) {
      await tester.drag(gridScrollable, const Offset(0, -600));
      await tester.pumpAndSettle();
    }

    expect(notifier.loadMoreCount, greaterThanOrEqualTo(1),
        reason: '滚动到底部应调用 loadMore 加载下一页');
    expect(tester.takeException(), isNull);
  });
}
