/// 主视频流选择弹层：本地源选择与确认落库回归测试
///
/// 固定交互模型：本地源（全部本地 / 文件夹源）点卡片仅更新临时选中，
/// 与收藏夹、服务器库互斥；点「确认」统一写入 localFeedSourceIdProvider。
/// - 文件夹源：写入源 id（非空）
/// - 全部本地视频：写入空字符串 ''（区别于 null 的未选本地源）
/// 计数口径（已刮削条目 + 短视频，短视频不刮削首帧兜底）与主 feed 本地流共用
/// 同一过滤条件，由既有本地流回归保护。
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:embytok_flutter/models/file_source.dart';
import 'package:embytok_flutter/models/library.dart';
import 'package:embytok_flutter/models/local_video_item.dart';
import 'package:embytok_flutter/providers/file_sources_provider.dart';
import 'package:embytok_flutter/providers/library_provider.dart';
import 'package:embytok_flutter/providers/local_video_provider.dart';
import 'package:embytok_flutter/services/scrape_service.dart';
import 'package:embytok_flutter/widgets/library_selector.dart';
import 'package:embytok_flutter/widgets/tv_focusable.dart';

class _FixedFileSourcesNotifier extends FileSourcesNotifier {
  _FixedFileSourcesNotifier(this._sources);
  final List<FileSource> _sources;

  @override
  List<FileSource> get state => _sources;
}

class _FakeLocalVideoNotifier extends LocalVideoNotifier {
  _FakeLocalVideoNotifier(super.ref,
      {List<LocalVideoItem> items = const [],
      Map<String, ScrapedMedia> scrapedMap = const {}}) {
    state = LocalVideoState(items: items, scrapedMap: scrapedMap);
  }
}

Widget _harness(
  List<FileSource> sources, {
  LocalFeedSourceIdNotifier? seed,
  List<LocalVideoItem> items = const [],
  Map<String, ScrapedMedia> scrapedMap = const {},
}) {
  return ProviderScope(
    overrides: [
      libraryListProvider.overrideWith((ref) async => const <Library>[]),
      fileSourcesProvider
          .overrideWith((ref) => _FixedFileSourcesNotifier(sources)),
      localVideoProvider.overrideWith(
          (ref) => _FakeLocalVideoNotifier(ref, items: items, scrapedMap: scrapedMap)),
      if (seed != null) localFeedSourceIdProvider.overrideWith((ref) => seed),
    ],
    child: const MaterialApp(
      home: Scaffold(body: LibrarySelector(scope: LibraryScope.feed)),
    ),
  );
}

LocalVideoItem _item(String id, {String? sourceId, String? mediaType}) =>
    LocalVideoItem(
      id: id,
      name: id,
      path: '/$id.mp4',
      sizeBytes: 0,
      duration: Duration.zero,
      width: 0,
      height: 0,
      mimeType: 'video/mp4',
      modifiedAt: DateTime(2024),
      isAppDirFile: true,
      sourceId: sourceId ?? 'local_default',
      mediaType: mediaType,
    );

IconData _iconOf(WidgetTester tester, TvFocusable focus) {
  final icon = tester.widget<Icon>(
    find.descendant(of: find.byWidget(focus), matching: find.byType(Icon)).first,
  );
  return icon.icon!;
}

/// 点确认按钮并等待弹层关闭。
Future<void> _confirm(WidgetTester tester) async {
  final confirm = find.widgetWithText(FilledButton, '确认');
  await tester.tap(confirm, warnIfMissed: false);
  await tester.pumpAndSettle();
}

