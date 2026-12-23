/// LocalModeNotifier 启动加载竞态回归测试
///
/// 背景：Notifier 构造器异步 _load() 读持久化值。若启动窗口内用户已主动 set，
/// 迟到的读回不得再用旧值覆盖当前选择（与 localFeedSourceIdNotifier 同口径）。
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:embytok_flutter/providers/local_mode_provider.dart';
import 'package:embytok_flutter/utils/constants.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('主动 set 后迟到的启动读回不覆盖当前选择', () async {
    SharedPreferences.setMockInitialValues({kStorageKeyLocalMode: true});
    final notifier = LocalModeNotifier();
    // 启动 _load 尚未完成，用户已主动关闭本地模式
    await notifier.set(false);
    await Future.delayed(const Duration(milliseconds: 20));

    expect(notifier.state, isFalse,
        reason: '已主动切换后，迟到读回不得把 state 覆盖为持久化旧值');
    notifier.dispose();
  });

  test('未主动切换时从持久化恢复', () async {
    SharedPreferences.setMockInitialValues({kStorageKeyLocalMode: true});
    final notifier = LocalModeNotifier();
    await Future.delayed(const Duration(milliseconds: 20));

    expect(notifier.state, isTrue);
    notifier.dispose();
  });
}
