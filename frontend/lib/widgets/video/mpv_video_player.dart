// MPV 播放器（多播放器 PRD 第三阶段）
//
// 基于 media_kit (libmpv)，支持 HDR/杜比 Vision、ASS 字幕、全格式硬解/软解。
// 作为 EXO (video_player) 之外的备选引擎，在设置页选择 MPV 后使用。

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:media_kit/media_kit.dart';
import 'package:media_kit_video/media_kit_video.dart';

import '../../providers/player_engine_provider.dart';
import '../../utils/logger.dart';

/// MPV 视频播放器 Widget
///
/// 与 [VideoPlayerWidget] 接口对齐，内部使用 libmpv 渲染。
/// 接收 Emby 播放 URL，自动处理初始化、播放、暂停、seek、销毁。
class MpvVideoPlayer extends StatefulWidget {
  const MpvVideoPlayer({
    super.key,
    required this.url,
    this.httpHeaders,
    this.autoPlay = true,
    this.muted = false,
    this.isCurrentPage = true,
    this.startPosition = Duration.zero,
    this.hwDec = MpvHwDec.auto,
    this.cacheSizeMb = 16,
    this.forceAssStyle = false,
    this.fit = BoxFit.contain,
    this.externalSubtitlePaths = const [],
    this.onPlayerReady,
    this.onPositionChanged,
    this.onPlaybackEnded,
    this.onError,
  });

  /// Emby 视频流 URL
  final String url;

  /// HTTP 请求头（含 X-Emby-Token）
  final Map<String, String>? httpHeaders;

  /// 自动播放
  final bool autoPlay;

  /// 静音（非当前页时静音）
  final bool muted;

  /// 是否为当前可见页（PageView 滑动时自动暂停/恢复）
  final bool isCurrentPage;

  /// 起始位置（续播）
  final Duration startPosition;

  /// MPV 解码方式（自动/硬解/软解）
  final MpvHwDec hwDec;

  /// 网络缓存大小（MB）
  final int cacheSizeMb;

  /// 强制覆盖 ASS 字幕字体样式
  final bool forceAssStyle;

  /// 画面缩放模式
  final BoxFit fit;

  /// 外挂字幕文件路径列表（本地模式 P3）
  final List<String> externalSubtitlePaths;

  /// 播放器初始化完成回调
  final void Function(Player player)? onPlayerReady;

  /// 播放位置变化回调（每秒）
  final void Function(Duration position)? onPositionChanged;

  /// 播放结束回调
  final VoidCallback? onPlaybackEnded;

  /// 错误回调
  final void Function(String message)? onError;

  @override
  State<MpvVideoPlayer> createState() => MpvVideoPlayerState();
}

/// MPV 播放器公开 State，供 VideoPlayerWidget 通过 GlobalKey 统一控制
class MpvVideoPlayerState extends State<MpvVideoPlayer> {
  Player? _player;
  VideoController? _controller;
  bool _initialized = false;
  bool _hasError = false;
  StreamSubscription<Duration>? _positionSub;
  StreamSubscription<bool>? _completeSub;

  /// 重建令牌：url 变化（音轨切换/换集）触发重建时递增，
  /// `_init` 内每个 await 后校验，避免并发重建互相覆盖或泄漏旧播放器
  int _reinitToken = 0;

  @override
  void initState() {
    super.initState();
    _init();
  }

  /// 外部调用：暂停播放
  void pause() => _player?.pause();

  /// 外部调用：恢复播放
  void play() => _player?.play();

  /// media_kit `Player.setVolume` 音量范围为 0~100（默认 100），
  /// 而本 App 统一句柄（VideoPlayerWidget.setVolume）与 EXO/VLC 一样使用 0.0~1.0。
  /// 此前直接把 1.0 透传给 media_kit，等价于 1% 音量——未静音时声音几乎听不见，
  /// 音量滑块也永远拉不满。统一在此做 0~1 → 0~100 换算（VlcVideoPlayerState 同样换算）。
  static double toMpvVolume(double normalized) =>
      (normalized.clamp(0.0, 1.0) * 100.0);

  /// 外部调用：设置静音
  void setMuted(bool muted) =>
      _player?.setVolume(muted ? 0.0 : 100.0);

  /// 外部调用：设置音量（0.0 ~ 1.0，内部换算为 media_kit 的 0~100）
  void setVolume(double value) {
    try {
      _player?.setVolume(toMpvVolume(value));
    } catch (e) {
      AppLogger.debug('MPV setVolume 失败', data: {'error': e.toString()});
    }
  }

  /// 外部调用：获取当前播放位置
  Duration get position => _player?.state.position ?? Duration.zero;

  /// 外部调用：获取视频总时长
  Duration get duration => _player?.state.duration ?? Duration.zero;

  /// 外部调用：是否正在播放
  bool get isPlaying => _player?.state.playing ?? false;

  /// 外部调用：设置播放速度
  void setRate(double rate) {
    try {
      _player?.setRate(rate);
    } catch (e) {
      AppLogger.debug('MPV setRate 失败', data: {'error': e.toString()});
    }
  }

  /// 外部调用：跳转
  void seekTo(Duration position) {
    try {
      _player?.seek(position);
    } catch (e) {
      AppLogger.debug('MPV seek 失败', data: {'error': e.toString()});
    }
  }

