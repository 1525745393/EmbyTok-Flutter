// 播放信息 OSD 浮层
//
// 多播放器 PRD 第二轮 P1：实时显示当前引擎、视频编码、分辨率、HDR/杜比格式。
// 通过设置开关控制（默认关闭），在视频流左上角半透明叠加。

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../models/media_item.dart';
import '../../providers/player_engine_provider.dart';
import '../../providers/providers.dart';
import '../../utils/constants.dart';
import '../../utils/safe_insets.dart';

/// 播放信息 OSD 显示开关
///
/// 用户可在设置中切换，便于排查解码问题。
/// batch41-F3：由内存 StateProvider 改为持久化 Notifier（key
/// `playback_info_osd_enabled`），设置后重启不丢。
class PlaybackInfoOsdNotifier extends StateNotifier<bool> {
  PlaybackInfoOsdNotifier() : super(false) {
    _load();
  }

  static const _key = 'playback_info_osd_enabled';

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    state = prefs.getBool(_key) ?? false;
  }

  Future<void> setEnabled(bool value) async {
    state = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_key, value);
  }
}

final playbackInfoOsdProvider =
    StateNotifierProvider<PlaybackInfoOsdNotifier, bool>(
  (ref) => PlaybackInfoOsdNotifier(),
);

/// 播放信息 OSD 浮层
///
/// 半透明黑底白字，叠加在视频左上角，不遮挡主要操作区。
class PlaybackInfoOsd extends ConsumerWidget {
  const PlaybackInfoOsd({
    super.key,
    required this.item,
  });

  /// 当前播放的媒体项
  final MediaItem item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final show = ref.watch(playbackInfoOsdProvider);
    if (!show) return const SizedBox.shrink();

    // 「避开刘海屏」开关关闭时不预留顶部刘海空间，仅保留下方 8px 缓冲
    final topInset =
        ref.watch(notchAvoidanceProvider) ? SafeInsets.topOf(context) : 0.0;

    final engine = ref.watch(
      playerEngineSettingsProvider.select((s) => s.defaultEngine),
    );
    final engineLabel = switch (engine) {
      PlayerEngine.mpv => 'MPV',
      PlayerEngine.exo => 'EXO',
      PlayerEngine.vlc => 'VLC',
      PlayerEngine.external => '外部',
      PlayerEngine.auto => item.isDolbyVision || item.isHdr ? 'MPV(auto)' : 'EXO(auto)',
    };

    final streams = item.primaryMediaSource?.mediaStreams
            .where((s) => s.type == 'Video')
            .toList() ??
        const [];
    final video = streams.isNotEmpty ? streams.first : null;

    final codec = video?.codec?.toUpperCase() ?? '?';
    final width = item.videoWidth ?? 0;
    final height = item.videoHeight ?? 0;
    final res = width > 0 ? '${width}x$height' : '?';
    final hdr = item.isDolbyVision
        ? 'DV'
        : item.isHdr
            ? 'HDR'
            : 'SDR';

    return Positioned(
      // 顶部避让受「避开刘海屏」开关控制
      top: topInset + 8,
      left: 8,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: kSpacingSm, vertical: kSpacingXs),
        decoration: BoxDecoration(
          color: Colors.black54,
          borderRadius: BorderRadius.circular(4),
        ),
        child: Text(
          '$engineLabel · $codec · $res · $hdr',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }
}
