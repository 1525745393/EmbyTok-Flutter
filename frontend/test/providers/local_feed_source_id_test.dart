/// localFeedSourceIdProvider 启动加载竞态回归测试
///
/// 背景：Notifier 构造器异步 _load() 读持久化值。若启动窗口内用户已主动 set 选择，
/// 迟到的读回不得再用旧值覆盖当前选择。
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:embytok_flutter/providers/local_video_provider.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('主动 set 后迟到的启动读回不覆盖当前选择', () async {
    SharedPreferences.setMockInitialValues({'local_feed_source_id': 'old'});
    final notifier = LocalFeedSourceIdNotifier();
    // 启动 _load 尚未完成，用户已主动选择新源
    await notifier.set('new');
    await Future.delayed(const Duration(milliseconds: 20));

    expect(notifier.state, 'new',
        reason: '已主动选择后，迟到读回不得把 state 覆盖为持久化旧值');
    notifier.dispose();
  });

  test('未主动选择时从持久化恢复', () async {
    SharedPreferences.setMockInitialValues({'local_feed_source_id': 'restored'});
    final notifier = LocalFeedSourceIdNotifier();
    await Future.delayed(const Duration(milliseconds: 20));

    expect(notifier.state, 'restored');
    notifier.dispose();
  });
}
