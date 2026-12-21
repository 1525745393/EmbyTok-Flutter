// 本地视频流（/local-feed）缩表后当前索引钳制回归测试（P3-2）
//
// 背景：列表删除视频 / 切换文件源导致 items 缩表后，_currentIndex 未钳制
// 到合法范围，PageController 也未校正；缩表后当前页 isCurrentPage 可能无
// 匹配，播放焦点与高亮错位。
// 修复：build 帧回调里 _clampIndex 把越界索引钳到末页并 jumpToPage 校正。
//
// 本测试断言：两页滑到第二页后缩表为一项，当前页被钳回唯一项且其
// isCurrentPage=true，不存在越界索引。

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:embytok_flutter/models/local_video_item.dart';
import 'package:embytok_flutter/providers/local_video_provider.dart';
import 'package:embytok_flutter/views/local/local_feed_page.dart';
import 'package:embytok_flutter/widgets/video/video_page_item.dart';

class _FakeLocalVideoNotifier extends LocalVideoNotifier {
  _FakeLocalVideoNotifier(super.ref, List<LocalVideoItem> items) {
    state = LocalVideoState(items: items);
  }
}

LocalVideoItem _item(String id, String name) => LocalVideoItem(
      id: id,
      name: name,
      path: '/sdcard/Movies/$name.mp4',
      sizeBytes: 1024 * 1024,
      duration: const Duration(minutes: 1),
      width: 1920,
      height: 1080,
      mimeType: 'video/mp4',
      modifiedAt: DateTime(2026),
      isAppDirFile: false,
    );

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('缩表后当前索引钳回唯一项并自动播放', (tester) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(1080, 1920);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final a = _item('a', '电影A');
    final b = _item('b', '电影B');

    await tester.pumpWidget(ProviderScope(
      overrides: [
        localVideoProvider.overrideWith((ref) => _FakeLocalVideoNotifier(ref, [a, b])),
      ],
      child: const MaterialApp(home: LocalFeedPage()),
    ));
    await tester.pump();

    // 上滑切到第二页（电影B）
    await tester.fling(find.byType(PageView), const Offset(0, -600), 1200);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 400));

    var items = tester
        .widgetList<VideoPageItem>(find.byType(VideoPageItem))
        .toList();
    expect(items, hasLength(2));
    final byId = {for (final w in items) w.item.id: w};
    expect(byId['local_b']?.isCurrentPage, isTrue);

    // 缩表：删除电影B，只剩电影A
    final container =
        ProviderScope.containerOf(tester.element(find.byType(LocalFeedPage)));
    final notifier = container.read(localVideoProvider.notifier);
    notifier.state = notifier.state.copyWith(items: [a]);
    await tester.pump(); // 帧回调执行 _clampIndex
    await tester.pump(const Duration(milliseconds: 400));

    items = tester
        .widgetList<VideoPageItem>(find.byType(VideoPageItem))
        .toList();
    expect(items, hasLength(1), reason: '缩表后应只剩唯一一项');
    expect(items.first.item.id, 'local_a');
    expect(items.first.isCurrentPage, isTrue,
        reason: '钳制后唯一项应为当前页并自动播放');
  });
}
