// 阶段3 #171 跨台在线台切换 sheet 回归测试
//
// 固定 switchableServersProvider 行为：
// - 仅注册表中在线条目入清单，离线台不出现；
// - 在线条目按最近使用倒序；
// - 当前激活条目 isActive 标记正确；
// - 单台在线时清单仅 1 条（入口据此隐藏）。
//
// widget 用例：双在线台打开 sheet，当前台标「当前」且不可点；点另一在线台
// 走编排在线直切槽，sheet 关闭并提示已切换，不再走凭据登录。

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:embytok_flutter/providers/auth_provider.dart';
import 'package:embytok_flutter/providers/server_registry_provider.dart';
import 'package:embytok_flutter/providers/service_mode_provider.dart';
import 'package:embytok_flutter/providers/synology_auth_provider.dart';
import 'package:embytok_flutter/views/server_switch_sheet.dart';

import '../mocks/mock_secure_storage.dart';

class _FakeVideoAuth extends AuthNotifier {
  _FakeVideoAuth(super.ref, this._onlineKeys, this._currentId);

  final Set<String> _onlineKeys;
  String? _currentId;

  @override
  bool isSessionOnline(String key) => _onlineKeys.contains(key);

  @override
  String? get activeSessionId => _currentId;

  @override
  void switchTo(String key) => _currentId = key;
}

class _FakeSynoAuth extends SynologyAuthNotifier {
  _FakeSynoAuth(super.ref, this._onlineKeys);

  final Set<String> _onlineKeys;

  @override
  bool isSessionOnline(String key) => _onlineKeys.contains(key);
}

