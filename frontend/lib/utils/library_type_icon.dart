import 'package:flutter/material.dart';

/// 媒体库类型 → 图标（视频侧浏览主视图与媒体库选择器共用）。
///
/// 先按 Emby 库类型精确匹配，未命中再按子串 contains 兜底；
/// [fallback] 用于类型完全无法识别时的兜底图标。
IconData libraryTypeIcon(String? type, {IconData fallback = Icons.folder}) {
  switch ((type ?? '').toLowerCase()) {
    case 'movies':
    case 'movie':
      return Icons.movie;
    case 'tvshows':
      return Icons.tv;
    case 'music':
      return Icons.music_note;
    case 'musicvideos':
      return Icons.music_video;
    case 'boxsets':
      return Icons.collections;
    case 'playlists':
      return Icons.playlist_play;
    default:
      if (type != null && type.contains('movie')) return Icons.movie_outlined;
      if (type != null && type.contains('tv')) return Icons.tv_outlined;
      if (type != null && type.contains('music')) {
        return Icons.library_music_outlined;
      }
      return fallback;
  }
}
