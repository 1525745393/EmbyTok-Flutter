// 播放事件回归测试
//
// 覆盖：空 songId 的事件不入列表，避免无标识记录污染播放统计聚合，
// 与最近播放（recent_playbacks）空标识过滤口径一致。

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:embytok_flutter/providers/play_events_provider.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('空 songId 不入事件，正常标识可入列', () async {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final notifier = container.read(playEventsProvider.notifier);

    await notifier.add(const PlayEvent(
      songId: '',
      title: '无标识曲目',
      playedAtMs: 1,
    ));
    expect(container.read(playEventsProvider), isEmpty,
        reason: '空 songId 不应写入播放事件');

    await notifier.add(const PlayEvent(
      songId: 's1',
      title: '七里香',
      playedAtMs: 2,
    ));
    final list = container.read(playEventsProvider);
    expect(list.single.songId, 's1');
    expect(list.single.title, '七里香');
  });
}
