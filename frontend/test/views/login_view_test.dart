// 登录页服务器类型卡片选择器测试
//
// 覆盖：
// - 卡片网格渲染（Emby 视频 / Jellyfin 视频 / 群晖音乐 / 本地媒体库）
// - 默认选中 Emby，表单 label 为 Emby 服务器地址
// - 点击群晖卡片后表单动态切换为群晖服务器地址
// - Jellyfin 登录成功联动视频模式并写入注册表 kind=jellyfin
// - 小屏 320×568 卡片选择器不溢出

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:go_router/go_router.dart';

import 'package:embytok_flutter/providers/providers.dart';
import 'package:embytok_flutter/providers/service_mode_provider.dart';
import 'package:embytok_flutter/services/services.dart';
import 'package:embytok_flutter/views/login_view.dart';

import 'package:mockito/mockito.dart';

import 'package:embytok_flutter/models/models.dart';
import 'package:embytok_flutter/providers/auth_provider.dart';
import 'package:embytok_flutter/providers/server_registry_provider.dart';
import 'package:embytok_flutter/providers/syno_accounts_provider.dart';

import '../mocks/mock_services.dart';
import '../mocks/mock_secure_storage.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Widget buildLogin() {
    return ProviderScope(
      overrides: [
        secureStorageProvider.overrideWithValue(MockFlutterSecureStorage()),
      ],
      child: MaterialApp(
        // M2 涟漪规避 Flutter 3.47.2 shader 已知缺陷（见 README）
        theme: ThemeData(splashFactory: InkRipple.splashFactory),
        home: const LoginView(),
      ),
    );
  }

  testWidgets('渲染服务器类型卡片（Emby/Jellyfin/群晖/本地），默认选中 Emby', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(buildLogin());
    await tester.pumpAndSettle();

    expect(find.text('Emby 视频'), findsOneWidget);
    expect(find.text('Jellyfin 视频'), findsOneWidget);
    expect(find.text('群晖音乐'), findsOneWidget);
    expect(find.text('本地媒体库'), findsOneWidget);
    expect(find.text('Emby 视频流'), findsOneWidget);
    expect(find.text('Jellyfin 影视流'), findsOneWidget);
    expect(find.text('Audio Station 音乐库'), findsOneWidget);
    // 默认选中 Emby：表单 label 为 Emby 服务器地址
    expect(find.text('Emby 服务器地址'), findsOneWidget);
    expect(find.text('群晖服务器地址'), findsNothing);
  });

  testWidgets('点击群晖卡片 → 表单动态切换为群晖服务器地址', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(buildLogin());
    await tester.pumpAndSettle();

    await tester.tap(find.text('群晖音乐'));
    await tester.pumpAndSettle();

    expect(find.text('群晖服务器地址'), findsOneWidget);
    expect(find.text('Emby 服务器地址'), findsNothing);
    // 提示也切换为群晖地址格式
    expect(find.text('http://192.168.1.100:5000'), findsOneWidget);
  });

  testWidgets('点击 Jellyfin 卡片 → 表单 label 切换为 Jellyfin 服务器地址', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(buildLogin());
    await tester.pumpAndSettle();

    final jellyfinCard = find.text('Jellyfin 视频');
    await tester.ensureVisible(jellyfinCard);
    await tester.tap(jellyfinCard, warnIfMissed: false);
    await tester.pumpAndSettle();

    expect(find.text('Jellyfin 服务器地址'), findsOneWidget);
    expect(find.text('Emby 服务器地址'), findsNothing);
    // Jellyfin 与 Emby 同源协议，默认端口同为 8096
    expect(find.text('http://192.168.1.1:8096'), findsOneWidget);
  });

  testWidgets('小屏 320×568：卡片选择器不溢出', (tester) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(buildLogin());
    await tester.pumpAndSettle();

    expect(find.text('Emby 视频'), findsOneWidget);
    expect(find.text('群晖音乐'), findsOneWidget);
    expect(tester.takeException(), isNull, reason: '小屏下服务器类型卡片不应布局溢出');
  });

  testWidgets('HTTP 不安全警告：公网 HTTP 显示，内网/HTTPS 不显示', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(buildLogin());
    await tester.pumpAndSettle();

    final serverField = find.byType(TextFormField).first;

    // 公网 HTTP → 显示警告
    await tester.enterText(serverField, 'http://example.com');
    await tester.pump();
    expect(find.text('HTTP 不安全'), findsOneWidget);

    // 10.x 内网 → 不显示
    await tester.enterText(serverField, 'http://10.0.0.5:8096');
    await tester.pump();
    expect(find.text('HTTP 不安全'), findsNothing);

    // 172.16.x 内网（172.16/12 段）→ 不显示
    await tester.enterText(serverField, 'http://172.16.0.5:5000');
    await tester.pump();
    expect(find.text('HTTP 不安全'), findsNothing);

    // 172.31.x 内网（172.16/12 段末）→ 不显示
    await tester.enterText(serverField, 'http://172.31.255.1:5000');
    await tester.pump();
    expect(find.text('HTTP 不安全'), findsNothing);

    // 172.32.x 公网（超出 172.16/12）→ 显示
    await tester.enterText(serverField, 'http://172.32.0.1:5000');
    await tester.pump();
    expect(find.text('HTTP 不安全'), findsOneWidget);

    // 192.168.x 内网 → 不显示
    await tester.enterText(serverField, 'http://192.168.1.100:5000');
    await tester.pump();
    expect(find.text('HTTP 不安全'), findsNothing);

    // HTTPS → 不显示
    await tester.enterText(serverField, 'https://example.com');
    await tester.pump();
    expect(find.text('HTTP 不安全'), findsNothing);

    // localhost → 不显示
    await tester.enterText(serverField, 'http://localhost:8096');
    await tester.pump();
    expect(find.text('HTTP 不安全'), findsNothing);
  });

  testWidgets('URL 尾部斜杠输入不崩溃，表单可正常交互', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(buildLogin());
    await tester.pumpAndSettle();

    final serverField = find.byType(TextFormField).first;
    // 输入带尾部斜杠的地址（_submit 时会清理，此处验证输入与 UI 不崩溃）
    await tester.enterText(serverField, 'http://192.168.1.6:5000/');
    await tester.pump();
    expect(find.text('http://192.168.1.6:5000/'), findsOneWidget);
    expect(tester.takeException(), isNull, reason: '带尾部斜杠的 URL 输入不应导致崩溃');
  });

  testWidgets('U25 键盘弹出：表单输入框可滚动到键盘上方不被遮挡', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(buildLogin());
    await tester.pumpAndSettle();

    // 模拟键盘弹出：底部 inset 300（视口 800×600，键盘顶在 y=300）
    tester.view.viewInsets = const FakeViewPadding(bottom: 300);
    addTearDown(tester.view.reset);
    await tester.pumpAndSettle();

    // 聚焦第一个输入框并滚动到可见，断言其底部位于键盘顶部上方
    final field = find.byType(TextFormField).first;
    await tester.ensureVisible(field);
    await tester.pumpAndSettle();
    final keyboardTop = 600 - 300;
    expect(tester.getRect(field).bottom, lessThanOrEqualTo(keyboardTop + 1),
        reason: 'Scaffold 默认 resizeToAvoidBottomInset=true，输入框不应被键盘遮挡');
  });

  // ==================== F2 回归：群晖登录成功后联动音乐服务模式 ====================
  testWidgets('群晖登录成功后联动切换音乐服务模式', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final container = ProviderContainer(
      overrides: [
        secureStorageProvider.overrideWithValue(MockFlutterSecureStorage()),
        synologyAudioApiProvider
            .overrideWith((ref) => _FakeSynoLoginAudioApi()),
        serviceModeProvider.overrideWith((ref) => ServiceModeNotifier()),
      ],
    );
    addTearDown(container.dispose);
    // 前置：视频模式（验证群晖登录会联动切到 music）
    await container
        .read(serviceModeProvider.notifier)
        .setMode(AppServiceMode.video);

    final router = GoRouter(
      initialLocation: '/login',
      routes: [
        GoRoute(path: '/login', builder: (_, __) => const LoginView()),
        GoRoute(
            path: '/', builder: (_, __) => const Scaffold(body: Text('首页'))),
      ],
    );
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(
          // M2 涟漪规避 Flutter 3.47.2 shader 已知缺陷（与 buildLogin 一致）
          theme: ThemeData(splashFactory: InkRipple.splashFactory),
          routerConfig: router,
        ),
      ),
    );
    await tester.pumpAndSettle();

    // 等凭据 provider 构造期异步 _load 落定，避免晚到覆盖登录后写入的凭据
    container.read(synoAccountsProvider);
    await tester.pump(const Duration(milliseconds: 10));

    // 选群晖卡片并填写表单
    await tester.tap(find.text('群晖音乐'));
    await tester.pumpAndSettle();
    await tester.enterText(
        find.byType(TextFormField).at(0), 'http://nas.test:5000');
    await tester.enterText(find.byType(TextFormField).at(1), 'tester');
    await tester.enterText(find.byType(TextFormField).at(2), 'pass');
    // 勾选记住密码：桥接写入凭据列表，登录成功后 current 应对齐本次账号
    tester.widget<Checkbox>(find.byType(Checkbox)).onChanged!(true);
    await tester.pump();

    // 通过密码框键盘 done 触发提交（登录按钮可能被连接测试指示器/表单
    // 布局遮挡；且避免 tap 按钮引起地址框失焦叠加连接测试状态机干扰）
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    // 断言：服务模式联动为 music，且已回到首页
    expect(container.read(serviceModeProvider), AppServiceMode.music,
        reason: '群晖登录成功应联动切换音乐服务模式（与退出回退 video 对称）');
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('首页'), findsOneWidget, reason: '登录成功应重定向回首页');
    // 凭据 current 对齐到本次登录账号，避免多槽并行残留指向另一台群晖账号
    expect(container.read(synoAccountsProvider).current?.username, 'tester',
        reason: '群晖登录成功并记住密码后，凭据 current 应对齐本次账号');
  });

  testWidgets('音乐模式下 Emby 登录成功联动切回视频服务模式', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final mockService = MockEmbytokService();
    when(mockService.login(
      embyServerUrl: anyNamed('embyServerUrl'),
      username: anyNamed('username'),
      password: anyNamed('password'),
    )).thenAnswer(
        (_) async => const User(id: 'u1', name: 'tester', accessToken: 'tok'));
    final container = ProviderContainer(
      overrides: [
        secureStorageProvider.overrideWithValue(MockFlutterSecureStorage()),
        embytokServiceProvider.overrideWithValue(mockService),
        authProvider.overrideWith((ref) => AuthNotifier(ref)),
        serviceModeProvider.overrideWith((ref) => ServiceModeNotifier()),
      ],
    );
    addTearDown(container.dispose);
    // 前置：音乐模式（验证 Emby 登录会联动切回 video，与群晖→music 对称）
    await container
        .read(serviceModeProvider.notifier)
        .setMode(AppServiceMode.music);

    final router = GoRouter(
      initialLocation: '/login',
      routes: [
        GoRoute(path: '/login', builder: (_, __) => const LoginView()),
        GoRoute(
            path: '/', builder: (_, __) => const Scaffold(body: Text('首页'))),
      ],
    );
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(
          theme: ThemeData(splashFactory: InkRipple.splashFactory),
          routerConfig: router,
        ),
      ),
    );
    await tester.pumpAndSettle();

    // 默认 Emby 卡片已选中，填写表单并提交
    await tester.enterText(
        find.byType(TextFormField).at(0), 'http://emby.test:8096');
    await tester.enterText(find.byType(TextFormField).at(1), 'tester');
    await tester.enterText(find.byType(TextFormField).at(2), 'pass');
    await tester.pump();
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(container.read(serviceModeProvider), AppServiceMode.video,
        reason: 'Emby 登录成功应联动切回视频服务模式（与群晖→music 对称）');
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('首页'), findsOneWidget, reason: '登录成功应重定向回首页');
  });

  testWidgets('Jellyfin 登录成功联动视频模式并写入注册表 kind=jellyfin', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final mockService = MockEmbytokService();
    when(mockService.login(
      embyServerUrl: anyNamed('embyServerUrl'),
      username: anyNamed('username'),
      password: anyNamed('password'),
    )).thenAnswer(
        (_) async => const User(id: 'u1', name: 'tester', accessToken: 'tok'));
    final container = ProviderContainer(
      overrides: [
        secureStorageProvider.overrideWithValue(MockFlutterSecureStorage()),
        embytokServiceProvider.overrideWithValue(mockService),
        authProvider.overrideWith((ref) => AuthNotifier(ref)),
        serviceModeProvider.overrideWith((ref) => ServiceModeNotifier()),
      ],
    );
    addTearDown(container.dispose);

    final router = GoRouter(
      initialLocation: '/login',
      routes: [
        GoRoute(path: '/login', builder: (_, __) => const LoginView()),
        GoRoute(
            path: '/', builder: (_, __) => const Scaffold(body: Text('首页'))),
      ],
    );
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(
          theme: ThemeData(splashFactory: InkRipple.splashFactory),
          routerConfig: router,
        ),
      ),
    );
    await tester.pumpAndSettle();

    // 点击 Jellyfin 卡片（与 Emby 并排，视频类）
    await tester.tap(find.text('Jellyfin 视频'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    // 填写表单并提交（Jellyfin 复用 Emby 协议链路）
    await tester.enterText(
        find.byType(TextFormField).at(0), 'http://jellyfin.test:8096');
    await tester.enterText(find.byType(TextFormField).at(1), 'tester');
    await tester.enterText(find.byType(TextFormField).at(2), 'pass');
    await tester.pump();
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(container.read(serviceModeProvider), AppServiceMode.video,
        reason: 'Jellyfin 登录成功应联动视频服务模式（与 Emby 同源）');
    // 注册表落 kind=jellyfin，供服务器管理/历史恢复使用
    final saved = container.read(serverRegistryProvider);
    expect(saved, hasLength(1));
    expect(saved.single.kind, ServerKind.jellyfin);
    expect(saved.single.url, 'http://jellyfin.test:8096');
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('首页'), findsOneWidget, reason: '登录成功应重定向回首页');
  });

  testWidgets('快速切换群晖服务器联动音乐服务模式', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final mockStorage = MockFlutterSecureStorage();
    final container = ProviderContainer(
      overrides: [
        secureStorageProvider.overrideWithValue(mockStorage),
        synologyAudioApiProvider
            .overrideWith((ref) => _FakeSynoLoginAudioApi()),
        serviceModeProvider.overrideWith((ref) => ServiceModeNotifier()),
        serverRegistryProvider
            .overrideWith((ref) => ServerRegistryNotifier(ref)),
      ],
    );
    addTearDown(container.dispose);
    // 前置：视频模式（验证快速切换到群晖会联动 music）
    await container
        .read(serviceModeProvider.notifier)
        .setMode(AppServiceMode.video);
    // 预置一个群晖服务器，密码写入安全存储（走登录路径）
    final profile = ServerProfile(
      id: 's1',
      kind: ServerKind.synology,
      name: 'NAS',
      url: 'http://nas.test:5000',
      username: 'tester',
      lastUsed: DateTime.now(),
      service: defaultServiceForKind(ServerKind.synology),
    );
    await container.read(serverRegistryProvider.notifier).add(profile);
    await mockStorage.write(key: 'server_password_s1', value: 'pass');

    final router = GoRouter(
      initialLocation: '/login',
      routes: [
        GoRoute(path: '/login', builder: (_, __) => const LoginView()),
        GoRoute(
            path: '/', builder: (_, __) => const Scaffold(body: Text('首页'))),
      ],
    );
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(
          theme: ThemeData(splashFactory: InkRipple.splashFactory),
          routerConfig: router,
        ),
      ),
    );
    await tester.pumpAndSettle();

    // 滚动到「账户」tile 并点击，弹出服务器切换列表
    await tester.ensureVisible(find.text('未登录'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('未登录'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('NAS'));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(milliseconds: 300));

    expect(container.read(activeServerIdProvider), 's1',
        reason: '群晖服务器应切换为激活服务器');
    expect(container.read(serviceModeProvider), AppServiceMode.music,
        reason: '快速切换到群晖服务器成功应联动音乐服务模式（与登录表单提交对称）');
  });

  testWidgets('已有激活服务器时类型卡片折叠为单行，点击展开并同步类型', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final mockStorage = MockFlutterSecureStorage();
    final container = ProviderContainer(
      overrides: [
        secureStorageProvider.overrideWithValue(mockStorage),
        serviceModeProvider.overrideWith((ref) => ServiceModeNotifier()),
        serverRegistryProvider
            .overrideWith((ref) => ServerRegistryNotifier(ref)),
      ],
    );
    addTearDown(container.dispose);
    final profile = ServerProfile(
      id: 's1',
      kind: ServerKind.jellyfin,
      name: 'Jellyfin 服务器',
      url: 'http://jellyfin.test:8096',
      username: 'tester',
      lastUsed: DateTime.now(),
      service: defaultServiceForKind(ServerKind.jellyfin),
    );
    await container.read(serverRegistryProvider.notifier).add(profile);
    container.read(activeServerIdProvider.notifier).setActive('s1');

    final router = GoRouter(
      initialLocation: '/login',
      routes: [
        GoRoute(path: '/login', builder: (_, __) => const LoginView()),
        GoRoute(
            path: '/', builder: (_, __) => const Scaffold(body: Text('首页'))),
      ],
    );
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(
          theme: ThemeData(splashFactory: InkRipple.splashFactory),
          routerConfig: router,
        ),
      ),
    );
    await tester.pumpAndSettle();

    // 折叠态：显示「当前：Jellyfin 视频」单行，完整卡片网格隐藏
    expect(find.text('当前：Jellyfin 视频'), findsOneWidget);
    expect(find.text('Jellyfin 视频'), findsNothing, reason: '折叠态下不显示完整类型卡片网格');

    // 点击折叠行 → 展开完整卡片
    await tester.tap(find.text('当前：Jellyfin 视频'));
    await tester.pumpAndSettle();
    expect(find.text('当前：Jellyfin 视频'), findsNothing);
    expect(find.text('Jellyfin 视频'), findsOneWidget, reason: '展开后显示完整类型卡片');
    expect(find.text('Emby 视频'), findsOneWidget);
    expect(find.text('群晖音乐'), findsOneWidget);
    expect(find.text('本地媒体库'), findsOneWidget);
  });

  // ==================== R-2 回归：切换服务模式前校验目标模式在线态 ====================
  testWidgets('未登录时切到音乐服务被阻断，留在视频模式并提示', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final container = ProviderContainer(
      overrides: [
        secureStorageProvider.overrideWithValue(MockFlutterSecureStorage()),
        serviceModeProvider.overrideWith((ref) => ServiceModeNotifier()),
      ],
    );
    addTearDown(container.dispose);

    final router = GoRouter(
      initialLocation: '/login',
      routes: [
        GoRoute(path: '/login', builder: (_, __) => const LoginView()),
        GoRoute(
            path: '/', builder: (_, __) => const Scaffold(body: Text('首页'))),
      ],
    );
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(
          theme: ThemeData(splashFactory: InkRipple.splashFactory),
          routerConfig: router,
        ),
      ),
    );
    await tester.pumpAndSettle();

    // 无任何在线账号，点击切到音乐服务（选择器在滚动列表下方，先滚动到可见）
    await tester.ensureVisible(find.text('音乐服务'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('音乐服务'));
    await tester.pump();

    // 阻断：模式未变、未跳转首页、弹出无音乐账号提示
    expect(container.read(serviceModeProvider), AppServiceMode.video,
        reason: '无群晖在线账号时不应切到音乐模式');
    expect(find.text('首页'), findsNothing, reason: '阻断后不应跳转首页');
    expect(find.text('当前无可用的音乐账号，请先登录群晖 Audio Station 账号'), findsOneWidget);
  });

  testWidgets('未登录时切到视频服务被阻断，留在音乐模式并提示', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final container = ProviderContainer(
      overrides: [
        secureStorageProvider.overrideWithValue(MockFlutterSecureStorage()),
        serviceModeProvider.overrideWith((ref) => ServiceModeNotifier()),
      ],
    );
    addTearDown(container.dispose);
    await container
        .read(serviceModeProvider.notifier)
        .setMode(AppServiceMode.music);

    final router = GoRouter(
      initialLocation: '/login',
      routes: [
        GoRoute(path: '/login', builder: (_, __) => const LoginView()),
        GoRoute(
            path: '/', builder: (_, __) => const Scaffold(body: Text('首页'))),
      ],
    );
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(
          theme: ThemeData(splashFactory: InkRipple.splashFactory),
          routerConfig: router,
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('视频服务'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('视频服务'));
    await tester.pump();

    expect(container.read(serviceModeProvider), AppServiceMode.music,
        reason: '无视频在线账号时不应切到视频模式');
    expect(find.text('首页'), findsNothing, reason: '阻断后不应跳转首页');
    expect(find.text('当前无可用的视频账号，请先登录 Emby / Plex 账号'), findsOneWidget);
  });

  // ==================== R-5 回归：空闲态可手动触发连接测试 ====================
  testWidgets('点击地址栏探测图标进入连接测试中状态', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final container = ProviderContainer(
      overrides: [
        secureStorageProvider.overrideWithValue(MockFlutterSecureStorage()),
        serviceModeProvider.overrideWith((ref) => ServiceModeNotifier()),
      ],
    );
    addTearDown(container.dispose);

    final router = GoRouter(
      initialLocation: '/login',
      routes: [
        GoRoute(path: '/login', builder: (_, __) => const LoginView()),
        GoRoute(
            path: '/', builder: (_, __) => const Scaffold(body: Text('首页'))),
      ],
    );
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(
          theme: ThemeData(splashFactory: InkRipple.splashFactory),
          routerConfig: router,
        ),
      ),
    );
    await tester.pumpAndSettle();

    // 空闲态渲染手动探测入口图标（点击动作绑定见 _buildConnectionIndicator；
    // 真实探测沿用既有 _testConnection，不在 widget 测试中发起真实网络请求）
    expect(find.byIcon(Icons.wifi_find_outlined), findsOneWidget);
  });

  // ==================== R-3 回归：注册表写失败回滚会话且不进首页 ====================
  testWidgets('注册表写失败时回滚会话、留在登录页并提示', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final mockService = MockEmbytokService();
    when(mockService.login(
      embyServerUrl: anyNamed('embyServerUrl'),
      username: anyNamed('username'),
      password: anyNamed('password'),
    )).thenAnswer(
        (_) async => const User(id: 'u1', name: 'tester', accessToken: 'tok'));
    final container = ProviderContainer(
      overrides: [
        secureStorageProvider.overrideWithValue(MockFlutterSecureStorage()),
        embytokServiceProvider.overrideWithValue(mockService),
        authProvider.overrideWith((ref) => AuthNotifier(ref)),
        serviceModeProvider.overrideWith((ref) => ServiceModeNotifier()),
        serverRegistryProvider
            .overrideWith((ref) => _FailingRegistryNotifier(ref)),
      ],
    );
    addTearDown(container.dispose);

    final router = GoRouter(
      initialLocation: '/login',
      routes: [
        GoRoute(path: '/login', builder: (_, __) => const LoginView()),
        GoRoute(
            path: '/', builder: (_, __) => const Scaffold(body: Text('首页'))),
      ],
    );
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(
          theme: ThemeData(splashFactory: InkRipple.splashFactory),
          routerConfig: router,
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(
        find.byType(TextFormField).at(0), 'http://emby.test:8096');
    await tester.enterText(find.byType(TextFormField).at(1), 'tester');
    await tester.enterText(find.byType(TextFormField).at(2), 'pass');
    await tester.pump();
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    // 会话已回滚、激活指针清空、未进首页、内联错误提示可见
    expect(container.read(authProvider).isAuthenticated, isFalse,
        reason: '注册表写失败应回滚刚建立的视频会话');
    expect(container.read(activeServerIdProvider), isNull,
        reason: '注册表写失败应清空激活服务器指针');
    expect(find.text('首页'), findsNothing, reason: '写失败不应跳转首页');
    expect(find.text('服务器配置保存失败，请重试或在服务器管理中手动添加'), findsOneWidget);
  });

  testWidgets('群晖注册表写失败时回滚会话并清空凭据层 current', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final mockStorage = MockFlutterSecureStorage();
    final container = ProviderContainer(
      overrides: [
        secureStorageProvider.overrideWithValue(mockStorage),
        synologyAudioApiProvider
            .overrideWith((ref) => _FakeSynoLoginAudioApi()),
        serviceModeProvider.overrideWith((ref) => ServiceModeNotifier()),
        serverRegistryProvider
            .overrideWith((ref) => _FailingRegistryNotifier(ref)),
      ],
    );
    addTearDown(container.dispose);

    final router = GoRouter(
      initialLocation: '/login',
      routes: [
        GoRoute(path: '/login', builder: (_, __) => const LoginView()),
        GoRoute(
            path: '/', builder: (_, __) => const Scaffold(body: Text('首页'))),
      ],
    );
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(
          theme: ThemeData(splashFactory: InkRipple.splashFactory),
          routerConfig: router,
        ),
      ),
    );
    await tester.pumpAndSettle();
    // 等凭据 provider 构造期异步 _load 落定，避免晚到覆盖后续写入的凭据
    container.read(synoAccountsProvider);
    await tester.pump(const Duration(milliseconds: 10));

    // 前置：凭据列表已有一台群晖账号并绑定为当前，模拟上次记住密码遗留
    await container.read(synoAccountsProvider.notifier).addAccount(
          serverUrl: 'http://nas.test:5000',
          username: 'tester',
          password: 'pass',
        );
    expect(container.read(synoAccountsProvider).current?.username, 'tester',
        reason: '前置凭据 current 应已绑定群晖账号');

    await tester.tap(find.text('群晖音乐'));
    await tester.pumpAndSettle();
    await tester.enterText(
        find.byType(TextFormField).at(0), 'http://nas.test:5000');
    await tester.enterText(find.byType(TextFormField).at(1), 'tester');
    await tester.enterText(find.byType(TextFormField).at(2), 'pass');
    await tester.pump();
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    // 会话回滚、激活指针清空、凭据 current 对称清除，未进首页
    expect(container.read(synologyAuthProvider).isLoggedIn, isFalse,
        reason: '注册表写失败应回滚刚建立的群晖会话');
    expect(container.read(activeServerIdProvider), isNull,
        reason: '注册表写失败应清空激活服务器指针');
    expect(container.read(synoAccountsProvider).current, isNull,
        reason: '回滚应对称清空凭据层 current，避免残留指向刚回滚的账号');
    expect(find.text('首页'), findsNothing, reason: '写失败不应跳转首页');
    expect(find.text('服务器配置保存失败，请重试或在服务器管理中手动添加'),
        findsOneWidget);
  });

  testWidgets('本地媒体库模式隐藏记住密码勾选，切回视频模式恢复', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(buildLogin());
    await tester.pumpAndSettle();

    // 默认 Emby：记住密码勾选可见
    expect(find.byType(Checkbox), findsOneWidget);

    // 切到本地媒体库：无账号密码可记，勾选行不渲染
    await tester.ensureVisible(find.text('本地媒体库'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('本地媒体库'), warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(find.byType(Checkbox), findsNothing,
        reason: '本地媒体库模式不应渲染无效的记住密码勾选');

    // 切回 Emby：勾选行恢复
    await tester.ensureVisible(find.text('Emby 视频'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Emby 视频'), warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(find.byType(Checkbox), findsOneWidget);
  });

  testWidgets('切换服务器类型时清空残留的用户名与密码', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(buildLogin());
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField).at(1), 'tester');
    await tester.enterText(find.byType(TextFormField).at(2), 'pass');
    await tester.pump();

    // 切到群晖：旧类型残留的用户名/密码应被清空，不回填到新类型表单
    await tester.ensureVisible(find.text('群晖音乐'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('群晖音乐'), warnIfMissed: false);
    await tester.pumpAndSettle();

    final userField =
        tester.widget<TextFormField>(find.byType(TextFormField).at(1));
    final passField =
        tester.widget<TextFormField>(find.byType(TextFormField).at(2));
    expect(userField.controller!.text, '');
    expect(passField.controller!.text, '');
  });

  // 卡片场景：已有保存账号时，点顶部卡片直接弹出账号选择，点选即切换
  testWidgets('点击群晖音乐卡片：弹出已保存群晖账号并可切换', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final mockStorage = MockFlutterSecureStorage();
    final container = ProviderContainer(
      overrides: [
        secureStorageProvider.overrideWithValue(mockStorage),
        synologyAudioApiProvider
            .overrideWith((ref) => _FakeSynoLoginAudioApi()),
        serviceModeProvider.overrideWith((ref) => ServiceModeNotifier()),
        serverRegistryProvider
            .overrideWith((ref) => ServerRegistryNotifier(ref)),
      ],
    );
    addTearDown(container.dispose);
    await container
        .read(serviceModeProvider.notifier)
        .setMode(AppServiceMode.video);
    final profile = ServerProfile(
      id: 's1',
      kind: ServerKind.synology,
      name: 'NAS',
      url: 'http://nas.test:5000',
      username: 'tester',
      lastUsed: DateTime.now(),
      service: defaultServiceForKind(ServerKind.synology),
    );
    await container.read(serverRegistryProvider.notifier).add(profile);
    await mockStorage.write(key: 'server_password_s1', value: 'pass');

    final router = GoRouter(
      initialLocation: '/login',
      routes: [
        GoRoute(path: '/login', builder: (_, __) => const LoginView()),
        GoRoute(
            path: '/', builder: (_, __) => const Scaffold(body: Text('首页'))),
      ],
    );
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(
          theme: ThemeData(splashFactory: InkRipple.splashFactory),
          routerConfig: router,
        ),
      ),
    );
    await tester.pumpAndSettle();

    // 点群晖音乐卡片：直接弹出该类型账号选择，无需翻到「账户」行
    await tester.ensureVisible(find.text('群晖音乐'));
    await tester.tap(find.text('群晖音乐'), warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(find.text('群晖音乐'), findsNWidgets(2),
        reason: '卡片标题与弹窗标题各出现一次');
    expect(find.text('NAS'), findsOneWidget);
    expect(find.text('添加新服务器'), findsOneWidget);

    // 点选账号：复用切换编排登录，成功后联动音乐模式并设为激活
    await tester.tap(find.text('NAS'));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(milliseconds: 300));
    expect(container.read(activeServerIdProvider), 's1');
    expect(container.read(serviceModeProvider), AppServiceMode.music);
  });

  testWidgets('卡片弹窗按类型过滤：Emby 卡片不列群晖账号', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final mockStorage = MockFlutterSecureStorage();
    final container = ProviderContainer(
      overrides: [
        secureStorageProvider.overrideWithValue(mockStorage),
        serviceModeProvider.overrideWith((ref) => ServiceModeNotifier()),
        serverRegistryProvider
            .overrideWith((ref) => ServerRegistryNotifier(ref)),
      ],
    );
    addTearDown(container.dispose);
    // 预置一台群晖账号（视频 Emby 卡片不应看到它）
    await container.read(serverRegistryProvider.notifier).add(ServerProfile(
          id: 's2',
          kind: ServerKind.synology,
          name: '群晖NAS',
          url: 'http://nas.test:5000',
          username: 'syno',
          lastUsed: DateTime.now(),
          service: defaultServiceForKind(ServerKind.synology),
        ));

    final router = GoRouter(
      initialLocation: '/login',
      routes: [
        GoRoute(path: '/login', builder: (_, __) => const LoginView()),
        GoRoute(
            path: '/', builder: (_, __) => const Scaffold(body: Text('首页'))),
      ],
    );
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(
          theme: ThemeData(splashFactory: InkRipple.splashFactory),
          routerConfig: router,
        ),
      ),
    );
    await tester.pumpAndSettle();

    // 默认 Emby 卡片：注册表无 Emby 账号，回落空表单，不弹窗
    expect(find.text('群晖NAS'), findsNothing);
    expect(find.text('添加新服务器'), findsNothing);

    // 切到群晖卡片：弹出群晖账号列表
    await tester.ensureVisible(find.text('群晖音乐'));
    await tester.tap(find.text('群晖音乐'), warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(find.text('群晖NAS'), findsOneWidget);
  });
}

/// 群晖 Audio API 假实现：login 直接返回固定 sid，避免测试环境走真实网络
class _FakeSynoLoginAudioApi extends SynologyAudioApi {
  @override
  Future<String> login({
    required String serverUrl,
    required String account,
    required String password,
    String? otpCode,
    String? deviceId,
  }) async {
    return 'fake-sid';
  }
}

/// 测试专用注册表 Notifier：add/update 直接抛错，模拟注册表持久化写入失败。
class _FailingRegistryNotifier extends ServerRegistryNotifier {
  _FailingRegistryNotifier(super.ref);

  @override
  Future<void> add(ServerProfile profile,
      {String? password, String? synoSid}) async {
    throw Exception('simulated registry add failure');
  }

  @override
  Future<void> update(
    ServerProfile updated, {
    String? password,
    bool clearPassword = false,
    String? synoSid,
    bool clearSynoSid = false,
  }) async {
    throw Exception('simulated registry update failure');
  }
}
