// 回归：添加/编辑服务器弹窗内的服务归属段控（视频服务 / 音乐服务）必须可见。
//
// 归属与协议类型正交：类型决定登录协议，归属决定进入哪个首页模式。
// 段控若被误删或条件隐藏，本用例失败。

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:embytok_flutter/providers/providers.dart';
import 'package:embytok_flutter/views/servers_view.dart';

import '../mocks/mock_secure_storage.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('添加服务器弹窗展示视频服务 / 音乐服务归属段控', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(ProviderScope(
      overrides: [
        secureStorageProvider.overrideWithValue(MockFlutterSecureStorage()),
      ],
      child: MaterialApp(
        theme: ThemeData(splashFactory: InkRipple.splashFactory),
        home: const ServersView(),
      ),
    ));
    await tester.pumpAndSettle();

    // 打开添加服务器弹窗（FAB 入口）
    await tester.tap(find.text('添加服务器'));
    await tester.pumpAndSettle();

    expect(find.text('服务归属'), findsOneWidget);
    expect(find.text('视频服务'), findsOneWidget);
    expect(find.text('音乐服务'), findsOneWidget);
  });
}
