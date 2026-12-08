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
}
