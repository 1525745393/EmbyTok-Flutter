// 首页顶部工具栏均分布局回归测试
//
// 窄屏竖屏下，顶部按钮（搜索/历史/推荐/关注/发现/本地/网格）应在整行均分，
// 图标与文字标签在各自格子内水平居中；历史问题是标签挤向左侧连成一串。
//
// 泵完整 EmbyTokApp + mock service，登录到首页 feed 空态后，取顶部标签的
// 实际矩形位置，校验其水平位置落在各自等分区间、不贴左。

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:embytok_flutter/app.dart';
import 'package:embytok_flutter/models/models.dart';
import 'package:embytok_flutter/providers/providers.dart';
import 'package:embytok_flutter/views/feed_view.dart';
import 'package:embytok_flutter/views/home_scaffold.dart';
import 'package:embytok_flutter/widgets/library_selector.dart';

import '../mocks/mock_services.dart';
import '../mocks/mock_secure_storage.dart';

/// 414 逻辑宽竖屏（1242x2688 @ 3.0 DPR），与真机窄屏一致。
void _usePortraitViewport(WidgetTester tester) {
  tester.view.physicalSize = const Size(1242, 2688);
  tester.view.devicePixelRatio = 3.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

Future<void> _dismissSelectorIfNeeded(WidgetTester tester) async {
  await tester.pump(const Duration(seconds: 1));
  if (find.byType(LibrarySelector).evaluate().isEmpty) return;
  final confirm = find.text('确认');
  if (confirm.evaluate().isNotEmpty) {
    await tester.tap(confirm.last);
    await tester.pump(const Duration(seconds: 1));
    return;
  }
  final close = find.byTooltip('关闭');
  if (close.evaluate().isNotEmpty) {
    await tester.tap(close.last);
    await tester.pump(const Duration(seconds: 1));
  }
}

void main() {
  testWidgets('首页顶部按钮窄屏均分，标签不贴左', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final mockService = MockEmbytokService();
    final mockSecure = MockFlutterSecureStorage();

    const testUser = User(id: 'u1', name: 'testuser', accessToken: 'tok');
    when(mockService.login(
      embyServerUrl: anyNamed('embyServerUrl'),
      username: anyNamed('username'),
      password: anyNamed('password'),
    )).thenAnswer((_) async => testUser);
    when(mockService.getLibraries(
      userId: anyNamed('userId'),
      serverUrl: anyNamed('serverUrl'),
      token: anyNamed('token'),
    )).thenAnswer((_) async => <Library>[
          Library(id: 'lib-1', name: '电影', type: 'movies'),
        ]);
    when(mockService.getLibraryItems(
      any,
      limit: anyNamed('limit'),
      offset: anyNamed('offset'),
      userId: anyNamed('userId'),
      serverUrl: anyNamed('serverUrl'),
      token: anyNamed('token'),
      sortBy: anyNamed('sortBy'),
      sortOrder: anyNamed('sortOrder'),
      searchTerm: anyNamed('searchTerm'),
      excludePlayed: anyNamed('excludePlayed'),
      cancelToken: anyNamed('cancelToken'),
    )).thenAnswer((_) async => PaginatedResponse<MediaItem>(
          items: const [],
          total: 0,
          offset: 0,
          limit: 20,
        ));

    _usePortraitViewport(tester);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          embytokServiceProvider.overrideWithValue(mockService),
          secureStorageProvider.overrideWithValue(mockSecure),
        ],
        child: const EmbyTokApp(),
      ),
    );
    await tester.pumpAndSettle();

    // 登录表单：服务器地址 / 用户名 / 密码
    await tester.enterText(
        find.byType(TextFormField).at(0), 'http://emby.example.com');
    await tester.enterText(find.byType(TextFormField).at(1), 'testuser');
    await tester.enterText(find.byType(TextFormField).at(2), 'password123');
    await tester.tap(find.text('登录'));
    await tester.pump(const Duration(seconds: 2));
    await _dismissSelectorIfNeeded(tester);

    expect(find.byType(HomeScaffold), findsOneWidget);
    expect(find.byType(FeedView), findsOneWidget);

    final viewWidth =
        tester.view.physicalSize.width / tester.view.devicePixelRatio;
    final viewHeight =
        tester.view.physicalSize.height / tester.view.devicePixelRatio;

    // 空态提示应在页面水平、垂直居中：标题/副标题中心 x 落在视口中线，
    // 纵向落在页面中部区间，不贴顶/贴左。
    for (final emptyText in ['暂无视频', '请选择其他媒体库', '还没有选择视频媒体库']) {
      final ef = find.text(emptyText);
      if (ef.evaluate().isNotEmpty) {
        final r = tester.getRect(ef);
        expect(r.center.dx, closeTo(viewWidth / 2, 1.0),
            reason: '$emptyText 应水平居中');
        expect(
            r.center.dy, inExclusiveRange(viewHeight * 0.35, viewHeight * 0.65),
            reason: '$emptyText 应位于页面中部');
      }
    }

    const labels = ['搜索', '历史', '推荐', '关注', '发现', '本地', '网格'];
    final found = <MapEntry<String, double>>[];
    for (final label in labels) {
      final finder = find.text(label);
      if (finder.evaluate().isNotEmpty) {
        final r = tester.getRect(finder);
        found.add(MapEntry(label, r.center.dx));
      }
    }

    expect(found.length, greaterThanOrEqualTo(5), reason: '顶部按钮至少渲染 5 个');

    final n = found.length;
    // 每个标签中心应落在对应等分格子的居中区间，且不贴向屏幕左缘。
    for (var i = 0; i < found.length; i++) {
      final label = found[i].key;
      final center = found[i].value;
      final cellLeft = viewWidth * i / n;
      final cellRight = viewWidth * (i + 1) / n;
      expect(center, greaterThan(cellLeft + 1), reason: '$label 在第 $i 格不应贴左');
      expect(center, lessThan(cellRight - 1), reason: '$label 在第 $i 格不应贴右');
    }

    // 单调递增，确认顺序与均分一致
    for (var i = 1; i < found.length; i++) {
      expect(found[i].value, greaterThan(found[i - 1].value));
    }

    // 卸载 App + 推进虚拟时间，清理后台 Timer，避免 !timersPending
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 2));
  });
}