  Future<void> _init({Duration? startPosition, int token = 0}) async {
    try {
      // 创建 MPV 播放器，应用用户配置的缓冲大小
      // 字幕使用 media_kit 默认的 Flutter Widget 渲染；
      // 若启用 libass=true，Android 必须额外配置 libassAndroidFont 字体文件，否则字幕崩溃
      final player = Player(
        configuration: PlayerConfiguration(
          bufferSize: widget.cacheSizeMb * 1024 * 1024,
          logLevel: MPVLogLevel.warn,
          title: 'EmbyTok',
        ),
      );
      final controller = VideoController(player);

      // 打开视频流
      await player.open(
        Media(
          widget.url,
          httpHeaders: widget.httpHeaders,
        ),
        play: widget.autoPlay,
      );
      // 重建令牌校验：url 变化（音轨切换/换集）触发的重建已接管时，
      // 丢弃本次局部创建的播放器，避免泄漏与并发覆盖
      if (!mounted || token != _reinitToken) {
        player.dispose();
        return;
      }
      _player = player;
      _controller = controller;

      // 设置起始位置（重建时 seek 回切换前位置）
      final start = startPosition ?? widget.startPosition;
      if (start > Duration.zero) {
        await player.seek(start);
        if (!mounted || token != _reinitToken) {
          player.dispose();
          return;
        }
      }

      // 静音（media_kit 音量范围 0~100，见 toMpvVolume）
      await player.setVolume(widget.muted ? 0.0 : 100.0);
      if (!mounted || token != _reinitToken) {
        player.dispose();
        return;
      }

      // 加载外挂字幕（本地模式 P3）：media_kit 用 setSubtitleTrack(uri) 加载
      for (final subPath in widget.externalSubtitlePaths) {
        try {
          await player.setSubtitleTrack(SubtitleTrack.uri(subPath));
          // 只加载第一个外挂字幕，避免覆盖前一个
          break;
        } catch (e) {
          AppLogger.debug('MPV 加载外挂字幕失败',
              data: {'path': subPath, 'error': e.toString()});
        }
      }
      if (!mounted || token != _reinitToken) {
        player.dispose();
        return;
      }

      // 监听播放结束
      _completeSub = player.stream.completed.listen((completed) {
        if (completed && mounted) {
          widget.onPlaybackEnded?.call();
        }
      });

      // 监听位置变化（每 1 秒回调一次，保证进度条流畅）
      Duration lastCallback = Duration.zero;
      _positionSub = player.stream.position.listen((pos) {
        if (pos - lastCallback > const Duration(seconds: 1)) {
          lastCallback = pos;
          widget.onPositionChanged?.call(pos);
        }
      });

      if (mounted) {
        setState(() => _initialized = true);
        widget.onPlayerReady?.call(player);
      }
      AppLogger.info('MPV 播放器初始化成功', data: {'url': widget.url});
    } catch (e) {
      // 令牌失效后的 catch（如旧播放器已被更新重建 dispose）不触发错误 UI，
      // 避免并发重建误报失败
      if (token == _reinitToken && mounted) {
        AppLogger.error('MPV 播放器初始化失败', error: e);
        setState(() => _hasError = true);
        widget.onError?.call(e.toString());
      }
    }
  }

  /// 播放内容变化（url 变化：音轨切换/换集/服务器地址变化）时重建播放器：
  /// 记录当前播放位置 → 释放旧资源 → 用新 url 重新初始化 → seek 回原位置。
  /// 音轨切换链路：VideoPlayerWidget 监听 selectedAudioStreamIndexProvider
  /// 变化 → rebuild 传入带 AudioStreamIndex 的新 url → 此处 didUpdateWidget 重建。
  Future<void> _reinitForNewUrl() async {
    final token = ++_reinitToken;
    final pos = _player?.state.position ?? Duration.zero;
    _positionSub?.cancel();
    _completeSub?.cancel();
    _positionSub = null;
    _completeSub = null;
    _player?.dispose();
    _player = null;
    _controller = null;
    _initialized = false;
    _hasError = false;
    if (!mounted) return;
    setState(() {});
    await _init(startPosition: pos, token: token);
  }

  @override
  void didUpdateWidget(MpvVideoPlayer oldWidget) {
    super.didUpdateWidget(oldWidget);
    // url 变化（音轨切换/换集）：底层 libmpv 仍持有旧流，必须重建播放器，
    // 否则音轨切换完全无效（修复前 didUpdateWidget 只处理 isCurrentPage/muted）
    if (oldWidget.url != widget.url) {
      _reinitForNewUrl();
      return;
    }
    if (_player == null) return;
    // PageView 滑动：非当前页暂停+静音，当前页恢复
    if (oldWidget.isCurrentPage != widget.isCurrentPage) {
      if (widget.isCurrentPage) {
        _player!.play();
        // media_kit 音量范围 0~100，见 toMpvVolume
        _player!.setVolume(widget.muted ? 0.0 : 100.0);
      } else {
        _player!.pause();
        _player!.setVolume(0.0);
      }
    } else if (oldWidget.muted != widget.muted) {
      _player!.setVolume(widget.muted ? 0.0 : 100.0);
    }
  }

  @override
  void dispose() {
    _positionSub?.cancel();
    _completeSub?.cancel();
    _player?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_hasError) {
      return Container(
        color: Colors.black,
        child: const Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.error_outline, color: Colors.white54, size: 48),
              SizedBox(height: 8),
              Text(
                'MPV 播放器加载失败',
                style: TextStyle(color: Colors.white54, fontSize: 12),
              ),
            ],
          ),
        ),
      );
    }
    if (!_initialized || _controller == null) {
      return Container(
        color: Colors.black,
        child: const Center(child: CircularProgressIndicator()),
      );
    }
    return Video(
      controller: _controller!,
      fit: widget.fit,
      alignment: Alignment.center,
    );
  }
}
