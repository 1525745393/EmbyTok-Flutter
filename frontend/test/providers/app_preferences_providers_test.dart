/// AppPreferencesProviders 测试
///
/// 重点验证：
/// - DeviceModeNotifier: 设备模式切换（standard / tv）
/// - FeedTypeNotifier: 浏览模式切换
/// - ViewModeNotifier: 视图模式切换（feed / grid）
/// - OrientationModeNotifier: 方向过滤模式切换
/// - HiddenLibraryIdsNotifier: 隐藏媒体库集合管理
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:embytok_flutter/providers/app_preferences_providers.dart';
import 'package:embytok_flutter/utils/app_preferences.dart';
import 'package:embytok_flutter/utils/constants.dart';

void main() {
  // 初始化 Flutter binding 和 SharedPreferences mock，
  // 避免 SharedPreferences.getInstance 抛出 Binding has not yet been initialized
  setUpAll(() {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues({});
  });

  group('DeviceModeNotifier', () {
    late ProviderContainer container;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      container = ProviderContainer();
      // 触发 _load() 并等待完成，避免 setMode 后被 _load 覆盖
      container.read(deviceModeProvider.notifier);
      await Future.delayed(const Duration(milliseconds: 10));
    });

    tearDown(() {
      container.dispose();
    });

    test('初始状态为 standard', () {
      final state = container.read(deviceModeProvider);
      expect(state, DeviceMode.standard);
    });

    test('setMode 切换到 tv', () async {
      final notifier = container.read(deviceModeProvider.notifier);
      await notifier.setMode(DeviceMode.tv);
      final state = container.read(deviceModeProvider);
      expect(state, DeviceMode.tv);
    });
  });

  group('FeedTypeNotifier', () {
    late ProviderContainer container;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      container = ProviderContainer();
      // 触发 _load() 并等待完成，避免 setType 后被 _load 覆盖
      container.read(feedTypeProvider.notifier);
      await Future.delayed(const Duration(milliseconds: 10));
    });

    tearDown(() {
      container.dispose();
    });

    test('初始状态为 latest', () {
      final state = container.read(feedTypeProvider);
      expect(state, FeedType.latest);
    });

    test('setType 切换到 favorites', () async {
      final notifier = container.read(feedTypeProvider.notifier);
      await notifier.setType(FeedType.favorites);
      final state = container.read(feedTypeProvider);
      expect(state, FeedType.favorites);
    });

    test('setType 切换到 random', () async {
      final notifier = container.read(feedTypeProvider.notifier);
      await notifier.setType(FeedType.random);
      final state = container.read(feedTypeProvider);
      expect(state, FeedType.random);
    });

    test('setType 切换到 resume', () async {
      final notifier = container.read(feedTypeProvider.notifier);
      await notifier.setType(FeedType.resume);
      final state = container.read(feedTypeProvider);
      expect(state, FeedType.resume);
    });
  });

  group('ViewModeNotifier', () {
    late ProviderContainer container;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      container = ProviderContainer();
      // 触发 _load() 并等待完成，避免 setMode 后被 _load 覆盖
      container.read(viewModeProvider.notifier);
      await Future.delayed(const Duration(milliseconds: 10));
    });

    tearDown(() {
      container.dispose();
    });

    test('初始状态为 feed', () {
      final state = container.read(viewModeProvider);
      expect(state, ViewMode.feed);
    });

    test('setMode 切换到 grid', () async {
      final notifier = container.read(viewModeProvider.notifier);
      await notifier.setMode(ViewMode.grid);
      final state = container.read(viewModeProvider);
      expect(state, ViewMode.grid);
    });
  });

  group('OrientationModeNotifier', () {
    late ProviderContainer container;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      container = ProviderContainer();
      // 触发 _load() 并等待完成，避免 setMode 后被 _load 覆盖
      container.read(orientationModeProvider.notifier);
      await Future.delayed(const Duration(milliseconds: 10));
    });

    tearDown(() {
      container.dispose();
    });

    test('初始状态为 both', () {
      final state = container.read(orientationModeProvider);
      expect(state, OrientationMode.both);
    });

    test('setMode 切换到 vertical', () async {
      final notifier = container.read(orientationModeProvider.notifier);
      await notifier.setMode(OrientationMode.vertical);
      final state = container.read(orientationModeProvider);
      expect(state, OrientationMode.vertical);
    });

    test('setMode 切换到 horizontal', () async {
      final notifier = container.read(orientationModeProvider.notifier);
      await notifier.setMode(OrientationMode.horizontal);
      final state = container.read(orientationModeProvider);
      expect(state, OrientationMode.horizontal);
    });
  });

  group('HiddenLibraryIdsNotifier', () {
    late ProviderContainer container;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      container = ProviderContainer();
      // 触发 _load() 并等待完成，避免 toggle 后被 _load 覆盖
      container.read(hiddenLibraryIdsProvider.notifier);
      await Future.delayed(const Duration(milliseconds: 10));
    });

    tearDown(() {
      container.dispose();
    });

    test('初始状态为空集合', () {
      final state = container.read(hiddenLibraryIdsProvider);
      expect(state, isEmpty);
    });

    test('toggle 添加一个库 ID', () async {
      final notifier = container.read(hiddenLibraryIdsProvider.notifier);
      await notifier.toggle('lib-123');
      final state = container.read(hiddenLibraryIdsProvider);
      expect(state, contains('lib-123'));
    });

    test('toggle 再次调用移除库 ID', () async {
      final notifier = container.read(hiddenLibraryIdsProvider.notifier);
      await notifier.toggle('lib-123');
      await notifier.toggle('lib-456');
      await notifier.toggle('lib-123'); // 再次调用，应移除
      final state = container.read(hiddenLibraryIdsProvider);
      expect(state, isNot(contains('lib-123')));
      expect(state, contains('lib-456'));
    });

    test('clear 清空所有库 ID', () async {
      final notifier = container.read(hiddenLibraryIdsProvider.notifier);
      await notifier.toggle('lib-1');
      await notifier.toggle('lib-2');
      await notifier.clear();
      final state = container.read(hiddenLibraryIdsProvider);
      expect(state, isEmpty);
    });
  });

  // ============== PR #85：用户控制（完播率门控 + 时间衰减） ==============
  group('RecommendUseWatchHistoryNotifier (PR #85)', () {
    late ProviderContainer container;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      container = ProviderContainer();
      // 触发 _load() 并等待完成，避免 setUse 后被 _load 覆盖
      container.read(recommendUseWatchHistoryProvider.notifier);
      await Future.delayed(const Duration(milliseconds: 10));
    });

    tearDown(() {
      container.dispose();
    });

    test('初始状态为 true', () {
      final state = container.read(recommendUseWatchHistoryProvider);
      expect(state, true);
    });

    test('setUse 切换到 false', () async {
      final notifier = container.read(recommendUseWatchHistoryProvider.notifier);
      await notifier.setUse(false);
      final state = container.read(recommendUseWatchHistoryProvider);
      expect(state, false);
    });
  });

  group('RecommendHalfLifeDaysNotifier (PR #85)', () {
    late ProviderContainer container;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      container = ProviderContainer();
      // 触发 _load() 并等待完成，避免 setDays 后被 _load 覆盖
      container.read(recommendHalfLifeDaysProvider.notifier);
      await Future.delayed(const Duration(milliseconds: 10));
    });

    tearDown(() {
      container.dispose();
    });

    test('初始状态为 14.0', () {
      final state = container.read(recommendHalfLifeDaysProvider);
      expect(state, 14.0);
    });

    test('setDays 接受合法值', () async {
      final notifier = container.read(recommendHalfLifeDaysProvider.notifier);
      await notifier.setDays(7.0);
      final state = container.read(recommendHalfLifeDaysProvider);
      expect(state, 7.0);
    });

    test('setDays 限制在 [0, 90]', () async {
      final notifier = container.read(recommendHalfLifeDaysProvider.notifier);
      await notifier.setDays(200.0);
      expect(container.read(recommendHalfLifeDaysProvider), 90.0);
      await notifier.setDays(-5.0);
      expect(container.read(recommendHalfLifeDaysProvider), 0.0);
    });
  });

  // ============== PR #88：用户控制（反推荐疲劳） ==============
  group('RecommendAntiFatigueEnabledNotifier (PR #88)', () {
    late ProviderContainer container;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      container = ProviderContainer();
      // 触发 _load() 并等待完成，避免 setEnabled 后被 _load 覆盖
      container.read(recommendAntiFatigueEnabledProvider.notifier);
      await Future.delayed(const Duration(milliseconds: 10));
    });

    tearDown(() {
      container.dispose();
    });

    test('初始状态为 true', () {
      final state = container.read(recommendAntiFatigueEnabledProvider);
      expect(state, true);
    });

    test('setEnabled 切换到 false', () async {
      final notifier = container.read(recommendAntiFatigueEnabledProvider.notifier);
      await notifier.setEnabled(false);
      final state = container.read(recommendAntiFatigueEnabledProvider);
      expect(state, false);
    });
  });

  group('RecommendAntiFatigueDaysNotifier (PR #88)', () {
    late ProviderContainer container;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      container = ProviderContainer();
      // 触发 _load() 并等待完成，避免 setDays 后被 _load 覆盖
      container.read(recommendAntiFatigueDaysProvider.notifier);
      await Future.delayed(const Duration(milliseconds: 10));
    });

    tearDown(() {
      container.dispose();
    });

    test('初始状态为 30', () {
      final state = container.read(recommendAntiFatigueDaysProvider);
      expect(state, 30);
    });

    test('setDays 接受合法值', () async {
      final notifier = container.read(recommendAntiFatigueDaysProvider.notifier);
      await notifier.setDays(7);
      final state = container.read(recommendAntiFatigueDaysProvider);
      expect(state, 7);
    });

    test('setDays 限制在 [1, 90]', () async {
      final notifier = container.read(recommendAntiFatigueDaysProvider.notifier);
      await notifier.setDays(200);
      expect(container.read(recommendAntiFatigueDaysProvider), 90);
      await notifier.setDays(0);
      expect(container.read(recommendAntiFatigueDaysProvider), 1);
    });
  });

  group('RecentlyShownItemIdsNotifier (PR #88)', () {
    late ProviderContainer container;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      container = ProviderContainer();
      // 触发 _load() 并等待完成，避免 addAll 后被 _load 覆盖
      container.read(recentlyShownItemIdsProvider.notifier);
      await Future.delayed(const Duration(milliseconds: 10));
    });

    tearDown(() {
      container.dispose();
    });

    test('初始状态为空集合', () {
      final state = container.read(recentlyShownItemIdsProvider);
      expect(state, isEmpty);
    });

    test('addAll 添加 itemIds', () async {
      final notifier = container.read(recentlyShownItemIdsProvider.notifier);
      await notifier.addAll(['a', 'b', 'c']);
      final state = container.read(recentlyShownItemIdsProvider);
      expect(state, containsAll(['a', 'b', 'c']));
    });

    test('addAll 空集合无变化', () async {
      final notifier = container.read(recentlyShownItemIdsProvider.notifier);
      await notifier.addAll(<String>[]);
      final state = container.read(recentlyShownItemIdsProvider);
      expect(state, isEmpty);
    });

    test('addAll 去重', () async {
      final notifier = container.read(recentlyShownItemIdsProvider.notifier);
      await notifier.addAll(['a', 'b']);
      await notifier.addAll(['b', 'c', 'a']);
      final state = container.read(recentlyShownItemIdsProvider);
      expect(state.length, 3);
    });

    test('clear 清空所有 itemId', () async {
      final notifier = container.read(recentlyShownItemIdsProvider.notifier);
      await notifier.addAll(['a', 'b']);
      await notifier.clear();
      final state = container.read(recentlyShownItemIdsProvider);
      expect(state, isEmpty);
    });

    test('addAll 容量限制 500（FIFO 清理）', () async {
      final notifier = container.read(recentlyShownItemIdsProvider.notifier);
      // 一次添加 600 个（501..1100）
      final ids = List<String>.generate(600, (i) => 'item-$i');
      await notifier.addAll(ids);
      final state = container.read(recentlyShownItemIdsProvider);
      // 应该裁剪到 500 个最新的（即 item-100..item-599）
      expect(state.length, 500);
      // 最早的 item-0 已被淘汰
      expect(state.contains('item-0'), false);
      // 最新的 item-599 保留
      expect(state.contains('item-599'), true);
    });
  });

  // ============== PR #89：用户控制（用户评分加权） ==============
  group('RecommendUserRatingEnabledNotifier (PR #89)', () {
    late ProviderContainer container;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      container = ProviderContainer();
      // 触发 _load() 并等待完成，避免 setEnabled 后被 _load 覆盖
      container.read(recommendUserRatingEnabledProvider.notifier);
      await Future.delayed(const Duration(milliseconds: 10));
    });

    tearDown(() {
      container.dispose();
    });

    test('初始状态为 true', () {
      final state = container.read(recommendUserRatingEnabledProvider);
      expect(state, true);
    });

    test('setEnabled 切换到 false', () async {
      final notifier = container.read(recommendUserRatingEnabledProvider.notifier);
      await notifier.setEnabled(false);
      final state = container.read(recommendUserRatingEnabledProvider);
      expect(state, false);
    });
  });

  group('RecommendUserRatingMinNotifier (PR #89)', () {
    late ProviderContainer container;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      container = ProviderContainer();
      // 触发 _load() 并等待完成，避免 setMin 后被 _load 覆盖
      container.read(recommendUserRatingMinProvider.notifier);
      await Future.delayed(const Duration(milliseconds: 10));
    });

    tearDown(() {
      container.dispose();
    });

    test('初始状态为 4.0', () {
      final state = container.read(recommendUserRatingMinProvider);
      expect(state, 4.0);
    });

    test('setMin 接受合法值', () async {
      final notifier = container.read(recommendUserRatingMinProvider.notifier);
      await notifier.setMin(6.5);
      final state = container.read(recommendUserRatingMinProvider);
      expect(state, 6.5);
    });

    test('setMin 限制在 [0, 10]', () async {
      final notifier = container.read(recommendUserRatingMinProvider.notifier);
      await notifier.setMin(20.0);
      expect(container.read(recommendUserRatingMinProvider), 10.0);
      await notifier.setMin(-5.0);
      expect(container.read(recommendUserRatingMinProvider), 0.0);
    });
  });

  group('FullscreenGestureBackExcludedNotifier', () {
    late ProviderContainer container;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      container = ProviderContainer();
      // 触发 _load() 并等待完成，避免 set 后被 _load 覆盖
      container.read(fullscreenGestureBackExcludedProvider.notifier);
      await Future.delayed(const Duration(milliseconds: 10));
    });

    tearDown(() {
      container.dispose();
    });

    test('初始状态为 true（默认排除边缘返回手势）', () {
      final state = container.read(fullscreenGestureBackExcludedProvider);
      expect(state, isTrue);
    });

    test('set(false) 关闭后状态更新并持久化', () async {
      final notifier =
          container.read(fullscreenGestureBackExcludedProvider.notifier);
      await notifier.set(false);
      expect(container.read(fullscreenGestureBackExcludedProvider), isFalse);

      // 新容器重读：验证持久化（下次启动沿用）
      final reloaded = ProviderContainer();
      reloaded.read(fullscreenGestureBackExcludedProvider.notifier);
      await Future.delayed(const Duration(milliseconds: 10));
      expect(reloaded.read(fullscreenGestureBackExcludedProvider), isFalse);
      reloaded.dispose();
    });

    test('set(true) 重新开启', () async {
      final notifier =
          container.read(fullscreenGestureBackExcludedProvider.notifier);
      await notifier.set(false);
      await notifier.set(true);
      expect(container.read(fullscreenGestureBackExcludedProvider), isTrue);
    });
  });

  group('AudioOffsetNotifier', () {
    late ProviderContainer container;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      container = ProviderContainer();
      // 触发 _load() 并等待完成，避免 set 后被迟到读回覆盖
      container.read(audioOffsetProvider.notifier);
      await Future.delayed(const Duration(milliseconds: 10));
    });

    tearDown(() {
      container.dispose();
    });

    test('初始状态为 0', () {
      expect(container.read(audioOffsetProvider), 0);
    });

    test('setOffset 接受合法值', () async {
      await container.read(audioOffsetProvider.notifier).setOffset(120);
      expect(container.read(audioOffsetProvider), 120);
    });

    test('setOffset 钳制在 [kAudioOffsetMin, kAudioOffsetMax]', () async {
      final notifier = container.read(audioOffsetProvider.notifier);
      await notifier.setOffset(3000);
      expect(container.read(audioOffsetProvider), kAudioOffsetMax);
      await notifier.setOffset(-3000);
      expect(container.read(audioOffsetProvider), kAudioOffsetMin);
    });
  });
}
