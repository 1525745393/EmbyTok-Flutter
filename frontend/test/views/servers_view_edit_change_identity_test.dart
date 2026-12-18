// 第六轮 P3-4：注册表编辑改用户名/端点且留空密码时，旧身份残留密码应清除
//
// 旧实现：metaChanged 只清旧 sid，旧密码键按 id 复用保留；新账号下次快速切换
// 会用旧密码登录失败。修复：身份变更且未填新密码时 clearPassword，填新密码则覆盖。

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:embytok_flutter/providers/auth_provider.dart'
    show secureStorageProvider;
import 'package:embytok_flutter/providers/server_registry_provider.dart'
    show ServerKind, ServerProfile, serverPasswordKey, serverRegistryProvider;
import 'package:embytok_flutter/views/servers_view.dart';

import '../mocks/mock_secure_storage.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('编辑改用户名且留空密码：旧密码被清除，不复用', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final storage = MockFlutterSecureStorage();
    late WidgetRef capturedRef;

    await tester.pumpWidget(ProviderScope(
      overrides: [secureStorageProvider.overrideWithValue(storage)],
      child: MaterialApp(
        theme: ThemeData(splashFactory: InkRipple.splashFactory),
        home: Consumer(
          builder: (context, ref, _) {
            capturedRef = ref;
            return const ServersView();
          },
        ),
      ),
    ));
    await tester.pumpAndSettle();

    final registry = capturedRef.read(serverRegistryProvider.notifier);
    await registry.add(
      ServerProfile(
        id: 'srv-1',
        kind: ServerKind.emby,
        name: 'Emby',
        url: 'http://nas.test:8096',
        username: 'old',
        lastUsed: DateTime(2026, 1, 1),
      ),
      password: 'old-pw',
    );
    await tester.pumpAndSettle();
    expect(await storage.read(key: serverPasswordKey('srv-1')), 'old-pw');
    expect(capturedRef.read(serverRegistryProvider), hasLength(1),
        reason: 'add 后注册表 state 应包含一条');

    // 打开编辑弹窗（卡片编辑按钮，按 tooltip 定位避开图标匹配）
    await tester.tap(find.byTooltip('编辑'));
    await tester.pumpAndSettle();

    final fields = find.byType(TextField);
    // 字段顺序：名称(0)、地址(1)、用户名(2)、密码(3)、内网(4)、外网(5)
    // 改用户名 old -> new；密码框保持留空（编辑不回显旧密码）
    await tester.enterText(fields.at(2), 'new');
    await tester.ensureVisible(find.text('保存'));
    await tester.tap(find.text('保存'));
    await tester.pumpAndSettle();

    expect(
      await storage.read(key: serverPasswordKey('srv-1')),
      isNull,
      reason: '身份变更且未填新密码时，旧密码应清除，避免下次用旧密码登新账号',
    );
    final entry = capturedRef.read(serverRegistryProvider).first;
    expect(entry.username, 'new');
  });
}
