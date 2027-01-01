// 视频控制条：播放/暂停按钮 + 上一集 + 进度条 + 时间 + 倍速 + 字幕
// TikTok 风格半透明控制层，接入 isPlayingProvider 同步播放状态

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:video_player/video_player.dart';

import '../../models/models.dart';
import '../../providers/providers.dart';
import '../../utils/logger.dart';
import 'subtitle_selector.dart';
import '../../utils/constants.dart';
import '../../utils/safe_insets.dart';

// 视频控制条：半透明黑色背景，底部悬浮
class VideoControls extends ConsumerStatefulWidget {
  const VideoControls({
    super.key,
    required this.controller,
    this.handle,
    this.subtitleTracks = const <SubtitleTrack>[],
    this.onPrevEpisode,
    this.playbackRates = const <double>[0.25, 0.5, 0.75, 1.0, 1.25, 1.5, 2.0],
    this.onToggleFullscreen,
    this.isInFullscreen = false,
    this.onSeekStart,
    this.onSeekEnd,
    this.compact = false,
  });
  // batch 29：EXO 引擎下 controller 可用；MPV/VLC 引擎下 controller 为 null 或未初始化，
  // 改由统一控制句柄（handle）驱动播放/暂停/进度/倍速，保证纯净模式控制条三引擎可用。
  final VideoPlayerController? controller;
  final PlayerControlHandle? handle;
  // 字幕轨道列表（从 MediaSource.MediaStreams 提取）
  final List<SubtitleTrack> subtitleTracks;
  // 上一集回调（剧集类内容）
  final VoidCallback? onPrevEpisode;
  // 倍速档位（支持常见的 0.5x ～ 2.0x 六档）
  final List<double> playbackRates;
  // 全屏切换回调
  final VoidCallback? onToggleFullscreen;
  // 是否已经在全屏模式（用于切换图标）
  final bool isInFullscreen;
  // Slider 拖动开始/结束回调（用于外部暂停控制层自动隐藏计时器）
  final VoidCallback? onSeekStart;
  final VoidCallback? onSeekEnd;
  // 紧凑模式：双层布局（按钮行+进度条行），精简按钮，纯净模式使用
  final bool compact;

  @override
  ConsumerState<VideoControls> createState() => _VideoControlsState();
}

class _VideoControlsState extends ConsumerState<VideoControls> {
  // 记录上一次的播放状态，仅在 isPlaying 实际变化时才写入 Provider，
  // 避免播放时每帧重复写入 isPlayingProvider
  late bool _lastIsPlaying;
  // Slider 拖动状态：拖动中只更新预览位置，不调用 seekTo
  bool _isSeeking = false;
  Duration? _previewPosition;

  /// EXO controller 是否可用（已初始化）
  bool get _controllerUsable =>
      widget.controller != null && widget.controller!.value.isInitialized;

  // batch150：记录 initState 实际挂载的监听器类型。
  // 原实现 dispose 时重新评估 _controllerUsable——若 initState 时 EXO
  // controller 尚未初始化（挂的是 handle 位置流），dispose 时已初始化
  // （会错误移除 controller listener），导致 handle 监听器泄漏。
  bool _useHandleListener = false;

  @override
  void initState() {
    super.initState();
    _lastIsPlaying = _isPlaying;
    if (_controllerUsable) {
      widget.controller!.addListener(_onControllerChanged);
    } else {
      // MPV/VLC：订阅统一句柄位置流，isPlaying 变化时同步 Provider
      _useHandleListener = true;
      widget.handle?.positionMsListenable?.addListener(_onControllerChanged);
    }
  }

  @override
  void didUpdateWidget(covariant VideoControls oldWidget) {
    super.didUpdateWidget(oldWidget);
    // P3 修复：MPV/VLC 引擎下组件挂载时 handle 可能为 null（延迟就绪），
    // 此后 handle 就绪/替换时补挂 listener——否则 isPlayingProvider 不被
    // 同步（如唱片旋转动画不更新）。仅补挂一次（handle 从 null 变非 null）。
    if (_useHandleListener &&
        oldWidget.handle?.positionMsListenable == null &&
        widget.handle?.positionMsListenable != null) {
      widget.handle?.positionMsListenable?.addListener(_onControllerChanged);
    }
  }

