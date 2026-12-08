// 最近播放记录回归测试
//
// 覆盖：空标识（mediaId 为空）的记录不入列表，避免无标识记录互相合并、
// 污染最近播放。

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:embytok_flutter/providers/recent_playbacks_provider.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('空 mediaId 不入记录，正常标识可入列', () async {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final notifier = container.read(recentPlaybacksProvider.notifier);

    await notifier.add(const RecentPlayback(
      mediaId: '',
      mediaType: RecentPlaybackType.song,
      title: '无标识曲目',
      lastPlayTime: 1,
    ));
    expect(container.read(recentPlaybacksProvider), isEmpty,
        reason: '空 mediaId 不应写入最近播放');

    await notifier.add(const RecentPlayback(
      mediaId: 's1',
      mediaType: RecentPlaybackType.song,
      title: '七里香',
      lastPlayTime: 2,
    ));
    final list = container.read(recentPlaybacksProvider);
    expect(list.single.mediaId, 's1');
    expect(list.single.title, '七里香');
  });
}
