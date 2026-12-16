// 播放停止清理回归测试
//
// 覆盖：stop() 应彻底复位跨播放会话的内部状态——
// - 移除 SharedPreferences 中持久化的睡眠定时器键，避免冷启动恢复一个
//   本应已随停止而取消的定时器；
// - 清空内存态定时器标记；restore 不再复活。

import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:embytok_flutter/models/audio_models.dart';
import 'package:embytok_flutter/providers/synology_playback_provider.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('stop() 清除持久化睡眠定时器，冷启动恢复不复活', () async {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final notifier = container.read(synologyPlaybackProvider.notifier);

    // 开启「当前歌曲结束后停止」定时器（未来 10 分钟，未过期）
    await notifier.startSleepTimer(
      duration: const Duration(minutes: 10),
      behavior: SleepTimerBehavior.currentSongEnd,
    );

    var prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('sleep_timer_v1'), isNotNull,
        reason: '定时器开启后应已持久化');
    expect(container.read(synologyPlaybackProvider).sleepTimerActive, isTrue);

    // 停止播放（登出 / 手动停止）
    await notifier.stop();

    prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('sleep_timer_v1'), isNull,
        reason: 'stop() 应移除持久化的睡眠定时器键');
    expect(container.read(synologyPlaybackProvider).sleepTimerEndsAtMs, isNull);

    // 模拟冷启动恢复：键已清，不应复活定时器
    await notifier.restoreSleepTimerIfNeeded();
    expect(container.read(synologyPlaybackProvider).sleepTimerActive, isFalse);
  });

  test('cycleMode() 切换后立即落盘新模式，冷启动不回退旧模式', () async {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final notifier = container.read(synologyPlaybackProvider.notifier);

    expect(container.read(synologyPlaybackProvider).mode.name, 'listLoop');

    notifier.cycleMode();
    await Future.delayed(const Duration(milliseconds: 20));
    expect(container.read(synologyPlaybackProvider).mode.name, 'singleLoop');

    var prefs = await SharedPreferences.getInstance();
    var raw = prefs.getString('playback_state_v1');
    expect(raw, isNotNull);
    expect(jsonDecode(raw!)['mode'], 'singleLoop');

    notifier.cycleMode();
    await Future.delayed(const Duration(milliseconds: 20));
    expect(container.read(synologyPlaybackProvider).mode.name, 'shuffle');

    prefs = await SharedPreferences.getInstance();
    raw = prefs.getString('playback_state_v1');
    expect(jsonDecode(raw!)['mode'], 'shuffle');
  });

  AudioSong _song(String id, String title) => AudioSong(
        id: id,
        title: title,
        tag: const AudioSongTag(artist: 'tester', album: '专辑'),
      );

  test('stop() 清除持久化播放队列，冷启动 restore 不复活上一账号曲目',
      () async {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final notifier = container.read(synologyPlaybackProvider.notifier);

    // 模拟上一次退出时已落盘的播放队列 / 进度
    final prefs0 = await SharedPreferences.getInstance();
    await prefs0.setString(
      'playback_state_v1',
      jsonEncode({
        'queue': [_song('music_1', '旧歌').toJson()],
        'currentIndex': 0,
        'position': 42,
        'mode': 'listLoop',
      }),
    );

    // 停止播放（登出 / 切账号 / 手动停止共用）
    await notifier.stop();

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('playback_state_v1'), isNull,
        reason: 'stop() 应一并移除持久化队列键，避免换账号后恢复旧曲目');
    expect(container.read(synologyPlaybackProvider).currentSong, isNull);

    // 模拟冷启动恢复：键已清，不应复活队列
    await notifier.restorePlayback();
    expect(container.read(synologyPlaybackProvider).queue, isEmpty);
  });

  test('restorePlayback() 从持久化队列恢复曲目、索引与待 seek 进度',
      () async {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final notifier = container.read(synologyPlaybackProvider.notifier);

    final prefs0 = await SharedPreferences.getInstance();
    await prefs0.setString(
      'playback_state_v1',
      jsonEncode({
        'queue': [_song('music_1', 'A'), _song('music_2', 'B')],
        'currentIndex': 1,
        'position': 30,
        'mode': 'singleLoop',
      }),
    );

    await notifier.restorePlayback();

    final state = container.read(synologyPlaybackProvider);
    expect(state.queue.length, 2);
    expect(state.currentIndex, 1);
    expect(state.currentSong?.id, 'music_2');
    expect(state.position, const Duration(seconds: 30));
    expect(state.mode, SynologyPlaybackMode.singleLoop);
    // 恢复后不自动播放，待用户点播放续播
    expect(state.isPlaying, isFalse);
  });
}
