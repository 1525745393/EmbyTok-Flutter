/// 歌手元数据编辑器回归测试
///
/// 背景（第十一轮审查）：
/// 保存会把结果写成「手动修正 + 永不过期」（见 ArtistMetadata.isCacheReusable），
/// 若用户什么都没改就点保存，等于把自动抓取的数据永久冻结，之后再也刷不到
/// 新头像/简介。本文件固定「无改动不落库、直接关闭」的行为。
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:embytok_flutter/models/artist_metadata.dart';
import 'package:embytok_flutter/providers/artist_metadata_provider.dart';
import 'package:embytok_flutter/services/artist_metadata_service.dart';
import 'package:embytok_flutter/views/music/artist_metadata_editor.dart';

/// 只记录 update 调用的假服务（不读写缓存、不联网）
class _RecordingMetadataService extends ArtistMetadataService {
  _RecordingMetadataService({required this.current});

  final ArtistMetadata current;
  int updateCalls = 0;

  @override
  Future<ArtistMetadata> getArtistMetadata(
    String artistName, {
    bool forceRefresh = false,
    String lang = 'zh',
  }) async {
    return current;
  }

  @override
  Future<ArtistMetadata> updateArtistMetadata({
    required String artistName,
    String? imageUrl,
    String? bioSummary,
    String? bioContent,
  }) async {
    updateCalls++;
    return ArtistMetadata(
      name: artistName,
      imageUrl: imageUrl ?? current.imageUrl,
      bioSummary: bioSummary ?? current.bioSummary,
      bioContent: bioContent ?? current.bioContent,
      source: ArtistMetadataSource.manual,
      isManualOverride: true,
      cachedAt: DateTime.now(),
    );
  }
}

void main() {
  final current = ArtistMetadata(
    name: '王菲',
    bioSummary: '原有摘要',
    bioContent: '原有全文',
    source: ArtistMetadataSource.lastFm,
    cachedAt: DateTime.now(),
  );

  Future<_RecordingMetadataService> pumpEditor(
    WidgetTester tester, {
    ArtistMetadata? metadata,
  }) async {
    final fake = _RecordingMetadataService(current: metadata ?? current);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          artistMetadataServiceProvider.overrideWithValue(fake),
        ],
        child: MaterialApp(
          home: Builder(
            builder: (context) => Scaffold(
              body: Center(
                child: ElevatedButton(
                  onPressed: () => showModalBottomSheet<ArtistMetadata>(
                    context: context,
                    isScrollControlled: true,
                    builder: (_) => ArtistMetadataEditor(
                      artistName: '王菲',
                      currentMetadata: metadata ?? current,
                    ),
                  ),
                  child: const Text('打开编辑器'),
                ),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('打开编辑器'));
    await tester.pumpAndSettle();
    expect(find.text('编辑歌手信息'), findsOneWidget);
    return fake;
  }

  group('ArtistMetadataEditor 保存', () {
    testWidgets('没有任何改动时点保存不落库，直接关闭', (tester) async {
      final fake = await pumpEditor(tester);

      await tester.tap(find.widgetWithText(FilledButton, '保存'));
      await tester.pumpAndSettle();

      expect(fake.updateCalls, 0, reason: '无改动不应写入手动修正标记');
      expect(find.text('编辑歌手信息'), findsNothing, reason: '应直接关闭弹层');
    });

    testWidgets('改动简介摘要后会落库', (tester) async {
      final fake = await pumpEditor(tester);

      await tester.enterText(
        find.widgetWithText(TextField, '原有摘要'),
        '改过的摘要',
      );
      await tester.tap(find.widgetWithText(FilledButton, '保存'));
      await tester.pumpAndSettle();

      expect(fake.updateCalls, 1);
      expect(find.text('编辑歌手信息'), findsNothing);
    });

    testWidgets('只改头像 URL 也会落库', (tester) async {
      final fake = await pumpEditor(tester);

      await tester.enterText(
        find.widgetWithText(TextField, '输入图片 URL，留空表示不修改'),
        'https://example.com/new.jpg',
      );
      await tester.tap(find.widgetWithText(FilledButton, '保存'));
      await tester.pumpAndSettle();

      expect(fake.updateCalls, 1);
    });
  });
}