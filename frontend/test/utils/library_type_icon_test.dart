// libraryTypeIcon 单元测试
//
// 验证媒体库类型到图标的映射（浏览主视图与媒体库选择器共用）。

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:embytok_flutter/utils/library_type_icon.dart';

void main() {
  group('libraryTypeIcon', () {
    test('精确类型映射', () {
      expect(libraryTypeIcon('movies'), Icons.movie);
      expect(libraryTypeIcon('movie'), Icons.movie);
      expect(libraryTypeIcon('tvshows'), Icons.tv);
      expect(libraryTypeIcon('music'), Icons.music_note);
      expect(libraryTypeIcon('musicvideos'), Icons.music_video);
      expect(libraryTypeIcon('boxsets'), Icons.collections);
      expect(libraryTypeIcon('playlists'), Icons.playlist_play);
    });

    test('子串 contains 兜底', () {
      expect(libraryTypeIcon('movie_library'), Icons.movie_outlined);
      expect(libraryTypeIcon('tv_library'), Icons.tv_outlined);
      expect(
          libraryTypeIcon('music_library'), Icons.library_music_outlined);
    });

    test('未知类型返回 fallback', () {
      const fallback = Icons.video_library_outlined;
      expect(libraryTypeIcon(null, fallback: fallback), fallback);
      expect(libraryTypeIcon('unknown', fallback: fallback), fallback);
    });
  });
}
