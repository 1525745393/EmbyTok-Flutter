// 视频流单页：全屏视频 + 右侧操作按钮 + 左下角标题信息
// 完整 Emby 播放上报链（reportCapabilities / reportPlaybackStart /
//       reportPlaybackPosition / reportPlaybackStopped）

import 'dart:async';

import 'package:wakelock_plus/wakelock_plus.dart';

import 'dart:convert';

import '../../utils/safe_insets.dart';
import '../../utils/safe_unawaited.dart';
import '../../utils/pip_util.dart';
import '../../services/local_chapter_service.dart';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';
import 'package:video_player/video_player.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../models/models.dart';
import '../../providers/providers.dart';
import 'playback_info_osd.dart';
import 'chapter_picker.dart';
import '../../providers/video_comments_provider.dart';
import '../../providers/local_video_provider.dart';
import '../../services/embytok_service.dart';
import '../../services/external_player_service.dart';
import '../../utils/logger.dart';
import '../../utils/fullscreen_navigator.dart';
import '../../utils/constants.dart';
import 'gesture_overlay.dart';
import 'video_controls.dart';
import 'video_player_widget.dart';

// 拆分出的子组件
import 'video_action_button.dart';
import 'video_comments_sheet.dart';
import 'video_control_buttons.dart';
import 'video_progress_bars.dart';
import 'video_sheet_utils.dart' as sheet_utils;
import 'video_draggable_clean_actions.dart';

part 'video_page_item_widgets.dart';
part 'video_page_item_shell.dart';
part 'video_page_item_reporting.dart';

/// 单个视频页：TikTok 卡片样式
// ===== UI 布局常量（避免魔法数字，提升可维护性）=====

/// 底部信息栏渐变遮罩高度
const double _kBottomInfoGradientHeight = 120;

/// 底部控制栏高度（VideoControls compact 模式）
const double _kBottomControlBarHeight = 24;

/// 右侧操作栏宽度
const double _kRightActionWidth = 72;

/// 右侧操作栏顶部偏移（有 toolbar 时避开刘海 + 额外间距）
const double _kRightActionTopWithToolbar = 48;

/// 右侧操作栏顶部偏移（无 toolbar 时）
const double _kRightActionTopNoToolbar = 32;

/// 右侧操作栏右侧内边距
const double _kRightActionRightPadding = 6;

/// 水平方向通用内边距
const double _kHorizontalPadding = 16;

// ===== 动画与时长常量 =====

/// 快速动画时长（淡入淡出、过渡等）
const Duration _kAnimationFast = Duration(milliseconds: 300);

/// 正常动画时长
const Duration _kAnimationNormal = Duration(seconds: 2);

/// SnackBar 显示时长
const Duration _kSnackBarDuration = Duration(seconds: 2);

/// 播放进度上报间隔
const Duration _kProgressReportInterval = Duration(seconds: 5);

/// 自动隐藏控制栏延迟
const Duration _kControlsAutoHideDelay = Duration(seconds: 4);

// ===== 字体大小常量 =====

/// 小字体（标签、辅助信息）
const double _kFontSizeSmall = 12;

/// 中字体（正文、副标题）
const double _kFontSizeMedium = 14;

/// 中等字体（按钮、列表项）
const double _kFontSizeBody = 13;

/// 大字体（标题）
const double _kFontSizeLarge = 18;

// ===== 间距与内边距常量 =====


/// 标签内边距（水平/垂直）
const double _kTagPaddingHorizontal = 10;
const double _kTagPaddingVertical = 4;

class VideoPageItem extends ConsumerStatefulWidget {
  const VideoPageItem({
    super.key,
    required this.item,
    this.preloadedSession,
    this.onVideoEnded,
    this.startFromResumePosition = false,
    this.onPrevEpisode,
    this.source = 'feed',
    this.isCurrentPage = true,
  });
  final MediaItem item;
  final PlaybackSession? preloadedSession;
  final VoidCallback? onVideoEnded;
  final bool startFromResumePosition;
  final VoidCallback? onPrevEpisode;

  /// 数据源标识（用于观看统计）：nextUp/resume/suggestions/similar/feed
  final String source;

  /// 是否为当前可见页：非当前页初始化后静音暂停，避免相邻预加载页并发有声播放
  final bool isCurrentPage;

  @override
  ConsumerState<VideoPageItem> createState() => _VideoPageItemState();
}