  @override
  void dispose() {
    if (_useHandleListener) {
      widget.handle?.positionMsListenable?.removeListener(_onControllerChanged);
    } else if (_controllerUsable) {
      widget.controller!.removeListener(_onControllerChanged);
    }
    super.dispose();
  }

  /// 三引擎统一播放状态
  bool get _isPlaying =>
      widget.handle?.isPlaying ?? (widget.controller?.value.isPlaying ?? false);

  /// 三引擎统一播放位置
  Duration get _position =>
      widget.handle?.currentPosition ??
      widget.controller?.value.position ??
      Duration.zero;

  /// 三引擎统一视频时长
  Duration get _duration =>
      widget.handle?.totalDuration ??
      widget.controller?.value.duration ??
      Duration.zero;

  /// 三引擎统一倍速
  double get _playbackRate =>
      widget.handle?.playbackRate ??
      widget.controller?.value.playbackSpeed ??
      1.0;

  // 控制器变化回调：不再调用 setState，依赖 controller.value 的组件
  // （进度条、时间、播放按钮、倍速）通过 ValueListenableBuilder 实现局部重建，
  // 避免整棵 VideoControls 每秒重建约 60 次
  void _onControllerChanged() {
    if (!mounted) return;
    // 仅在 isPlaying 实际变化时才同步到 Provider（供中央播放按钮显示/隐藏使用）
    final isPlaying = _isPlaying;
    if (isPlaying != _lastIsPlaying) {
      _lastIsPlaying = isPlaying;
      ref.read(isPlayingProvider.notifier).state = isPlaying;
    }
  }