bool _confirmEnabled(WidgetTester tester) {
  final button = tester.widget<FilledButton>(
    find.widgetWithText(FilledButton, '确认'),
  );
  return button.onPressed != null;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => SharedPreferences.setMockInitialValues({}));

  const folderSource = FileSource(
    id: 'folder-kids',
    type: FileSourceType.localDir,
    name: '小朋友不要看',
  );

  testWidgets('选文件夹源后确认可用，确认写入该源 id', (tester) async {
    await tester.pumpWidget(_harness(const [folderSource]));
    await tester.pump();

    final container =
        ProviderScope.containerOf(tester.element(find.byType(LibrarySelector)));
    expect(container.read(localFeedSourceIdProvider), isNull);

    final focuses =
        tester.widgetList<TvFocusable>(find.byType(TvFocusable)).toList();
    final folder = focuses.firstWhere(
        (f) => f.onTap != null && _iconOf(tester, f) == Icons.folder);
    await tester.ensureVisible(find.text('小朋友不要看'));
    folder.onTap!();
    await tester.pump();

    // 确认前仍是临时态：provider 未写入
    expect(container.read(localFeedSourceIdProvider), isNull);
    expect(_confirmEnabled(tester), isTrue,
        reason: '已选本地源后确认按钮应可点');

    await _confirm(tester);

    expect(container.read(localFeedSourceIdProvider), 'folder-kids',
        reason: '确认后应把文件夹源 id 写入本地流选择 provider');
    expect(find.byType(LibrarySelector), findsNothing);
  });

  testWidgets('选「全部本地视频」后确认写入空字符串', (tester) async {
    await tester.pumpWidget(_harness(const [folderSource]));
    await tester.pump();

    final container =
        ProviderScope.containerOf(tester.element(find.byType(LibrarySelector)));

    final focuses =
        tester.widgetList<TvFocusable>(find.byType(TvFocusable)).toList();
    final allLocal = focuses.firstWhere(
        (f) => f.onTap != null && _iconOf(tester, f) == Icons.smartphone);
    await tester.ensureVisible(find.text('全部本地视频'));
    allLocal.onTap!();
    await tester.pump();

    expect(_confirmEnabled(tester), isTrue);

    await _confirm(tester);

    expect(container.read(localFeedSourceIdProvider), '',
        reason: '全部本地视频确认后写入空字符串（区别于 null 的未选本地源）');
  });

  testWidgets('未选任何项时确认按钮禁用', (tester) async {
    await tester.pumpWidget(_harness(const []));
    await tester.pump();

    expect(_confirmEnabled(tester), isFalse,
        reason: '未选收藏夹/服务器库/本地源时确认按钮应禁用');
  });

  testWidgets('回显：预置本地源打开弹层确认可用，且选择不被清掉', (tester) async {
    final seed = LocalFeedSourceIdNotifier();
    await seed.set('folder-kids');
    await tester.pumpWidget(_harness(const [folderSource], seed: seed));
    await tester.pump();

    final container =
        ProviderScope.containerOf(tester.element(find.byType(LibrarySelector)));
    expect(container.read(localFeedSourceIdProvider), 'folder-kids');
    expect(_confirmEnabled(tester), isTrue,
        reason: '回显已选本地源时确认按钮应可点');
  });

  testWidgets('计数放行短视频与已刮削，排除其余未刮削', (tester) async {
    // a：短视频（不刮削，首帧兜底）→ 计入；b：已刮削 → 计入；c：未刮削非短视频 → 排除
    final items = [
      _item('a-short', sourceId: 'folder-kids', mediaType: 'short'),
      _item('b-scraped', sourceId: 'folder-kids'),
      _item('c-unscraped', sourceId: 'folder-kids'),
    ];
    const scrapedMap = {
      'b-scraped': ScrapedMedia(tmdbId: 1, type: 'movie', title: 'b', scrapedAt: 0),
    };
    await tester.pumpWidget(_harness(const [folderSource],
        items: items, scrapedMap: scrapedMap));
    await tester.pump();

    // 全部本地视频与文件夹源：a + b = 2；未刮削非短视频 c 不计入
    expect(find.text('2 个视频'), findsNWidgets(2));
    expect(find.text('1 个视频'), findsNothing);
  });
}
