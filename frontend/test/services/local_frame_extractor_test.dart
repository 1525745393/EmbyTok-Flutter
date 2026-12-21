// 本地视频首帧抽取守卫与兜底回归测试
//
// 不触达真实播放器/媒体引擎（测试环境无原生 media_kit）：
// - 系统相册资产（assetId 非空）、远程源、空路径、文件缺失一律返回 null；
// - 无海报、无 assetId 的本地条目在列表渲染时回退兜底图标，不崩溃。
library;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:embytok_flutter/models/local_video_item.dart';
import 'package:embytok_flutter/services/local_frame_extractor.dart';
import 'package:embytok_flutter/widgets/local/local_video_thumbnail.dart';

LocalVideoItem _item({
  String? assetId,
  String? networkUrl,
  String path = '/sdcard/nonexistent/短视频.mp4',
}) =>
    LocalVideoItem(
      id: 'localdir:$path',
      name: '短视频',
      path: path,
      sizeBytes: 1024,
      duration: const Duration(seconds: 10),
      width: 0,
      height: 0,
      mimeType: 'video/mp4',
      modifiedAt: DateTime(2026),
      isAppDirFile: false,
      assetId: assetId,
      networkUrl: networkUrl,
    );

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('抽取守卫：不满足条件直接返回 null', () {
    test('系统相册资产（assetId 非空）不走首帧抽取', () async {
      final result = await LocalFrameExtractor.snapshot(_item(assetId: 'asset-1'));
      expect(result, isNull);
    });

    test('远程源（networkUrl 非空）不走首帧抽取', () async {
      final result = await LocalFrameExtractor.snapshot(
          _item(networkUrl: 'https://example.com/v.mp4'));
      expect(result, isNull);
    });

    test('空路径不走首帧抽取', () async {
      final result = await LocalFrameExtractor.snapshot(_item(path: ''));
      expect(result, isNull);
    });

    test('本地文件不存在时返回 null，不抛错', () async {
      final result = await LocalFrameExtractor.snapshot(_item());
      expect(result, isNull);
    });
  });

  group('缓存清理：remove/clearAll 不抛异常（P3-10）', () {
    test('remove 指定条目缓存，重复调用不抛错', () async {
      await LocalFrameExtractor.remove('localdir:/sdcard/Movies/短视频.mp4');
      await LocalFrameExtractor.remove('localdir:/sdcard/Movies/短视频.mp4');
    });

    test('clearAll 清空全部缓存，重复调用不抛错', () async {
      await LocalFrameExtractor.clearAll();
      await LocalFrameExtractor.clearAll();
    });
  });

  testWidgets('无海报本地条目渲染兜底图标，不崩溃', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 88,
            height: 118,
            child: LocalVideoThumbnail(item: _item()),
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.byIcon(Icons.movie), findsOneWidget);
  });
}