  // 格式化 Duration 为 "mm:ss" 或 "h:mm:ss"
  String _formatDuration(Duration d) {
    if (d.inHours > 0) {
      final hours = d.inHours;
      final minutes = d.inMinutes.remainder(60).toString().padLeft(2, '0');
      final seconds = d.inSeconds.remainder(60).toString().padLeft(2, '0');
      return '$hours:$minutes:$seconds';
    }
    final minutes = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final seconds = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  /// 进度条 + 时间行（EXO / MPV / VLC 三引擎共用单一布局，拖动逻辑单一）
  Widget _buildProgressRow({
    required double progress,
    required Duration position,
    required Duration duration,
    required bool isCompact,
    required ColorScheme scheme,
    required void Function(Duration) onSeek,
  }) {
    final timeFontSize = isCompact ? 12.0 : 13.0;
    return Row(
      children: [
        Text(
          _formatDuration(position),
          style: TextStyle(color: scheme.onSurface, fontSize: timeFontSize),
        ),
        SizedBox(width: isCompact ? 6 : 8),
        Expanded(
          child: Slider(
            value: progress.clamp(0.0, 1.0),
            onChangeStart: (v) {
              setState(() {
                _isSeeking = true;
                _previewPosition = Duration(
                  milliseconds: (v * duration.inMilliseconds).toInt(),
                );
              });
              widget.onSeekStart?.call();
              HapticFeedback.selectionClick();
            },
            onChanged: (v) {
              setState(() {
                _previewPosition = Duration(
                  milliseconds: (v * duration.inMilliseconds).toInt(),
                );
              });
            },
            onChangeEnd: (v) {
              final target = Duration(
                milliseconds: (v * duration.inMilliseconds).toInt(),
              );
              onSeek(target);
              setState(() {
                _isSeeking = false;
                _previewPosition = null;
              });
              widget.onSeekEnd?.call();
              HapticFeedback.lightImpact();
            },
            activeColor: scheme.primary,
            inactiveColor: scheme.onSurfaceVariant,
          ),
        ),
        SizedBox(width: isCompact ? 6 : 8),
        Text(
          _formatDuration(duration),
          style: TextStyle(color: scheme.onSurface, fontSize: timeFontSize),
        ),
      ],
    );
  }

  // 切换播放/暂停
  // try/catch：controller 可能已被 VideoPlayerWidget 释放（背景延迟释放），
  // 对已 dispose 的 controller 调用 play/pause 会抛 PlatformException，
  // 未捕获将导致整个 App 闪退。
  void _togglePlay() {
    try {
      final handle = widget.handle;
      if (handle != null) {
        if (handle.isPlaying) {
          handle.pause();
        } else {
          handle.play();
        }
      } else if (widget.controller != null) {
        if (widget.controller!.value.isPlaying) {
          widget.controller!.pause();
        } else {
          widget.controller!.play();
        }
      }
    } catch (e) {
      AppLogger.warn('控制条播放/暂停失败，controller 可能已释放',
          data: {'error': e.toString()});
      return;
    }
    ref.read(isPlayingProvider.notifier).state = _isPlaying;
  }

  // 弹出倍速选择菜单（替代原先循环切换）
  Future<void> _showRateMenu() async {
    final scheme = Theme.of(context).colorScheme;
    final rate = await showDialog<double>(
      context: context,
      builder: (context) => SimpleDialog(
        backgroundColor: scheme.surface.withValues(alpha: 0.9),
        title: Text('播放速度',
            style: TextStyle(color: scheme.onSurface, fontSize: 16)),
        children: widget.playbackRates
            .map((r) => SimpleDialogOption(
                  onPressed: () => Navigator.pop(context, r),
                  child: Text('${r.toStringAsFixed(1)}x',
                      style: TextStyle(color: scheme.onSurface, fontSize: 15)),
                ))
            .toList(),
      ),
    );
    if (rate != null) {
      if (!mounted) return;
      final handle = widget.handle;
      if (handle != null) {
        handle.setRate(rate);
      } else {
        widget.controller?.setPlaybackSpeed(rate);
      }
      // 同步更新 playbackRateProvider，保持三种倍速方式状态一致
      ref.read(playbackRateProvider.notifier).state = rate;
    }
  }

  // 弹出字幕选择菜单（从 subtitleTracks + 本地字幕中挑选）
  Future<void> _showSubtitleMenu() async {
    // 即使没有服务器字幕也可以打开字幕选择器（支持导入本地字幕）
    await showSubtitleSelector(
      context: context,
      tracks: widget.subtitleTracks,
      onSelected: (track) {
        if (!mounted) return;
        ref.read(selectedSubtitleProvider.notifier).state = track?.id;
      },
    );
  }

  Future<void> _showSleepTimerMenu() async {
    final current = ref.read(sleepTimerProvider);
    final minutes = [15, 30, 45, 60];
    // batch150：showModalBottomSheet 返回值无人消费（各 ListTile 均
    // Navigator.pop 不带值），移除无用的 choice 与空 if 分支
    await showModalBottomSheet<String>(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Padding(
              padding: EdgeInsets.all(kSpacingLg),
              child: Text('睡眠定时器',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            ),
            if (current.isActive)
              ListTile(
                leading: const Icon(Icons.timer_off, color: Colors.red),
                title: Text(current.stopAfterCurrent
                    ? '当前结束后暂停（已设置）'
                    : '取消（剩余 ${current.remaining?.inMinutes ?? 0}:${((current.remaining?.inSeconds ?? 0) % 60).toString().padLeft(2, '0')}）'),
                onTap: () {
                  ref.read(sleepTimerProvider.notifier).cancel();
                  Navigator.pop(context);
                },
              ),
            ...minutes.map((m) => ListTile(
                  leading: Icon(Icons.bedtime,
                      color: Theme.of(context).colorScheme.primary),
                  title: Text('$m 分钟后暂停'),
                  onTap: () {
                    ref
                        .read(sleepTimerProvider.notifier)
                        .start(Duration(minutes: m));
                    Navigator.pop(context);
                  },
                )),
            ListTile(
              leading: Icon(Icons.stop_circle,
                  color: Theme.of(context).colorScheme.primary),
              title: const Text('当前视频结束后暂停'),
              onTap: () {
                ref.read(sleepTimerProvider.notifier).setStopAfterCurrent();
                Navigator.pop(context);
              },
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final controller = widget.controller;
    final isCompact = widget.compact;

    // 进度条 + 时间 组件（供两种模式共用）
    // batch 29：EXO 引擎由 controller 驱动（ValueListenableBuilder<VideoPlayerValue>）；
    // MPV/VLC 引擎由统一句柄位置流驱动（ValueListenableBuilder<int>），共用同一 Slider/时间布局。
    final progressRow = _controllerUsable
        ? ValueListenableBuilder<VideoPlayerValue>(
            valueListenable: controller!,
            builder: (context, value, child) {
              final position = _isSeeking
                  ? (_previewPosition ?? value.position)
                  : value.position;
              final duration = value.duration;
              final progress = duration.inMilliseconds > 0
                  ? position.inMilliseconds / duration.inMilliseconds
                  : 0.0;
              return _buildProgressRow(
                progress: progress,
                position: position,
                duration: duration,
                isCompact: isCompact,
                scheme: scheme,
                onSeek: controller!.seekTo,
              );
            },
          )
        : ValueListenableBuilder<int>(
            valueListenable:
                widget.handle?.positionMsListenable ?? _AlwaysZeroNotifier(),
            builder: (context, ms, child) {
              final position = _isSeeking
                  ? (_previewPosition ?? Duration(milliseconds: ms))
                  : Duration(milliseconds: ms);
              final duration = _duration;
              final progress = duration.inMilliseconds > 0
                  ? position.inMilliseconds / duration.inMilliseconds
                  : 0.0;
              return _buildProgressRow(
                progress: progress,
                position: position,
                duration: duration,
                isCompact: isCompact,
                scheme: scheme,
                onSeek: (target) => widget.handle?.seekTo(target),
              );
            },
          );

    // 播放/暂停按钮
    // batch 29：EXO 由 controller 驱动；MPV/VLC 由句柄位置流驱动（isPlaying 变化经
    // _onControllerChanged 同步 isPlayingProvider，按钮图标随位置流刷新）。
    // 批次B-F2：MPV/VLC 暂停后位置流不再 tick，图标不刷新。改订阅
    // handle.isPlayingListenable 播放状态流（play/pause/播完写入）。
    final playButton = _controllerUsable
        ? ValueListenableBuilder<VideoPlayerValue>(
            valueListenable: controller!,
            builder: (context, value, child) {
              return IconButton(
                icon: Icon(
                  value.isPlaying ? Icons.pause : Icons.play_arrow,
                  color: scheme.onSurface,
                  size: isCompact ? 24 : 28,
                ),
                onPressed: _togglePlay,
                tooltip: value.isPlaying ? '暂停' : '播放',
              );
            },
          )
        : ValueListenableBuilder<bool>(
            valueListenable:
                widget.handle?.isPlayingListenable ?? _AlwaysFalseNotifier(),
            builder: (context, isPlaying, child) {
              return IconButton(
                icon: Icon(
                  isPlaying ? Icons.pause : Icons.play_arrow,
                  color: scheme.onSurface,
                  size: isCompact ? 24 : 28,
                ),
                onPressed: _togglePlay,
                tooltip: isPlaying ? '暂停' : '播放',
              );
            },
          );

    // 倍速按钮
    final speedButton = _controllerUsable
        ? ValueListenableBuilder<VideoPlayerValue>(
            valueListenable: controller!,
            builder: (context, value, child) {
              return TextButton(
                onPressed: _showRateMenu,
                child: Text(
                  '${value.playbackSpeed.toStringAsFixed(1)}x',
                  style: TextStyle(
                    color: scheme.onSurface,
                    fontSize: isCompact ? 12 : 14,
                  ),
                ),
              );
            },
          )
        : ValueListenableBuilder<int>(
            valueListenable:
                widget.handle?.positionMsListenable ?? _AlwaysZeroNotifier(),
            builder: (context, ms, child) {
              return TextButton(
                onPressed: _showRateMenu,
                child: Text(
                  '${_playbackRate.toStringAsFixed(1)}x',
                  style: TextStyle(
                    color: scheme.onSurface,
                    fontSize: isCompact ? 12 : 14,
                  ),
                ),
              );
            },
          );

    // 全屏按钮
    final fullscreenButton = widget.onToggleFullscreen != null
        ? IconButton(
            icon: Icon(
              widget.isInFullscreen ? Icons.fullscreen_exit : Icons.fullscreen,
              color: scheme.onSurface,
              size: isCompact ? 20 : 24,
            ),
            onPressed: widget.onToggleFullscreen,
            tooltip: widget.isInFullscreen ? '退出全屏' : '全屏',
          )
        : null;

    // 三点菜单（紧凑模式：收纳字幕等低频功能）
    final moreButton = isCompact
        ? PopupMenuButton<String>(
            icon: Icon(Icons.more_vert, color: scheme.onSurface, size: 20),
            onSelected: (value) {
              if (value == 'subtitles') _showSubtitleMenu();
              if (value == 'sleep') _showSleepTimerMenu();
            },
            itemBuilder: (context) => [
              PopupMenuItem<String>(
                value: 'subtitles',
                child: Row(
                  children: [
                    Icon(Icons.subtitles,
                        color: scheme.onSurfaceVariant, size: 20),
                    const SizedBox(width: 10),
                    Text('字幕',
                        style:
                            TextStyle(color: scheme.onSurface, fontSize: 14)),
                  ],
                ),
              ),
              PopupMenuItem<String>(
                value: 'sleep',
                child: Row(
                  children: [
                    Icon(Icons.bedtime,
                        color: scheme.onSurfaceVariant, size: 20),
                    const SizedBox(width: 10),
                    Text('睡眠定时器',
                        style:
                            TextStyle(color: scheme.onSurface, fontSize: 14)),
                  ],
                ),
              ),
            ],
          )
        : null;

    // 字幕按钮（非紧凑模式常驻）
    final subtitleButton = !isCompact
        ? IconButton(
            icon: Icon(Icons.subtitles, color: scheme.onSurface),
            onPressed: _showSubtitleMenu,
            tooltip: '字幕',
          )
        : null;

    // 上一集按钮（非紧凑模式常驻）
    final prevButton = !isCompact
        ? IconButton(
            icon: Icon(Icons.skip_previous, color: scheme.onSurface),
            onPressed: widget.onPrevEpisode,
            tooltip: '上一集',
          )
        : null;

    final horizontalPadding = isCompact ? 8.0 : 12.0;
    final verticalPadding = isCompact ? 6.0 : 8.0;
    final buttonSpacing = isCompact ? 4.0 : 8.0;

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: horizontalPadding,
        vertical: verticalPadding,
      ),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.transparent,
            scheme.surface.withValues(alpha: 0.54),
            scheme.surface.withValues(alpha: 0.87),
          ],
        ),
      ),
      // 沉浸式下 MediaQuery.padding 被置 0，SafeArea 底部避让失效；
      // 改用 SafeInsets 取物理手势条高度补底部 padding，避免控制条贴 Home 手势条
      child: Padding(
        padding: EdgeInsets.only(bottom: SafeInsets.bottomOf(context)),
        child: isCompact
            ? Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // 第一行：按钮
                  Row(
                    children: [
                      playButton,
                      const Spacer(),
                      speedButton,
                      SizedBox(width: buttonSpacing),
                      if (fullscreenButton != null) fullscreenButton,
                      if (moreButton != null) moreButton,
                    ],
                  ),
                  SizedBox(height: isCompact ? 4 : 0),
                  // 第二行：进度条 + 时间
                  progressRow,
                ],
              )
            : Row(
                children: [
                  if (prevButton != null) prevButton,
                  playButton,
                  SizedBox(width: buttonSpacing),
                  Expanded(child: progressRow),
                  SizedBox(width: buttonSpacing),
                  if (subtitleButton != null) subtitleButton,
                  speedButton,
                  if (fullscreenButton != null) fullscreenButton,
                ],
              ),
      ),
    );
  }
}

/// 恒零位置流：handle 或 controller 均不可用时的占位（进度条显示 0，不触发构建错误）
class _AlwaysZeroNotifier extends ValueNotifier<int> {
  _AlwaysZeroNotifier() : super(0);
}

/// handle 未提供播放状态流时的占位 notifier（恒定 false，批次B-F2）
class _AlwaysFalseNotifier extends ValueNotifier<bool> {
  _AlwaysFalseNotifier() : super(false);
}
