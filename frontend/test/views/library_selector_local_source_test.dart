/// 主视频流选择弹层：本地源选择写入回归测试
///
/// 固定写入侧行为：点击「全部本地视频」/ 文件夹源卡片后，
/// localFeedSourceIdProvider 必须更新为对应值（'' 全部本地，非空为该文件源）。
/// 计数口径（只计已刮削条目）与主 feed 本地流共用同一过滤条件，由既有本地流回归保护。
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:embytok_flutter/models/file_source.dart';
import 'package:embytok_flutter/models/library.dart';
import 'package:embytok_flutter/providers/file_sources_provider.dart';
import 'package:embytok_flutter/providers/library_provider.dart';
import 'package:embytok_flutter/providers/local_video_provider.dart';
import 'package:embytok_flutter/widgets/library_selector.dart';
import 'package:embytok_flutter/widgets/tv_focusable.dart';

class _FixedFileSourcesNotifier extends FileSourcesNotifier {
  _FixedFileSourcesNotifier(this._sources);
  final List<FileSource> _sources;

  @override
  List<FileSource> get state => _sources;
}

class _FakeLocalVideoNotifier extends LocalVideoNotifier {
  _FakeLocalVideoNotifier(super.ref) {
    state = const LocalVideoState();
  }
}

Widget _harness(List<FileSource> sources) {
  return ProviderScope(
    overrides: [
      libraryListProvider.overrideWith((ref) async => const <Library>[]),
      fileSourcesProvider
          .overrideWith((ref) => _FixedFileSourcesNotifier(sources)),
      localVideoProvider.overrideWith((ref) => _FakeLocalVideoNotifier(ref)),
    ],
    child: const MaterialApp(
      home: Scaffold(body: LibrarySelector(scope: LibraryScope.feed)),
    ),
  );
}

IconData _iconOf(WidgetTester tester, TvFocusable focus) {
  final icon = tester.widget<Icon>(
    find.descendant(of: find.byWidget(focus), matching: find.byType(Icon)).first,
  );
  return icon.icon!;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => SharedPreferences.setMockInitialValues({}));

  const folderSource = FileSource(
    id: 'folder-kids',
    type: FileSourceType.localDir,
    name: '小朋友不要看',
  );

  testWidgets('点击文件夹源卡片：localFeedSourceIdProvider 写入该源 id',
      (tester) async {
    await tester.pumpWidget(_harness(const [folderSource]));
    await tester.pump();

    final container =
        ProviderScope.containerOf(tester.element(find.byType(LibrarySelector)));

    expect(container.read(localFeedSourceIdProvider), isNull);

    final focuses =
        tester.widgetList<TvFocusable>(find.byType(TvFocusable)).toList();
    final folder = focuses.firstWhere(
        (f) => f.onTap != null && _iconOf(tester, f) == Icons.folder);

    folder.onTap!();
    await tester.pump();

    expect(container.read(localFeedSourceIdProvider), 'folder-kids',
        reason: '点击文件夹源后应把源 id 写入本地流选择 provider');
  });

  testWidgets('点击「全部本地视频」卡片：provider 写入空字符串',
      (tester) async {
    await tester.pumpWidget(_harness(const [folderSource]));
    await tester.pump();

    final container =
        ProviderScope.containerOf(tester.element(find.byType(LibrarySelector)));

    final focuses =
        tester.widgetList<TvFocusable>(find.byType(TvFocusable)).toList();
    final allLocal = focuses.firstWhere(
        (f) => f.onTap != null && _iconOf(tester, f) == Icons.smartphone);

    allLocal.onTap!();
    await tester.pump();

    expect(container.read(localFeedSourceIdProvider), '',
        reason: '全部本地视频应写入空字符串（区别于 null 的未选本地源）');
  });
}
