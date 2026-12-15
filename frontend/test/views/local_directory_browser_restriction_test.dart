/// 本地目录浏览器受限路径回归测试
///
/// Android 11+ 禁止直读、也禁止通过 SAF 访问 `Android/data`、`Android/obb`
/// 子树：命中受限路径时必须给友好中文提示，且选择目录模式下禁用
/// 「选择此文件夹」，避免选一个扫描器同样读不到的目录。
library;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:embytok_flutter/views/local/local_directory_browser_view.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<void> pumpBrowser(WidgetTester tester, {String? initialPath}) async {
    await tester.pumpWidget(MaterialApp(
      home: LocalDirectoryBrowserView(
        pickMode: true,
        initialPath: initialPath,
      ),
    ));
    await tester.pump();
  }

  testWidgets('Android/data 命中受限提示，且 FAB 禁用', (tester) async {
    await pumpBrowser(tester, initialPath: '/storage/emulated/0/Android/data');

    expect(find.textContaining('系统限制'), findsOneWidget);
    final fab =
        tester.widget<FloatingActionButton>(find.byType(FloatingActionButton));
    expect(fab.onPressed, isNull);
  });

  testWidgets('Android/obb 子路径同样命中受限提示', (tester) async {
    await pumpBrowser(
      tester,
      initialPath: '/storage/emulated/0/Android/obb/com.example.app',
    );

    expect(find.textContaining('系统限制'), findsOneWidget);
    final fab =
        tester.widget<FloatingActionButton>(find.byType(FloatingActionButton));
    expect(fab.onPressed, isNull);
  });

  testWidgets('根目录不展示受限提示（IO 失败走通用文案）', (tester) async {
    await pumpBrowser(tester, initialPath: '/storage/emulated/0');

    expect(find.textContaining('系统限制'), findsNothing);
  });
}