class _VideoPageItemState extends ConsumerState<VideoPageItem>
    with TickerProviderStateMixin, WidgetsBindingObserver {
  VideoPlayerController? _videoController;
  final GlobalKey<VideoPlayerWidgetState> _videoPlayerKey =
      GlobalKey<VideoPlayerWidgetState>();
  bool _hasNotifiedEnded = false;
  bool _hasStoppedReported = false;
  bool _providerCleaned = false;
  bool _statsRecorded = false;
  // 本地文件：是否已把真实时长/分辨率回写媒体库（避免每帧重复回写）
  bool _localMetaWritten = false;
  // 本地文件：上次保存续播位置的秒数（batch38-F2 节流，-1 表示首次立即写）
  int _lastLocalSavedSecond = -1;

  late final AnimationController _discRotationCtrl;
  late final Animation<double> _discRotation;

  // App 生命周期状态跟踪
  AppLifecycleState? _lastLifecycleState;
  // 记录进入后台前是否在播放，用于回到前台时恢复
  bool _wasPlayingBeforeBackground = false;

  // 底部信息条 3 秒自动隐藏
  Timer? _infoHideTimer;
  bool _isInfoVisible = true;

  // 播放上报相关
  late final EmbytokService _service;
  Timer? _progressTimer;
  String? _playSessionId;
  bool _hasStartedReported = false;
  bool _capabilitiesReported = false;
  DateTime _lastProgressReport = DateTime.fromMicrosecondsSinceEpoch(0);
  static const _progressReportMinSeconds = 4;

  // 控制层（VideoControls）显示状态
  bool _controlsVisible = false;
  Timer? _controlsHideTimer;
  static const int _controlsAutoHideSeconds = 3;

  // 中央播放/暂停按钮显示状态（仅非纯净模式，2秒后自动隐藏）
  bool _centerButtonVisible = false;
  Timer? _centerButtonHideTimer;

  // 纯净模式下可拖动按钮组的引用，用于单击屏幕时显示按钮以便退出纯净模式
  final GlobalKey<DraggableCleanActionsState> _cleanActionsKey =
      GlobalKey<DraggableCleanActionsState>();

  // 功耗优化：上一次报告的播放位置秒数，用于跨秒节流 Provider 写入
  int _lastPositionSecond = -1;

  // 保存 listenManual 订阅引用，dispose 时显式 close 避免内存泄漏
  ProviderSubscription<bool>? _isPlayingSubscription;
  ProviderSubscription<bool>? _isAutoPlaySubscription;

  // dispose 阶段不能再用 ref.read（ProviderScope 可能已释放）：
  // 缓存睡眠定时器 notifier 引用，供 initState 注册与 dispose 注销回调
  late final SleepTimerNotifier _sleepTimerNotifier =
      ref.read(sleepTimerProvider.notifier);

  @override
  void initState() {
    super.initState();
    _service = ref.read(embytokServiceProvider);
    WidgetsBinding.instance.addObserver(this);
    _lastLifecycleState = WidgetsBinding.instance.lifecycleState;

    // 播放视频时保持屏幕常亮
    WakelockPlus.enable();

    // 注册睡眠定时器超时回调：倒计时结束时暂停播放
    _sleepTimerNotifier.setOnTimeout(() {
      if (mounted && _videoController?.value.isPlaying == true) {
        _videoController?.pause();
      }
    });

    _discRotationCtrl = AnimationController(
      vsync: this,
      duration: _kControlsAutoHideDelay,
    );
    _discRotation = Tween<double>(begin: 0.0, end: 1.0).animate(
        CurvedAnimation(parent: _discRotationCtrl, curve: Curves.linear));

    // 监听播放状态变化（播放时旋转唱片，暂停时停止）
    // 放在 initState 中通过 listenManual 注册，避免每次 build 重复注册
    // 修复：原先 initState 中无条件 ..repeat() 会让唱片在未播放时也持续旋转，
    // 既浪费电量又使集成测试 pumpAndSettle 永不收敛（无限帧调度）。
    // 改为 fireImmediately，依据当前 isPlayingProvider（初始 false）决定是否旋转。
    _isPlayingSubscription =
        ref.listenManual<bool>(isPlayingProvider, (previous, next) {
      if (next) {
        if (!_discRotationCtrl.isAnimating) _discRotationCtrl.repeat();
      } else {
        if (_discRotationCtrl.isAnimating) _discRotationCtrl.stop();
      }
    }, fireImmediately: true);

    // PR #72：监听纯净模式（isAutoPlay）变化，同步到工具栏可见性
    // - isAutoPlay=true → setAutoPlayActive(true)，顶部工具栏 + 底部导航栏持续隐藏
    // - isAutoPlay=false → setAutoPlayActive(false)，工具栏恢复显示（除非全屏引用计数>0）
    // fireImmediately: true 确保初始值同步（避免页面切换后纯净模式状态丢失）
    _isAutoPlaySubscription =
        ref.listenManual<bool>(isAutoPlayProvider, (prev, next) {
      ref.read(toolbarVisibilityProvider.notifier).setAutoPlayActive(next);
    }, fireImmediately: true);
  }

  // App 进入后台时仅停止唱片动画，音频由 AudioHandler 接管继续播放；回到前台时恢复画面渲染
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    final prev = _lastLifecycleState;
    _lastLifecycleState = state;
    if (prev == null) return;

    final wasForeground = prev == AppLifecycleState.resumed;
    final isForeground = state == AppLifecycleState.resumed;

    if (wasForeground && !isForeground) {
      // 进入后台：不主动暂停，由 AudioHandler 接管音频播放
      _wasPlayingBeforeBackground = _videoController?.value.isPlaying ?? false;
      // 仅停止唱片旋转动画（UI 相关）
      _discRotationCtrl.stop();
      // 注意：不暂停 _videoController，音频继续播放（后台听剧场景）
    } else if (!wasForeground && isForeground) {
      if (_wasPlayingBeforeBackground) {
        try {
          if (_videoController != null &&
              _videoController!.value.isInitialized &&
              !_videoController!.value.isPlaying) {
            _videoController!.play();
          }
        } catch (e) {
          // controller 可能已被后台释放（非当前页），忽略并记录
          AppLogger.warn('前台恢复播放失败，controller 可能已释放',
              data: {'itemId': widget.item.id, 'error': e.toString()});
        }
        if (!_discRotationCtrl.isAnimating) {
          _discRotationCtrl.repeat();
        }
      }
    }
  }

  // ===== 底部信息条：始终可见 =====
  // 原设计为播放3秒后自动隐藏，但用户反馈需要始终可见以便随时查看标题、进度等

  @override
  void didUpdateWidget(covariant VideoPageItem oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isCurrentPage &&
        !oldWidget.isCurrentPage &&
        _videoController != null &&
        _videoController!.value.isInitialized) {
      ref.read(currentVideoControllerProvider.notifier).state =
          _videoController;
      // _startPlaybackIfCurrent 现为 async（需等待服务端进度拉取与 seek），
      // 此处为事件回调上下文，使用 safeUnawaited fire-and-forget
      safeUnawaited(
        _startPlaybackIfCurrent(),
        context:
            'didUpdateWidget._startPlaybackIfCurrent(itemId:${widget.item.id})',
      );
    } else if (!widget.isCurrentPage && oldWidget.isCurrentPage) {
      _progressTimer?.cancel();
      _progressTimer = null;
      if (_hasStartedReported && !_hasStoppedReported) {
        _reportPlaybackProgress(isPauseEvent: true);
      }
      _infoHideTimer?.cancel();
      _controlsHideTimer?.cancel();
      _centerButtonHideTimer?.cancel();
    }
  }

  @override
  void deactivate() {
    // 在 deactivate 中清理 Provider 状态（而非 dispose），
    // 因为 riverpod 禁止在 dispose() 中使用 ref.read()。
    // deactivate 可能被多次调用（widget 从 tree 移除又重新插入），用 _providerCleaned 做幂等。
    if (!_providerCleaned) {
      _providerCleaned = true;
      // 修复：ProviderContainer 可能已 dispose（如测试环境 addTearDown 后），
      // 或 widget 已 deactivate 导致 ancestor lookup 失败。
      // 此时 provider 状态会随 container 一起清理，无需手动清除。
      try {
        ref.read(videoReadyProvider.notifier).clear(widget.item.id);
        final ctrl = ref.read(currentVideoControllerProvider);
        if (ctrl != null && identical(ctrl, _videoController)) {
          ref.read(currentVideoControllerProvider.notifier).state = null;
        }
      } catch (_) {
        // ProviderContainer 已 dispose，provider 状态随 container 一起清理
      }
    }
    // 观看统计：在 deactivate 中记录（避免 dispose 中调用 ref.read 违反 Riverpod 规范）
    if (!_statsRecorded) {
      _statsRecorded = true;
      _recordWatchStats();
    }
    super.deactivate();
  }

  @override
  void activate() {
    super.activate();
    // widget 重新插入树中时重置标记，确保后续 deactivate 能再次清理
    _providerCleaned = false;
    _statsRecorded = false;
    // 如果有 controller 且已初始化，重新标记 ready（避免 deactivate 清理后视频画面不显示）
    if (_videoController != null && _videoController!.value.isInitialized) {
      ref.read(videoReadyProvider.notifier).markReady(widget.item.id);
    }
    // 如果有 controller 且是当前页，重新写入 Provider（避免 deactivate 清理后状态丢失）
    if (_videoController != null && widget.isCurrentPage) {
      ref.read(currentVideoControllerProvider.notifier).state =
          _videoController;
      ref.read(isPlayingProvider.notifier).state =
          _videoController!.value.isPlaying;
    }
  }

  @override
  void dispose() {
    // 释放屏幕常亮
    WakelockPlus.disable();
    // 显式取消 listenManual 订阅，避免内存泄漏
    _isPlayingSubscription?.close();
    _isAutoPlaySubscription?.close();
    WidgetsBinding.instance.removeObserver(this);
    _infoHideTimer?.cancel();
    _discRotationCtrl.dispose();
    _videoController?.removeListener(_onVideoChanged);
    _progressTimer?.cancel();
    _progressTimer = null;
    if (_hasStartedReported) _reportPlaybackStopped();
    _controlsHideTimer?.cancel();
    _centerButtonHideTimer?.cancel();
    // ⚠️ _videoController 由内部 VideoPlayerWidget 负责 dispose，这里只清空引用
    _videoController = null;
    _capabilitiesReported = false;
    _hasStartedReported = false;
    _playSessionId = null;
    _hasNotifiedEnded = false;
    _hasStoppedReported = false;
    // 注销睡眠定时器全局回调，避免其长期持有已 dispose 的 State 闭包
    // 用 initState 缓存的 notifier（dispose 阶段不能再 ref.read）
    _sleepTimerNotifier.setOnTimeout(() {});
    _disposed = true;
    super.dispose();
  }

  // 仅当本页为当前可见页时启动播放上报与进度上报，
  // 避免相邻预加载页并发以有声方式播放并重复向 Emby 上报播放
  //
  // 进度双向同步：在播放启动流程中先从服务端拉取最新播放进度，
  // 与本地进度取较新者后执行 seek，确保多端观看进度互通。
  // 拉取失败时降级到本地进度，不影响播放。

  /// 播放开始时同步 MediaSession 媒体项与播放状态
  ///
  /// 字段映射说明（基于 MediaItem 实际模型，与任务描述的伪代码有差异）：
  /// - title：MediaItem.title（必填，无 name 字段）
  /// - artist：MediaItem.seriesName（无 album/artist 字段，剧集名副标题即可）
  /// - artUri：通过 primaryUrl() 构造完整 URL（含 api_key），无 primaryImageThumbUrl 字段
  /// - duration：MediaItem.runtimeTicks（小写 r），1 tick = 100ns = 0.1μs

  /// 记录观看统计（完播率）

  // ===== 视频状态变化监听 =====
  // 功耗优化：合并 _onVideoChangedForReport 逻辑，减少 controller listener 数量。
  // 位置写入 Provider 仅在跨秒时触发，避免每帧无效 Notifier 通知。

  // ===== 播放上报链方法 =====

  // ===== 认证辅助 =====
  // 缓存 auth 值，避免 dispose() 后 ref.read 抛 "Cannot use ref after disposed"
  String? _cachedServerUrl;
  String? _cachedToken;
  bool _disposed = false;

  // 使用 ref.read 而非 ref.watch，因为这些方法在非 build 上下文中调用
  // （如 _reportPlaybackStart、_reportPlaybackProgress 等回调）
  // 只需读取当前值，不需要订阅变化触发重建
  // dispose 时返回缓存值，防止 ref after disposed 异常
  String? _authServerUrl() {
    if (_disposed) return _cachedServerUrl;
    final url = _cachedServerUrl ?? ref.read(authProvider).embyServerUrl;
    // 本地模式 serverUrl 为 local://，不发 Emby API 请求
    if (url == null || !url.startsWith('http')) return null;
    return url;
  }

  String? _authToken() {
    if (_disposed) return _cachedToken;
    return _cachedToken ?? ref.read(authProvider).token;
  }

  /// 安全执行上报类异步操作：捕获异常并记录日志，避免未捕获的 Future 错误
  /// 用于 markAsPlayed、report* 等不阻塞主流程的后台请求
  ///
  /// 简化说明：错误处理统一交给 [safeUnawaited] 内层的 catchError 完成，
  /// 不再额外包一层 catchError，避免冗余。operation 作为 context 传入便于日志排查。

  // ===== 全屏切换 =====
  // 方案 A：进入全屏页（FullscreenVideoPage）
  // - 全屏页不创建新 controller，复用 currentVideoControllerProvider
  // - 进度 100% 不丢，零额外内存
  // - 退出全屏：全屏页由 FullscreenNavigator.open 的 showGeneralDialog 承载，
  //   系统返回手势/返回键默认 pop 该 dialog 退出全屏（全屏页未另配 PopScope）

  // ===== 控制层显示/隐藏 =====

  // ===== 播放/暂停切换 =====
  // 统一 try/catch：controller 可能已被 VideoPlayerWidget 释放（非当前页
  // 背景延迟释放后用户立即点击），对已 dispose 的 controller 调用
  // play/pause 会走平台通道抛 PlatformException，未捕获将导致闪退。

  // ===== 分享 =====

  // ===== 删除确认 =====

  // ===== Duration 格式化 =====

  @override
  Widget build(BuildContext context) {
    // 缓存 auth 值，dispose 后上报使用缓存值避免 ref after disposed
    final auth = ref.read(authProvider);
    _cachedServerUrl = auth.embyServerUrl;
    _cachedToken = auth.token;
    return _buildPage(context);
  }

  // === 合并自 video_page_item_actions.dart ===
  void _resetInfoHideTimer() {
    _infoHideTimer?.cancel();
    if (!mounted) return;
    setState(() => _isInfoVisible = true);
  }

  Future<void> _startPlaybackIfCurrent() async {
    if (!widget.isCurrentPage) return;
    final controller = _videoController;
    if (controller != null && controller.value.isInitialized) {
      final isMuted = ref.read(isMutedProvider);
      controller.setVolume(isMuted ? 0.0 : 1.0);
      try {
        controller.play();
      } catch (e) {
        AppLogger.warn('播放视频失败', data: {'error': e.toString()});
      }
      ref.read(isPlayingProvider.notifier).state = true;
    }
    ref.read(playbackStateProvider.notifier).setItem(widget.item);
    ref.read(currentVideoControllerProvider.notifier).state = _videoController;
    _resetInfoHideTimer();

    // 本地文件源：从 SharedPreferences 读取续播位置，跳过 Emby 上报
    if (widget.item.isLocalFile) {
      try {
        final prefs = await SharedPreferences.getInstance();
        // 续播 key 以本地 pathHash 为基准（MediaItem.id = 'local_<pathHash>'，反解去前缀；
        // 旧版本写入过带 local_ 前缀的 key，兜底读取兼容）
        final localPathHash = widget.item.id.startsWith('local_')
            ? widget.item.id.substring('local_'.length)
            : widget.item.id;
        final saved = prefs.getInt('local_resume_$localPathHash') ??
            prefs.getInt('local_resume_${widget.item.id}') ??
            0;
        if (saved > 5000 &&
            controller != null &&
            controller.value.isInitialized) {
          await controller.seekTo(Duration(milliseconds: saved));
        }
      } catch (e) { AppLogger.warn('加载缩略图失败', data: {'error': e.toString()}); }
      return;
    }

    // === 进度双向同步：从服务端拉取最新进度 ===
    int resumePositionTicks = 0;
    try {
      final auth = ref.read(authProvider);
      final serverPosition = await _service.getPlaybackPosition(
        widget.item.id,
        userId: auth.user?.id,
        serverUrl: auth.embyServerUrl,
        token: auth.token,
      );
      final localPosition =
          widget.item.userData?.playbackPositionTicks.toInt() ?? 0;
      // 取较新者：服务端进度更大说明其他设备看了更多
      resumePositionTicks =
          serverPosition > localPosition ? serverPosition : localPosition;
    } catch (_) {
      // 拉取失败，使用本地进度降级
      resumePositionTicks =
          widget.item.userData?.playbackPositionTicks.toInt() ?? 0;
    }

    // 使用合并后的进度执行 seek，覆盖 VideoPlayerWidget 中基于本地 userData 的初次 seek
    // 确保播放器定位到最新进度（其他设备的观看位置）
    if (resumePositionTicks > 0 &&
        controller != null &&
        controller.value.isInitialized) {
      final posMs = (resumePositionTicks / 10000.0).round();
      if (posMs > 0) {
        try {
          await controller.seekTo(Duration(milliseconds: posMs));
        } catch (e) {
          AppLogger.warn('跳转播放位置失败',
              data: {'error': e.toString(), 'position': posMs});
        }
      }
    }

    // 异步等待后 widget 可能已被 dispose，避免在 dispose 后访问 ref
    if (!mounted) return;

    _ensureCapabilitiesReported();
    _reportPlaybackStart();
    _startProgressTimer();

    // 同步 MediaSession：播放开始时设置媒体项并更新播放状态，
    // 使锁屏/通知栏显示标题、封面与播放控件
    _syncMediaSessionOnStart();
  }

  void _syncMediaSessionOnStart() {
    final audioHandler = ref.read(audioHandlerProvider);
    // 封面图 URL：需带 serverUrl 与 token 才能被系统 MediaSession 访问
    final serverUrl = _authServerUrl();
    final token = _authToken();
    final artUri = widget.item.primaryUrl(
      embyServerUrl: serverUrl,
      apiKey: token,
    );
    // ticks → Duration：1 tick = 100ns = 0.1μs，故 microseconds = ticks / 10
    final ticks = widget.item.runtimeTicks;
    final duration =
        ticks != null ? Duration(microseconds: (ticks / 10).round()) : null;
    audioHandler.setMediaItem(
      title: widget.item.title,
      artist: widget.item.seriesName,
      artUri: artUri,
      duration: duration,
    );
    audioHandler.updatePlaybackState(
      isPlaying: true,
      position: Duration.zero,
    );
  }

  void _onVideoChanged() {
    if (!mounted) return;
    try {
      final controller = _videoController;
      if (controller == null) return;
      // 播放状态：仅在变化时同步 Provider（避免每帧 setState 等效操作）
      final isPlaying = controller.value.isPlaying;
      if (ref.read(isPlayingProvider) != isPlaying) {
        ref.read(isPlayingProvider.notifier).state = isPlaying;
        // 播放状态变化时触发暂停上报（原 _onVideoChangedForReport 逻辑）
        if (!isPlaying) _reportPlaybackProgress(isPauseEvent: true);
      }
      // 位置：仅在跨秒时写入 Provider，减少级联重建
      final posSec = controller.value.position.inSeconds;
      if (posSec != _lastPositionSecond) {
        _lastPositionSecond = posSec;
        ref.read(currentPositionProvider.notifier).state =
            controller.value.position;
      }

      // 本地文件：播放位置节流保存续播（batch38-F2）
      // 原实现由 feed_view._buildLocalPageView.onPageChanged 在切页时读全局
      // currentVideoControllerProvider 保存——但滚动切换时新页 didUpdateWidget 已把
      // provider 覆盖为新页 controller，导致旧页 hash 配新页位置错位写入，破坏旧页续播。
      // 改为「谁播谁存」：本页播放中按秒节流写 local_resume_<pathHash> 与
      // local_resume_time_<pathHash>，与上方本地续播读取（local_resume_$localPathHash）
      // 同 key 对称；seek 后退（位置回跳）同样触发保存。
      if (widget.item.isLocalFile && posSec != _lastLocalSavedSecond) {
        final delta = (posSec - _lastLocalSavedSecond).abs();
        if (_lastLocalSavedSecond < 0 || delta >= 5) {
          _lastLocalSavedSecond = posSec;
          final localHash = widget.item.id.startsWith('local_')
              ? widget.item.id.substring('local_'.length)
              : widget.item.id;
          unawaited(_saveLocalResume(localHash, posSec));
        }
      }

      // 本地文件源：初始化完成后回填真实时长/分辨率到媒体库
      // （localDir/App 目录扫描时未取元数据，详情页/排序/进度条需要真实值），
      // 仅在初始化且时长可用时写一次，避免每帧重复回写。
      if (widget.item.isLocalFile && !_localMetaWritten) {
        final v = controller.value;
        if (v.isInitialized && v.duration > Duration.zero) {
          _localMetaWritten = true;
          final pathHash = widget.item.id.startsWith('local_')
              ? widget.item.id.substring('local_'.length)
              : widget.item.id;
          ref.read(localVideoProvider.notifier).updateItemMeta(
                pathHash,
                duration: v.duration,
                width: v.size.width.round(),
                height: v.size.height.round(),
              );
        }
      }

      if (!_hasNotifiedEnded) {
        final pos = controller.value.position;
        final dur = controller.value.duration;
        // 播放结束判定：仅当真实播完（position >= duration 且时长有效）才执行一次结束副作用。
        // 原实现缺少该判定，导致 ended 副作用随每次位置变化每帧执行：
        // 在线缓存失效风暴、播放中 item 每帧从列表移除、autoPlayNext 开启时每帧触发翻页——batch 26 修复。
        // batch 27：副作用统一收敛到 _handlePlaybackEnded()，MPV/VLC 引擎经 onPlaybackEnded 复用同一路径。
        if (pos >= dur && dur > Duration.zero) {
          _hasNotifiedEnded = true;
          _handlePlaybackEnded();
        }
      }
    } catch (_) {
      // dispose 阶段 ProviderScope 已释放，忽略
    }
  }

  /// 本地文件续播位置落盘（batch38-F2）
  ///
  /// 由 _onVideoChanged 节流触发（首次立即写、此后每 5 秒或位置回跳时写），
  /// key 与本地续播读取（local_resume_<pathHash> / local_resume_time_<pathHash>）
  /// 及 LocalVideoService 一致；时间戳供首页"播放记录"区块排序使用。
  Future<void> _saveLocalResume(String localHash, int posSec) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt('local_resume_$localHash', posSec * 1000);
      await prefs.setInt('local_resume_time_$localHash',
          DateTime.now().millisecondsSinceEpoch);
    } catch (_) {
      // 续播保存失败不影响播放
    }
  }

  /// 播放结束统一副作用（batch 27）
  ///
  /// EXO 引擎由 _onVideoChanged 的 pos>=dur 判定触发；
  /// MPV/VLC 引擎由 VideoPlayerWidget.onPlaybackEnded 回调触发
  /// （原实现 ended 判定只挂在 EXO controller listener 上，
  ///  MPV/VLC 引擎下 _videoController 为 null、listener 不注册，ended 副作用全部缺失）。
  void _handlePlaybackEnded() {
    if (_providerCleaned || !mounted) return;
    try {
      final serverUrl = _authServerUrl();
      final token = _authToken();
      // History 中已播放条目会更新，需失效以反映最新观看进度
      if (serverUrl != null && token != null) {
        try {
          ref.read(cacheControllerProvider).invalidateResume(serverUrl, token);
          ref
              .read(cacheControllerProvider)
              .invalidateItemDetail(widget.item.id, serverUrl);
          ref.read(cacheControllerProvider).invalidateNextUp(serverUrl);
          ref.read(cacheControllerProvider).invalidateWatchHistory(serverUrl);
        } catch (e) {
          AppLogger.warn('视频播放结束后更新缓存失败', data: {'error': e.toString()});
        }
      }
      ref.read(videoListProvider.notifier).removePlayedItem(widget.item.id);
      // 自动连播下一集：用户在设置中开启后，播放结束自动切到下一个视频
      if (ref.read(autoPlayNextProvider)) {
        ref.read(autoPlayNextTriggerProvider.notifier).state++;
      }
      // 本地播放结束：清零续播位置，避免重开该集直接 seek 到片尾（batch 26）。
      // 写入 0 与"已观看"判定（resume 未到片尾才算续看）语义一致。
      if (widget.item.isLocalFile) {
        final localHash = widget.item.id.replaceFirst('local_', '');
        safeUnawaited(() async {
          try {
            final prefs = await SharedPreferences.getInstance();
            await prefs.setInt('local_resume_$localHash', 0);
          } catch (e) { AppLogger.warn('加载缩略图失败', data: {'error': e.toString()}); }
        }(), context: 'clearLocalResumeOnEnd(itemId:${widget.item.id})');
      }
    } catch (_) {
      // dispose 阶段 ProviderScope 已释放，忽略
    }
  }

  String _newPlaySessionId() =>
      'emb-flutter-${DateTime.now().microsecondsSinceEpoch}';

  /// 本地条目不上报服务端（判定收口在 [MediaItem.isLocalPlayback]）。
  bool _isLocalPlaybackItem() => widget.item.isLocalPlayback;

  void _reportPlaybackStart() {
    if (_hasStartedReported || _isLocalPlaybackItem()) return;
    _hasStartedReported = true;
    // 如果来自预加载会话，则复用其 playSessionId，保证预加载和播放使用同一个会话
    // 空字符串视为无效，生成新的会话 ID
    final preloadedId = widget.preloadedSession?.playSessionId;
    final sessionId = (preloadedId != null && preloadedId.isNotEmpty)
        ? preloadedId
        : _newPlaySessionId();
    _playSessionId = sessionId;
    _safeReport(
      () => _service.reportPlaybackStart(
        itemId: widget.item.id,
        mediaSourceId: widget.item.id,
        playSessionId: sessionId,
        playMethod: 'DirectPlay',
        serverUrl: _authServerUrl(),
        token: _authToken(),
      ),
      'reportPlaybackStart',
    );
  }

  void _startProgressTimer() {
    _progressTimer?.cancel();
    _progressTimer = Timer.periodic(_kProgressReportInterval, (_) {
      if (!mounted) return;
      _reportPlaybackProgress();
    });
  }

  void _safeReport(Future<void> Function() action, String operation) {
    // 本地条目不上报服务端（原因见 _isLocalPlaybackItem）；
    // 本方法只拦截服务端请求，各调用方后续的 MediaSession/缓存清理逻辑照常执行。
    if (_isLocalPlaybackItem()) return;
    safeUnawaited(
      action(),
      context: 'report:$operation(itemId:${widget.item.id})',
    );
  }

  Future<void> _openFullscreenPage() async {
    final success = await FullscreenNavigator.open(
      ref: ref,
      context: context,
      onExit: () {
        if (mounted) {
          ref.read(toolbarVisibilityProvider.notifier).show();
          ref.read(isFullscreenProvider.notifier).state = false;
          // 退出全屏后重新隐藏系统栏（全屏页 dispose 时会恢复 edgeToEdge）
          // feed 模式需要保持沉浸式
          SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
        }
      },
    );
    if (!success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('视频正在准备中，请稍后'),
          behavior: SnackBarBehavior.floating,
          duration: _kSnackBarDuration,
        ),
      );
    }
  }

  void _toggleControls() {
    if (_controlsVisible) {
      _hideControls();
    } else {
      _showControls();
    }
  }

  void _showControls() {
    _controlsHideTimer?.cancel();
    if (!mounted) return;
    setState(() => _controlsVisible = true);
    _controlsHideTimer = Timer(
        const Duration(seconds: _VideoPageItemState._controlsAutoHideSeconds),
        _hideControls);
  }

  void _hideControls() {
    _controlsHideTimer?.cancel();
    if (mounted) setState(() => _controlsVisible = false);
  }

  void _togglePlay() {
    // batch 29：统一控制句柄优先（MPV/VLC 引擎下 EXO controller 为 null/未初始化），
    // fallback EXO controller；与手势层/全屏页控制链路一致。
    final handle = ref.read(currentPlayerControlProvider);
    final controller = _videoController;
    try {
      if (handle != null) {
        if (handle.isPlaying) {
          handle.pause();
        } else {
          handle.play();
        }
      } else if (controller != null) {
        if (controller.value.isPlaying) {
          controller.pause();
        } else {
          controller.play();
        }
      } else {
        return;
      }
      final isPlaying =
          handle?.isPlaying ?? controller?.value.isPlaying ?? false;
      ref.read(isPlayingProvider.notifier).state = isPlaying;
      // 暂停时显示▶播放图标，不自动隐藏（用户需要点击恢复播放）
      if (!ref.read(isAutoPlayProvider)) {
        _centerButtonHideTimer?.cancel();
        if (mounted) setState(() => _centerButtonVisible = !isPlaying);
      }
    } catch (e) {
      AppLogger.warn('播放/暂停操作失败，controller 可能已释放',
          data: {'itemId': widget.item.id, 'error': e.toString()});
    }
  }

  Future<void> _shareItem() async {
    final item = widget.item;
    final url = item.playbackUrl;
    final String text;
    if (url != null && url.isNotEmpty) {
      text = '${item.title}\n$url\n（来自 EmbyTok）';
    } else {
      text = '${item.title}\n（来自 EmbyTok）';
    }
    try {
      await SharePlus.instance
          .share(ShareParams(text: text, subject: item.title));
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('分享失败: $e'), duration: _kSnackBarDuration),
        );
      }
    }
  }

  Future<void> _showDeleteConfirmDialog() async {
    final confirmed =
        await sheet_utils.showDeleteConfirmDialog(context, widget.item.title);
    if (!confirmed) return;

    // 本地文件：走与详情页一致的全套删除链路（删磁盘文件 + 清旁置/收藏/续播/首帧缓存）
    if (widget.item.isLocalFile) {
      final pathHash = widget.item.id.replaceFirst('local_', '');
      final deleted = await ref
          .read(localVideoProvider.notifier)
          .deleteByIds({pathHash});
      if (!mounted) return;
      if (deleted > 0) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text('已删除'), duration: _kSnackBarDuration));
        widget.onVideoEnded?.call();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text('删除失败'), duration: _kSnackBarDuration));
      }
      return;
    }

    // 提前获取认证信息并判空，避免 token 过期/丢失时强制断言崩溃
    final serverUrl = _authServerUrl();
    final token = _authToken();
    if (serverUrl == null || token == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('认证信息缺失，请重新登录后再试'),
            duration: _kSnackBarDuration,
          ),
        );
      }
      return;
    }
    try {
      await _service.deleteItem(
        itemId: widget.item.id,
        serverUrl: serverUrl,
        token: token,
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('已删除'), duration: _kSnackBarDuration));
        // 从视频列表中移除当前 item，避免用户反向滑回已删除的视频
        ref.read(videoListProvider.notifier).removeItem(widget.item.id);
        widget.onVideoEnded?.call();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('删除失败: $e'), duration: _kAnimationNormal),
        );
      }
    }
  }

  String _formatDuration(Duration duration) {
    if (duration.inSeconds <= 0) return '0:00';
    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60);
    final seconds = duration.inSeconds.remainder(60);
    if (hours >= 1) {
      return '$hours:${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
    }
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  // === 合并自 video_page_item_build.dart ===
  Widget _buildPage(BuildContext context) {
    final authState = ref.watch(authProvider);
    final embyServerUrl = authState.embyServerUrl;
    final token = authState.token;
    // batch 29：统一控制句柄（MPV/VLC 引擎下 EXO controller 不可用，feed 页控制走 handle）
    final controlHandle = ref.watch(currentPlayerControlProvider);
    final controlUsable =
        (_videoController != null && _videoController!.value.isInitialized) ||
            (controlHandle?.isReady ?? false);
    // 使用 select 仅监听当前 item 的就绪状态，避免其他 item 就绪状态变化时触发重建
    final isReady =
        ref.watch(videoReadyProvider.select((s) => s.contains(widget.item.id)));
    final isAutoPlay = ref.watch(isAutoPlayProvider);
    final toolbarVisible = ref.watch(toolbarVisibilityProvider);
    // 监听全屏状态：进入全屏时隐藏本页 UI 控件，但 VideoPlayer 保持渲染
    // 画面通过透明 FullscreenVideoPage 覆盖层显示，避免纹理释放/重新注册导致黑屏
    final isInFullscreen = ref.watch(isFullscreenProvider);
    // 监听全屏页的重试请求：ref.listen 必须在 build 中调用，
    // Riverpod 会自动管理订阅生命周期（initState 中调用会触发 debugDoingBuild 断言）
    ref.listen<String?>(videoRetryRequestProvider, (prev, next) {
      if (next != null && next == widget.item.id) {
        _videoPlayerKey.currentState?.retryInitialization();
        // 清除请求，避免重复触发
        ref.read(videoRetryRequestProvider.notifier).state = null;
      }
    });
    final scheme = Theme.of(context).colorScheme;
    // 沉浸式（immersiveSticky）下 MediaQuery.padding 会被系统置 0，
    // 但物理刘海 / 手势条仍存在，故用 SafeInsets 取物理避让值。
    final bottomPadding = SafeInsets.bottomOf(context);

    double rs(double base, [double maxScale = 1.7]) =>
        responsiveSize(context, base, maxScale);

    // 封面图 URL（用于唱片按钮）
    // 本地文件：从刮削缓存里取 TMDB 海报 URL
    String posterUrl =
        widget.item.primaryUrl(embyServerUrl: embyServerUrl, apiKey: token) ??
            '';
    if (widget.item.isLocalFile) {
      final pathHash = widget.item.id.replaceFirst('local_', '');
      final scraped = ref.read(localVideoProvider).scrapedMap[pathHash];
      final posterPath = scraped?.posterPath;
      if (posterPath != null && posterPath.isNotEmpty) {
        posterUrl = 'https://image.tmdb.org/t/p/w500$posterPath';
      }
    }
    final posterHeaders = widget.item.authHeaders(token);

    // ============ 主 Stack ============
    final content = Stack(
      fit: StackFit.expand,
      children: [
        // 骨架占位：视频未 ready 时显示渐变色块
        AnimatedContainer(
          duration: _kAnimationFast,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: isReady
                  ? [Colors.transparent, Colors.transparent]
                  : [scheme.surface.withValues(alpha: 0.7), scheme.surface],
            ),
          ),
        ),

        // 视频播放区（Gestures + VideoPlayer）
        // 全屏时 VideoPlayer 保持渲染，画面通过透明 FullscreenVideoPage 覆盖层显示，
        // 避免移除 VideoPlayer 后 Texture 无法重新注册导致黑屏
        // RepaintBoundary：视频渲染是独立图层，与控制层隔离，避免控制层状态变化触发视频重绘
        RepaintBoundary(
          child: AnimatedOpacity(
            opacity: isReady ? 1.0 : 0.0,
            duration: _kAnimationFast,
            curve: Curves.easeOut,
            child: GestureOverlay(
              controller: _videoController,
              item: widget.item,
              enableGestures: !_controlsVisible,
              onSingleTap: () {
                if (isAutoPlay) {
                  // 纯净模式：单击屏幕切换控制条显示/隐藏，与全屏页行为一致
                  // 用户可通过控制条暂停/播放、拖动进度、调节倍速、切换字幕等
                  _toggleControls();
                  _cleanActionsKey.currentState?.show();
                } else {
                  // 非纯净模式：单击切换播放/暂停
                  // 信息条始终可见，无需单击控制显隐
                  _togglePlay();
                }
              },
              child: VideoPlayerWidget(
                key: _videoPlayerKey,
                item: widget.item,
                isCurrentPage: widget.isCurrentPage,
                isLocal: widget.item.isLocalFile,
                embyServerUrl: embyServerUrl,
                token: token,
                preloadedController: widget.preloadedSession?.controller,
                startFromResumePosition: widget.startFromResumePosition,
                // MPV/VLC 引擎播放完成回调：与 EXO 的 pos>=dur 判定统一触发 ended 副作用（batch 27）。
                // 原实现未接此回调，MPV/VLC 播放完不会连播/清缓存/清续播。
                onPlaybackEnded: () {
                  if (!mounted || _providerCleaned) return;
                  if (!_hasNotifiedEnded) {
                    _hasNotifiedEnded = true;
                    _handlePlaybackEnded();
                  }
                },
                onControllerReleased: () {
                  // 修复：deactivate() 中已清理 Provider 状态，dispose 阶段不再重复清理。
                  // 避免 VideoPlayerWidget.dispose → _releaseCurrentController → 此回调
                  // 时 ref.read 访问已 deactivate 的 widget ancestor 导致断言失败。
                  if (_providerCleaned) return;
                  ref.read(videoReadyProvider.notifier).clear(widget.item.id);
                  // 关键修复：controller 被 VideoPlayerWidget 释放时，必须清除本组件的引用，
                  // 否则 _videoController 会指向已 dispose 的 controller，
                  // 导致 didUpdateWidget 中 _startPlaybackIfCurrent() 对已 dispose 的 controller
                  // 调用 play() 无效，视频无法播放。
                  // 同时移除 listener 避免对已 dispose 的 controller 持有 listener 造成泄漏。
                  if (!mounted) return;
                  final old = _videoController;
                  if (old != null) {
                    try {
                      old.removeListener(_onVideoChanged);
                    } catch (e) {
                      AppLogger.warn('移除视频控制器监听器失败',
                          data: {'error': e.toString()});
                    }
                    // 同步清除 currentVideoControllerProvider（如果持有相同引用）
                    // 否则 FullscreenNavigator.open 会拿到已 dispose 的 controller，
                    // 进入全屏页后 isControllerReady=false，导致黑屏
                    final current = ref.read(currentVideoControllerProvider);
                    if (current != null && identical(current, old)) {
                      ref.read(currentVideoControllerProvider.notifier).state =
                          null;
                    }
                  }
                  setState(() => _videoController = null);
                },
                onControllerReady: (c) {
                  // 异步回调中 setState 前必须检查 mounted，避免 widget 已销毁时抛异常
                  if (!mounted) return;
                  // 判断是否为新的 controller 实例（非当前持有的）
                  // 场景：首次初始化（_videoController==null）、controller 被释放后重新初始化、
                  // 用户切换画质后 _userInitiatedReinit 创建新 controller
                  final isNewController = !identical(_videoController, c);
                  // 切换 controller 前先移除旧 controller 上的 listener，
                  // 避免内存泄漏和旧 controller 状态变化时误触发 _onVideoChanged
                  if (isNewController && _videoController != null) {
                    _videoController!.removeListener(_onVideoChanged);
                  }
                  setState(() => _videoController = c);
                  ref
                      .read(videoReadyProvider.notifier)
                      .markReady(widget.item.id);
                  c.addListener(_onVideoChanged);
                  // 仅当前页启动播放上报/进度上报，避免相邻预加载页并发有声播放与重复上报
                  if (widget.isCurrentPage) {
                    // 如果是新 controller 实例，重置上报状态并重新上报
                    if (isNewController) {
                      // 先上报旧会话结束（如果之前有开始上报过）
                      if (_hasStartedReported && !_hasStoppedReported) {
                        _reportPlaybackStopped();
                      }
                      _hasStartedReported = false;
                      _hasStoppedReported = false;
                      _playSessionId = null;
                      _lastProgressReport =
                          DateTime.fromMicrosecondsSinceEpoch(0);
                    }
                    // _startPlaybackIfCurrent 现为 async（需等待服务端进度拉取与 seek），
                    // 此处为 controller 就绪回调上下文，使用 safeUnawaited fire-and-forget
                    safeUnawaited(
                      _startPlaybackIfCurrent(),
                      context:
                          'onControllerReady._startPlaybackIfCurrent(itemId:${widget.item.id})',
                    );
                  }
                },
              ),
            ),
          ),
        ),

        // 全屏时隐藏所有 UI 控件，VideoPlayer 保持渲染
        // 画面通过透明 FullscreenVideoPage 覆盖层显示
        if (!isInFullscreen) ...[
          // 中央播放/暂停按钮 —— 独立子组件，仅监听 isPlayingProvider 避免父组件过度重建
          // 非纯净模式：单击切换播放/暂停后显示，2秒后自动隐藏
          // 纯净模式：不显示（由 VideoControls 控制条操作）
          _CenterPlayButtonWrapper(
            controller: _videoController,
            handle: controlHandle,
            onPlay: _togglePlay,
            visible: _centerButtonVisible,
            isAutoPlay: isAutoPlay,
          ),

          // 倍速状态徽章
          if (_videoController != null &&
              _videoController!.value.isInitialized &&
              _videoController!.value.playbackSpeed > 1.0)
            SpeedBadge(speed: _videoController!.value.playbackSpeed),

          // 底部细线进度条：仅在全屏 / 纯净模式且控制条隐藏时显示（VideoControls 显示时有自己的进度条）
          if (_videoController != null &&
              _videoController!.value.isInitialized &&
              (isAutoPlay) &&
              !_controlsVisible)
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: ThinProgressBar(controller: _videoController!),
            ),

          // 控制层（VideoControls）：仅在无信息栏时显示（全屏 / 纯净模式），非全屏非纯净模式下信息栏已有进度条替代
          // batch 29：显示条件放宽为 controller 可用或统一句柄就绪（MPV/VLC 纯净模式控制条可用）
          if (controlUsable && isAutoPlay)
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: AnimatedOpacity(
                opacity: _controlsVisible ? 1.0 : 0.0,
                duration: Duration(milliseconds: _controlsVisible ? 200 : 300),
                child: IgnorePointer(
                  ignoring: !_controlsVisible,
                  child: VideoControls(
                    controller: _videoController,
                    handle: controlHandle,
                    subtitleTracks: widget.item.subtitleTracks,
                    onPrevEpisode: widget.onPrevEpisode,
                    onToggleFullscreen: _openFullscreenPage,
                    isInFullscreen: false,
                    compact: true,
                    onSeekStart: () {
                      _controlsHideTimer?.cancel();
                    },
                    onSeekEnd: () {
                      _controlsHideTimer?.cancel();
                      _controlsHideTimer = Timer(
                        const Duration(
                            seconds:
                                _VideoPageItemState._controlsAutoHideSeconds),
                        _hideControls,
                      );
                    },
                  ),
                ),
              ),
            ),
        ],

        // 底部渐变 + 标题/简介/类型标签（非纯净模式）
        if (!isAutoPlay && !isInFullscreen)
          _BottomInfoBar(
            item: widget.item,
            controller: _videoController,
            handle: controlHandle,
            isVisible: _isInfoVisible,
            bottomPadding: bottomPadding,
            onToggleFullscreen: _openFullscreenPage,
            onInfoTap: () =>
                sheet_utils.showVideoInfoSheet(context, widget.item),
            formatDuration: _formatDuration,
          ),

        // 右侧操作按钮（非纯净模式）
        if (!isAutoPlay && !isInFullscreen)
          _RightActionButtons(
            item: widget.item,
            controller: _videoController,
            handle: controlHandle,
            discRotation: _discRotation,
            posterUrl: posterUrl,
            posterHeaders: posterHeaders,
            toolbarVisible: toolbarVisible,
            bottomPadding: bottomPadding,
            onToggleFullscreen: _openFullscreenPage,
            onInfoTap: () =>
                sheet_utils.showVideoInfoSheet(context, widget.item),
            onDeleteTap: _showDeleteConfirmDialog,
            onShareTap: _shareItem,
            onCommentTap: () => showVideoCommentsSheet(
              context,
              widget.item.id,
              title: widget.item.title,
              year: widget.item.year,
              isTv:
                  widget.item.type == 'Series' || widget.item.type == 'Episode',
            ),
            onSpeedTap: () => sheet_utils.showSpeedControlPanel(
              context,
              _videoController,
              handle: ref.read(currentPlayerControlProvider),
            ),
            onSubtitleTap: () => sheet_utils.showSubtitleSelector(
                context, widget.item.subtitleTracks),
            onAudioTap: () => sheet_utils.showAudioTrackSelector(
                context, widget.item.audioTracks),
            onChapterTap: () => showChapterPicker(
              context: context,
              chapters: widget.item.chapters ?? [],
              onSeek: (seconds) {
                // batch 29：统一句柄优先，MPV/VLC 在线分支章节点击可跳转
                final target = Duration(milliseconds: (seconds * 1000).round());
                ref.read(currentPlayerControlProvider)?.seekTo(target);
                _videoController?.seekTo(target);
              },
            ),
            onWatchlistTap: () async {
              final notifier = ref.read(watchlistNotifierProvider.notifier);
              final localOverride = notifier.localOverride(widget.item.id);
              final current = localOverride ??
                  (widget.item.userData?.isWatchlisted ?? false);
              try {
                await notifier.toggle(widget.item, current);
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(current ? '已取消书签' : '已加入书签'),
                    duration: const Duration(seconds: 1),
                  ),
                );
              } catch (e) {
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('书签操作失败: $e')),
                );
              }
            },
          ),

        // 纯净模式：可拖动按钮组
        if (isAutoPlay && !isInFullscreen)
          Positioned.fill(
            child: LayoutBuilder(
              builder: (context, constraints) {
                return DraggableCleanActions(
                  key: _cleanActionsKey,
                  containerSize:
                      Size(constraints.maxWidth, constraints.maxHeight),
                  buttonWidth: rs(80, 2.0),
                  bottomSafeArea: bottomPadding + 80 + 16,
                  rightSafeArea: 16,
                  buttons: Container(
                    padding: const EdgeInsets.all(kSpacingMd),
                    decoration: BoxDecoration(
                      color: scheme.surface.withValues(alpha: 0.4),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // 只保留纯净模式开关，移除倍速按钮等其他功能
                        AutoPlayButton(),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),

        // 顶部操作区：全屏模式下控制条已有退出按钮，无需额外入口

        // NextUp 自动播放提示条和下一集按钮已移除
        // 用户需要手动滑动切换到下一个视频

        // 播放信息 OSD（多播放器 PRD：显示引擎/编码/分辨率/HDR，设置开关控制）
        PlaybackInfoOsd(item: widget.item),
      ],
    );

    // 使用 PopScope：保持 Widget 树结构稳定，仅属性变化
    // 全屏现在由 FullscreenVideoPage 独立承载，本页 _isFullscreen 永远 false
    return PopScope(
      canPop: true,
      child: Semantics(
        label: '视频播放区域，双击点赞此视频',
        child: Container(
          color: null,
          child: content,
        ),
      ),
    );
  }
}

/// 中央播放按钮包装器：仅监听 isPlayingProvider，避免父组件因播放状态变化而整体重建
///
/// 将 [CenterPlayButton] 的显示逻辑拆分到独立 [ConsumerWidget]，
/// 这样 isPlayingProvider 状态变化时只重建本组件，不会触发 [VideoPageItem] 重建。
class PlaybackShell extends ConsumerStatefulWidget {
  // 数据源标识，用于观看统计，默认 'feed'

  const PlaybackShell({
    super.key,
    required this.item,
    this.items = const [],
    required this.onBack,
    this.source = 'feed',
  });
  final MediaItem item; // 当前播放的视频
  final List<MediaItem> items; // 视频列表（可选）
  final VoidCallback onBack; // 返回回调
  final String source;

  @override
  ConsumerState<PlaybackShell> createState() => _PlaybackShellState();
}
