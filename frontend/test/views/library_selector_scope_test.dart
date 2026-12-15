/// 媒体库选择器作用域与禁用源回归测试
///
/// 固定本轮三处行为：
/// 1. 推荐作用域（LibraryScope.recommend）不渲染「本地媒体库」分区：本地源选择
///    只服务视频流，推荐链路只读 recommendLibraryIdsProvider，在推荐弹层写
///    localFeedSourceIdProvider 是死选项。
/// 2. 禁用源（enabled=false）卡片不可点：不再把禁用源 id 写进 provider，
///    避免 feed 进入空目录。
/// 3. 无可见服务器库时「全选」按钮禁用（空转只会清空本地选择）。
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

/// 固定文件源列表，绕过 _load() 读盘
class _FixedFileSourcesNotifier extends FileSourcesNotifier {
  _FixedFileSourcesNotifier(this._sources);
  final List<FileSource> _sources;

  @override
  List<FileSource> get state => _sources;
}

/// 固定空本地视频，避免 initState 触盘扫库
class _FakeLocalVideoNotifier extends LocalVideoNotifier {
  _FakeLocalVideoNotifier(super.ref) {
    state = const LocalVideoState();
  }
}

Widget _harness(LibraryScope scope, List<FileSource> sources) {
  return ProviderScope(
    overrides: [
      libraryListProvider.overrideWith((ref) async => const <Library>[]),
      fileSourcesProvider
          .overrideWith((ref) => _FixedFileSourcesNotifier(sources)),
      localVideoProvider.overrideWith((ref) => _FakeLocalVideoNotifier(ref)),
    ],
    child: MaterialApp(
      home: Scaffold(
        body: LibrarySelector(scope: scope),
      ),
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

  const disabledSource = FileSource(
    id: 'src-off',
    type: FileSourceType.localDir,
    name: '手机媒体库',
    enabled: false,
  );

  testWidgets('推荐作用域隐藏本地分区，仅显示服务器媒体库', (tester) async {
    await tester.pumpWidget(_harness(LibraryScope.recommend, const [disabledSource]));
    await tester.pump();

    // 本地分区标题与本地卡片都不应出现
    expect(find.text('本地媒体库'), findsNothing);
    expect(find.text('全部本地视频'), findsNothing);
    expect(find.text('手机媒体库'), findsNothing);
    // 服务器分区保留
    expect(find.text('服务器媒体库'), findsOneWidget);
    expect(find.text('（未连接 Emby 服务器，无服务器媒体库）'), findsOneWidget);

    // 无可见服务器库：全选按钮禁用
    final selectAll = tester.widget<TextButton>(
      find.widgetWithText(TextButton, '全选'),
    );
    expect(selectAll.onPressed, isNull);
  });

  testWidgets('视频流作用域保留本地分区，禁用源卡片不可点', (tester) async {
    await tester.pumpWidget(_harness(LibraryScope.feed, const [disabledSource]));
    await tester.pump();

    expect(find.text('本地媒体库'), findsOneWidget);
    expect(find.text('全部本地视频'), findsOneWidget);
    expect(find.text('手机媒体库'), findsOneWidget);

    final focuses =
        tester.widgetList<TvFocusable>(find.byType(TvFocusable)).toList();

    // 禁用源（folder_off 图标）onTap 为空
    final disabled =
        focuses.firstWhere((f) => _iconOf(tester, f) == Icons.folder_off);
    expect(disabled.onTap, isNull);

    // 「全部本地视频」卡片仍可点
    final allLocal =
        focuses.firstWhere((f) => _iconOf(tester, f) == Icons.smartphone);
    expect(allLocal.onTap, isNotNull);
  });
}
