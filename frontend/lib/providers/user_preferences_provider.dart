/// 用户偏好设置 Provider：主题模式、默认倍速、默认字幕语言等
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';

import '../utils/app_preferences.dart';

// ---------------- 默认播放倍速 ----------------

/// 默认播放倍速：0.25 - 3.0 之间
class DefaultPlaybackRateNotifier extends StateNotifier<double> {
  DefaultPlaybackRateNotifier() : super(1.0) {
    _load();
  }

  Future<void> _load() async {
    final prefs = await const AppPreferencesService().load();
    state = prefs.defaultPlaybackRate;
  }

  Future<void> set(double rate) async {
    if (rate >= 0.25 && rate <= 3.0) {
      state = rate;
      await const AppPreferencesService().setDefaultPlaybackRate(rate);
    }
  }
}

/// 顶层默认播放倍速 Provider
final defaultPlaybackRateProvider =
    StateNotifierProvider<DefaultPlaybackRateNotifier, double>(
        (ref) => DefaultPlaybackRateNotifier());

// ---------------- 默认字幕语言 ----------------
// 字幕语言/字号已并入 subtitleSettingsProvider 单轨（subtitle_settings_provider.dart），
// 此处不再保留独立 Notifier，避免双写不一致。

// ---------------- 字幕大小 ----------------

// ---------------- 缓存大小 ----------------

/// 缓存大小（字节）：仅用于 UI 展示当前缓存状态
class CacheSizeNotifier extends StateNotifier<int> {
  CacheSizeNotifier() : super(0);

  void set(int bytes) => state = bytes;

  /// 真正清空磁盘上的图片/文件缓存，并把 UI 计数归零
  Future<void> clear() async {
    try {
      await DefaultCacheManager().emptyCache();
    } catch (_) {
      // 忽略单个缓存目录清理失败
    }
    state = 0;
  }
}

/// 顶层缓存大小 Provider
final cacheSizeProvider =
    StateNotifierProvider<CacheSizeNotifier, int>((ref) => CacheSizeNotifier());
