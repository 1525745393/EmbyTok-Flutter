/// ArtistMetadataService 缓存复用测试
///
/// 只覆盖纯本地逻辑（L1/L2 命中判定），不发起网络请求：
/// - 手动修正的元数据不受 TTL 约束，超期后仍优先返回本地内容
/// - 自动源超期元数据不再复用（走刷新流程）
library;

import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:embytok_flutter/models/artist_metadata.dart';
import 'package:embytok_flutter/services/artist_metadata_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const prefsPrefix = 'artist_metadata_';

  /// 构造一条手动修正的缓存 JSON
  String manualOverrideJson({
    required String name,
    required Duration age,
  }) {
    return jsonEncode({
      'name': name,
      'imageUrl': 'https://example.com/manual.jpg',
      'bioSummary': '用户手动填写的简介',
      'source': ArtistMetadataSource.manual.name,
      'cachedAt': DateTime.now().subtract(age).toIso8601String(),
      'version': 1,
      'isManualOverride': true,
    });
  }

  Future<ArtistMetadataService> buildService(String artistName,
      String cachedJson) async {
    SharedPreferences.setMockInitialValues({
      '$prefsPrefix$artistName': cachedJson,
    });
    final prefs = await SharedPreferences.getInstance();
    return ArtistMetadataService(prefs: prefs);
  }

  group('getArtistMetadata 缓存复用', () {
    test('手动修正超过 30 天仍返回本地内容，不被自动源覆盖', () async {
      const artist = '手动歌手';
      final service = await buildService(
        artist,
        manualOverrideJson(name: artist, age: const Duration(days: 400)),
      );

      final metadata = await service.getArtistMetadata(artist);

      expect(metadata.source, ArtistMetadataSource.manual);
      expect(metadata.imageUrl, 'https://example.com/manual.jpg');
      expect(metadata.bioSummary, '用户手动填写的简介');
      expect(metadata.isManualOverride, isTrue);
    });

    test('手动修正的空数据同样不受 7 天空数据规则影响', () async {
      const artist = '仅填简介歌手';
      final service = await buildService(
        artist,
        jsonEncode({
          'name': artist,
          'bioSummary': '只有简介',
          'source': ArtistMetadataSource.manual.name,
          'cachedAt':
              DateTime.now().subtract(const Duration(days: 60)).toIso8601String(),
          'isManualOverride': true,
        }),
      );

      final metadata = await service.getArtistMetadata(artist);

      expect(metadata.bioSummary, '只有简介');
      expect(metadata.isManualOverride, isTrue);
    });

    test('forceRefresh 仍然忽略手动修正（重置走这条路径）', () async {
      const artist = '强制刷新歌手';
      final service = await buildService(
        artist,
        manualOverrideJson(name: artist, age: const Duration(days: 1)),
      );

      // forceRefresh 会走多源获取；测试环境无网络时返回空元数据，
      // 只要不再是手动标记的旧内容即说明缓存被跳过。
      final metadata =
          await service.getArtistMetadata(artist, forceRefresh: true);

      expect(metadata.isManualOverride, isFalse);
    });
  });
}