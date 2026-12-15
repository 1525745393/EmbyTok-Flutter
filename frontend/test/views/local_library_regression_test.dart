/// 本地媒体库本轮修复回归测试
///
/// 覆盖：
/// 1. 扫描扩展名集合两类源共用（旧格式 rmvb/rm/mpg/mpeg/asf 收录，字幕/图片排除）
/// 2. 扫描失败错误状态外露：本地视频页顶部展示失败原因与重试入口
/// 3. 禁用文件源卡片灰显且不可点（onTap 为空）
library;

import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:photo_manager/photo_manager.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:embytok_flutter/models/file_source.dart';
import 'package:embytok_flutter/models/local_video_item.dart';
import 'package:embytok_flutter/providers/local_video_provider.dart';
import 'package:embytok_flutter/views/local/local_video_view.dart';

class _FakeLocalVideoNotifier extends LocalVideoNotifier {
  _FakeLocalVideoNotifier(super.ref, List<LocalVideoItem> items, {String? error}) {
    state = LocalVideoState(
      items: items,
      permission: PermissionState.authorized,
      error: error,
    );
  }
}

LocalVideoItem _item(String id, String name, {String sourceId = 'local_default'}) =>
    LocalVideoItem(
      id: id,
      name: name,
      path: '/sdcard/Movies/$name.mp4',
      sizeBytes: 1024,
      duration: const Duration(minutes: 1),
      width: 1920,
      height: 1080,
      mimeType: 'video/mp4',
      modifiedAt: DateTime(2026),
      isAppDirFile: false,
      sourceId: sourceId,
    );

void _mockSecureStorage() {
  TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
      .setMockMethodCallHandler(
    const MethodChannel('plugins.it_nomads.com/flutter_secure_storage'),
    (call) async => null,
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('扫描扩展名集合', () {
    test('旧格式视频扩展名被收录，字幕/图片被排除', () {
      expect(kLocalVideoExts.contains('.rmvb'), isTrue);
      expect(kLocalVideoExts.contains('.rm'), isTrue);
      expect(kLocalVideoExts.contains('.mpg'), isTrue);
      expect(kLocalVideoExts.contains('.mpeg'), isTrue);
      expect(kLocalVideoExts.contains('.asf'), isTrue);
      expect(kLocalVideoExts.contains('.srt'), isFalse);
      expect(kLocalVideoExts.contains('.jpg'), isFalse);
    });
  });

  group('状态筛选', () {
    test('recentItems 只保留仍在 items 中的最近播放项', () {
      final items = [_item('a', 'A'), _item('b', 'B')];
      final state = LocalVideoState(items: items, recentHashes: ['a', 'gone']);
      expect(state.recentItems.map((e) => e.id), ['a']);
    });

    test('关键词按名称过滤', () {
      final state = LocalVideoState(
        items: [_item('a', '电影A'), _item('b', '剧集B')],
        keyword: '电影',
      );
      expect(state.filtered.map((e) => e.id), ['a']);
    });
  });

  testWidgets('扫描失败：顶部外露错误原因并提供重试入口', (tester) async {
    SharedPreferences.setMockInitialValues({});
    _mockSecureStorage();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          localVideoProvider.overrideWith(
            (ref) => _FakeLocalVideoNotifier(ref, [], error: '扫描本地视频失败，请重试'),
          ),
        ],
        child: const MaterialApp(home: LocalVideoView()),
      ),
    );
    await tester.pump();

    expect(find.text('扫描本地视频失败，请重试'), findsOneWidget);
    expect(find.text('重试'), findsOneWidget);
  });

  testWidgets('禁用文件源卡片灰显且不可点', (tester) async {
    const disabled = FileSource(
      id: 'disabled_dir',
      type: FileSourceType.localDir,
      name: '已停用文件夹',
      enabled: false,
    );
    SharedPreferences.setMockInitialValues({
      'file_sources_v1': json.encode([disabled.toJson()]),
    });
    _mockSecureStorage();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          localVideoProvider.overrideWith(
            (ref) => _FakeLocalVideoNotifier(ref, [_item('a', 'A')]),
          ),
        ],
        child: const MaterialApp(home: LocalVideoView()),
      ),
    );
    await tester.pump();

    expect(find.text('已停用文件夹'), findsOneWidget);
    final card = find
        .ancestor(of: find.text('已停用文件夹'), matching: find.byType(GestureDetector))
        .first;
    final detector = tester.widget<GestureDetector>(card);
    expect(detector.onTap, isNull, reason: '禁用源卡片不可点，避免进入空列表');
  });
}
