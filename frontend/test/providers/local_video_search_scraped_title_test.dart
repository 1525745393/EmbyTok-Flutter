// 本地媒体库搜索口径回归测试（P3-6）
//
// 背景：filtered 的关键词原先只匹配 LocalVideoItem.name，刮削后改名或存
// 外文/单集标题的条目用新标题搜不到，召回偏低。
// 修复：匹配时并入 scrapedMap[pathHash] 的 title 与 episodeTitle。
//
// 本测试断言：
// 1. 按刮削标题可命中（文件名不含该词）；
// 2. 按单集标题可命中；
// 3. 未刮削条目仍可按文件名命中（回归不破坏）。

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:embytok_flutter/models/local_video_item.dart';
import 'package:embytok_flutter/providers/local_video_provider.dart';
import 'package:embytok_flutter/services/scrape_service.dart';

class _FakeLocalVideoNotifier extends LocalVideoNotifier {
  _FakeLocalVideoNotifier(super.ref, List<LocalVideoItem> items,
      Map<String, ScrapedMedia> scraped) {
    state = LocalVideoState(items: items, scrapedMap: scraped);
  }
}

LocalVideoItem _item(String id, String name) => LocalVideoItem(
      id: id,
      name: name,
      path: '/sdcard/Movies/$name.mp4',
      sizeBytes: 1024,
      duration: const Duration(minutes: 1),
      width: 1920,
      height: 1080,
      mimeType: 'video/mp4',
      modifiedAt: DateTime(2026),
      isAppDirFile: false,
    );

ScrapedMedia _scraped(String title, {String? episodeTitle}) => ScrapedMedia(
      tmdbId: 1,
      type: 'movie',
      title: title,
      episodeTitle: episodeTitle,
      scrapedAt: 1,
    );

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('搜索并入刮削标题/单集标题，文件名条目仍可命中', () async {
    SharedPreferences.setMockInitialValues({});

    final items = [
      _item('a', 'video_a'),
      _item('b', '纪录片X'),
      _item('c', 'ep01'),
    ];
    final scraped = {
      'a': _scraped('黑客帝国'),
      'c': _scraped('某剧', episodeTitle: '试飞'),
    };

    final container = ProviderContainer(overrides: [
      localVideoProvider
          .overrideWith((ref) => _FakeLocalVideoNotifier(ref, items, scraped)),
    ]);
    addTearDown(container.dispose);
    final notifier = container.read(localVideoProvider.notifier);

    // 1. 按刮削标题命中：文件名 video_a 不含“黑客帝国”
    notifier.setKeyword('黑客帝国');
    expect(notifier.state.filtered.map((e) => e.id).toSet(), {'a'});

    // 2. 按单集标题命中：文件名 ep01 不含“试飞”
    notifier.setKeyword('试飞');
    expect(notifier.state.filtered.map((e) => e.id).toSet(), {'c'});

    // 3. 未刮削条目按文件名命中（回归）
    notifier.setKeyword('纪录片');
    expect(notifier.state.filtered.map((e) => e.id).toSet(), {'b'});

    // 空关键词不收敛任何条目
    notifier.setKeyword('');
    expect(notifier.state.filtered, hasLength(3));
  });
}