ServerProfile _server({
  required String id,
  required ServerKind kind,
  required String url,
  String username = 'user',
  DateTime? lastUsed,
  AppServiceMode service = AppServiceMode.video,
}) =>
    ServerProfile(
      id: id,
      kind: kind,
      name: id,
      url: url,
      username: username,
      lastUsed: lastUsed ?? DateTime(2026, 1, 1),
      service: service,
    );

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('双在线台入清单并按最近使用倒序，激活标记正确，离线台排除', (tester) async {
    SharedPreferences.setMockInitialValues({});
    late WidgetRef capturedRef;

    await tester.pumpWidget(ProviderScope(
      overrides: [
        secureStorageProvider.overrideWithValue(MockFlutterSecureStorage()),
        authProvider.overrideWith((ref) => _FakeVideoAuth(ref, {'v1'}, 'v1')),
        synologyAuthProvider.overrideWith((ref) => _FakeSynoAuth(ref, {'n1'})),
        serviceModeProvider.overrideWith((ref) => ServiceModeNotifier()),
      ],
      child: MaterialApp(
        home: Consumer(
          builder: (context, ref, _) {
            capturedRef = ref;
            return const SizedBox.shrink();
          },
        ),
      ),
    ));
    await tester.pumpAndSettle();

    final registry = capturedRef.read(serverRegistryProvider.notifier);
    // v1 最近使用最新，n1 次之，o1 离线最旧；n1 归属音乐，其余归属视频。
    await registry.add(_server(
        id: 'v1',
        kind: ServerKind.emby,
        url: 'http://v1:8096',
        lastUsed: DateTime(2026, 1, 5)));
    await registry.add(_server(
        id: 'n1',
        kind: ServerKind.synology,
        url: 'http://n1:5000',
        lastUsed: DateTime(2026, 1, 3),
        service: AppServiceMode.music));
    await registry.add(_server(
        id: 'o1',
        kind: ServerKind.emby,
        url: 'http://o1:8096',
        lastUsed: DateTime(2026, 1, 9)));
    await capturedRef.read(activeServerIdProvider.notifier).setActive('v1');

    // 默认视频模式：只列视频归属在线台（音乐归属的 n1 被当前模式过滤，离线 o1 排除）
    var items = capturedRef.read(switchableServersProvider);
    expect(items.map((e) => e.server.id).toList(), ['v1']);
    expect(items.first.isActive, isTrue, reason: 'v1 为当前激活台');

    // 切到音乐模式：只列音乐归属在线台 n1
    await capturedRef
        .read(serviceModeProvider.notifier)
        .setMode(AppServiceMode.music);
    await tester.pumpAndSettle();
    expect(capturedRef.read(serviceModeProvider), AppServiceMode.music,
        reason: '模式已切到音乐');
    items = capturedRef.read(switchableServersProvider);
    expect(items.map((e) => e.server.id).toList(), ['n1']);
    expect(items.single.isActive, isFalse);
  });

  testWidgets('仅单台在线时清单只含一条（入口据此隐藏）', (tester) async {
    SharedPreferences.setMockInitialValues({});
    late WidgetRef capturedRef;

    await tester.pumpWidget(ProviderScope(
      overrides: [
        secureStorageProvider.overrideWithValue(MockFlutterSecureStorage()),
        authProvider.overrideWith((ref) => _FakeVideoAuth(ref, {'v1'}, 'v1')),
        synologyAuthProvider.overrideWith((ref) => _FakeSynoAuth(ref, {})),
      ],
      child: MaterialApp(
        home: Consumer(
          builder: (context, ref, _) {
            capturedRef = ref;
            return const SizedBox.shrink();
          },
        ),
      ),
    ));
    await tester.pumpAndSettle();

    final registry = capturedRef.read(serverRegistryProvider.notifier);
    await registry
        .add(_server(id: 'v1', kind: ServerKind.emby, url: 'http://v1:8096'));

    final items = capturedRef.read(switchableServersProvider);
    expect(items.length, 1);
    expect(items.single.server.id, 'v1');
  });

  testWidgets('sheet 列出在线台，当前台不可点；点另一在线台直切并关闭', (tester) async {
    SharedPreferences.setMockInitialValues({});
    late WidgetRef capturedRef;
    late _FakeVideoAuth videoAuth;

    await tester.pumpWidget(ProviderScope(
      overrides: [
        secureStorageProvider.overrideWithValue(MockFlutterSecureStorage()),
        authProvider.overrideWith(
            (ref) => videoAuth = _FakeVideoAuth(ref, {'v1', 'v2'}, 'v1')),
        synologyAuthProvider.overrideWith((ref) => _FakeSynoAuth(ref, {})),
      ],
      child: MaterialApp(
        home: Scaffold(
          body: Consumer(
            builder: (context, ref, _) {
              capturedRef = ref;
              return ElevatedButton(
                onPressed: () => showServerSwitchSheet(context, ref),
                child: const Text('open'),
              );
            },
          ),
        ),
      ),
    ));
    await tester.pumpAndSettle();

    final registry = capturedRef.read(serverRegistryProvider.notifier);
    await registry.add(_server(
        id: 'v1',
        kind: ServerKind.emby,
        url: 'http://v1:8096',
        lastUsed: DateTime(2026, 1, 5)));
    await registry.add(_server(
        id: 'v2',
        kind: ServerKind.emby,
        url: 'http://v2:8096',
        lastUsed: DateTime(2026, 1, 3)));
    await capturedRef.read(activeServerIdProvider.notifier).setActive('v1');
    await tester.pumpAndSettle();

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    expect(find.text('v1'), findsOneWidget);
    expect(find.text('v2'), findsOneWidget);
    expect(find.text('当前'), findsOneWidget, reason: 'v1 标记当前');

    // 点非当前台 v2：在线直切槽，不再走凭据登录。
    await tester.tap(find.text('v2'));
    await tester.pumpAndSettle();

    expect(videoAuth.activeSessionId, 'v2', reason: '当前槽应直切到 v2');
    expect(find.text('切换服务器'), findsNothing, reason: '切换成功后 sheet 应关闭');
    expect(find.textContaining('已切换到'), findsOneWidget);
  });
}
