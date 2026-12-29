// 纯净模式下的可拖动按钮区组件
// 初始位置：屏幕右下角（受 bottomSafeArea 和 rightSafeArea 约束）
//
// PR #71：自动隐藏
// - 视频开始播放 4 秒后自动隐藏，保持 UI 纯净
// - 视频暂停 / 控制条显示 / 单击屏幕时重新显示
// - 用户拖动按钮后保留显示（不再自动隐藏，让用户看清新位置）
//
// 纯净模式（isAutoPlay=true）行为：
// - 初始状态隐藏，用户单击屏幕或触摸按钮区域时显示
// - 显示后使用长延迟（10秒）自动隐藏，保持纯净体验
// - 纯净模式下不允许拖动按钮（onPointerDown 仅显示，不记录 pointer）
// - 用户可通过显示的 AutoPlayButton 退出纯净模式

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../providers/providers.dart';
import '../../utils/constants.dart';

class DraggableCleanActions extends ConsumerStatefulWidget {
  const DraggableCleanActions({
    super.key,
    required this.containerSize,
    required this.buttonWidth,
    required this.buttons,
    this.bottomSafeArea = 100,
    this.rightSafeArea = 16,
    this.autoHideAfter = const Duration(seconds: 4),
  });
  final Size containerSize;
  final double buttonWidth;
  final Widget buttons;
  final double bottomSafeArea; // 底部安全区（导航栏 + 手势条 + 边距）
  final double rightSafeArea; // 右侧安全区（边距）
  /// 自动隐藏延迟。传 [Duration.zero] 禁用自动隐藏（永久可见）。
  final Duration autoHideAfter;

  @override
  DraggableCleanActionsState createState() => DraggableCleanActionsState();
}

class DraggableCleanActionsState extends ConsumerState<DraggableCleanActions> {
  late Offset _offset;
  Offset? _startPointer;
  Offset? _startOffset;
  bool _isDragging = false;
  double _dragDistance = 0.0;
  // PR #71：auto-hide 状态
  bool _isHidden = false;
  // 用户是否已经拖动过；拖动后停止 auto-hide 让用户看清新位置
  bool _userInteracted = false;
  Timer? _autoHideTimer;
  // PR #74：纯净模式缓存（由 ref.listen 在 build 中同步）
  // 用缓存字段避免在 show()/hide() 中直接 ref.read（State 中拿 ref 不安全）
  bool _isAutoPlay = false;

  static const double _kDragThreshold = 10.0;
  static const double _kScaleFactor = 1.1;
  final GlobalKey _buttonsKey = GlobalKey();
  double _measuredHeight = 140.0;

  @override
  void initState() {
    super.initState();
    _offset = Offset(
      widget.containerSize.width - widget.buttonWidth - widget.rightSafeArea,
      widget.containerSize.height - _measuredHeight - widget.bottomSafeArea,
    );
    // 纯净模式下初始状态应立即隐藏，避免首次 build 时短暂显示
    final isAutoPlayInitial = ref.read(isAutoPlayProvider);
    if (isAutoPlayInitial) {
      _isHidden = true;
      _isAutoPlay = true;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _measureHeight();
      if (!isAutoPlayInitial) {
        _scheduleAutoHide();
      }
    });
  }

  @override
  void didUpdateWidget(covariant DraggableCleanActions oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.containerSize != widget.containerSize) {
      setState(() {
        _offset = Offset(
          _offset.dx
              .clamp(0.0, widget.containerSize.width - widget.buttonWidth),
          _offset.dy.clamp(0.0, widget.containerSize.height - _measuredHeight),
        );
      });
    }
    if (oldWidget.buttons != widget.buttons) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _measureHeight();
      });
    }
    // autoHideAfter 配置变化时重启定时器
    if (oldWidget.autoHideAfter != widget.autoHideAfter) {
      _scheduleAutoHide();
    }
  }

  void _measureHeight() {
    final context = _buttonsKey.currentContext;
    if (context == null || !mounted) return;
    final size = context.size;
    if (size == null) return;
    if ((size.height - _measuredHeight).abs() > 0.5) {
      setState(() {
        _measuredHeight = size.height;
        _offset = Offset(
          _offset.dx
              .clamp(0.0, widget.containerSize.width - widget.buttonWidth),
          _offset.dy.clamp(0.0, widget.containerSize.height - _measuredHeight),
        );
      });
    }
  }

  /// 结束/取消拖动时清理拖动态（PointerUp 与 PointerCancel 共用）
  void _resetDragState() {
    _startPointer = null;
    _startOffset = null;
    if (_isDragging) setState(() => _isDragging = false);
    _dragDistance = 0.0;
  }

  @override
  void dispose() {
    _autoHideTimer?.cancel();
    super.dispose();
  }

  /// 调度自动隐藏（PR #71）
  ///
  /// 规则：
  /// - 拖动过的按钮组不再自动隐藏
  /// - autoHideAfter = Duration.zero 表示禁用
  /// - 纯净模式下使用更长延迟（10秒），给用户足够时间操作但保持纯净体验
  void _scheduleAutoHide() {
    _autoHideTimer?.cancel();
    if (_userInteracted) return;
    if (widget.autoHideAfter == Duration.zero) return;
    final delay = _isAutoPlay
        ? const Duration(seconds: 10) // 纯净模式：长延迟，便于操作后回归纯净
        : widget.autoHideAfter;
    _autoHideTimer = Timer(delay, () {
      if (!mounted) return;
      setState(() => _isHidden = true);
    });
  }

  /// 外部触发显示（视频暂停 / 控制条显示 / 单击屏幕时调用）
  ///
  /// 显示后按当前 [autoHideAfter] 重新调度隐藏。
  /// 纯净模式下也调度自动隐藏（使用更长延迟），保持纯净体验。
  void show() {
    if (!mounted) return;
    if (_isHidden) {
      setState(() => _isHidden = false);
    }
    _scheduleAutoHide();
  }

  /// 外部触发立即隐藏
  void hide() {
    if (!mounted) return;
    _autoHideTimer?.cancel();
    if (!_isHidden) {
      setState(() => _isHidden = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    // PR #74：纯净模式缓存同步
    // ref.watch 触发当前 build 并返回最新值，无需额外 ref.listen
    _isAutoPlay = ref.watch(isAutoPlayProvider);
    final scheme = Theme.of(context).colorScheme;
    return Stack(
      children: [
        AnimatedPositioned(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
          left: _offset.dx,
          top: _offset.dy,
          child: AnimatedOpacity(
            // PR #71：用 _isHidden 控制淡入淡出
            opacity: _isHidden ? 0.0 : 1.0,
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOut,
            child: Listener(
              onPointerDown: (event) {
                if (_isAutoPlay) {
                  // 纯净模式：允许显示按钮以便用户关闭纯净模式，但不允许拖动
                  // 用户触摸按钮区域时，按钮显示出来，用户可以点击 AutoPlayButton 退出
                  _autoHideTimer?.cancel();
                  if (_isHidden) {
                    setState(() => _isHidden = false);
                  }
                  _scheduleAutoHide();
                  return;
                }
                _startPointer = event.localPosition;
                _startOffset = _offset;
                _dragDistance = 0.0;
                // PR #71：用户开始交互，停止 auto-hide 并强制显示
                _userInteracted = true;
                _autoHideTimer?.cancel();
                if (_isHidden) {
                  setState(() => _isHidden = false);
                }
              },
              onPointerMove: (event) {
                final startPointer = _startPointer;
                final startOffset = _startOffset;
                if (startPointer == null || startOffset == null) return;
                final delta = event.localPosition - startPointer;
                _dragDistance = delta.distance;

                if (!_isDragging && _dragDistance > _kDragThreshold) {
                  setState(() => _isDragging = true);
                }

                if (_isDragging) {
                  setState(() {
                    double newX = startOffset.dx + delta.dx;
                    double newY = startOffset.dy + delta.dy;
                    newX = newX.clamp(
                        0.0, widget.containerSize.width - widget.buttonWidth);
                    newY = newY.clamp(
                        0.0, widget.containerSize.height - _measuredHeight);
                    _offset = Offset(newX, newY);
                  });
                }
              },
              onPointerUp: (_) => _resetDragState(),
              // 指针被系统抢占取消时同样清理拖动态，避免下次拖动延续旧起点
              onPointerCancel: (_) => _resetDragState(),
              child: IgnorePointer(
                // 隐藏时不接收点击，避免透明区域拦截手势
                ignoring: _isDragging || _isHidden,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  transform: Matrix4.identity()
                    ..scaleByDouble(_isDragging ? _kScaleFactor : 1.0, _isDragging ? _kScaleFactor : 1.0, _isDragging ? _kScaleFactor : 1.0, 1.0),
                  child: Container(
                    key: _buttonsKey,
                    width: widget.buttonWidth,
                    padding: const EdgeInsets.only(right: kSpacingLg),
                    alignment: Alignment.centerRight,
                    decoration: _isDragging
                        ? BoxDecoration(
                            boxShadow: [
                              BoxShadow(
                                color: scheme.onSurface.withValues(alpha: 0.25),
                                blurRadius: 12,
                                spreadRadius: 2,
                              ),
                            ],
                          )
                        : null,
                    child: widget.buttons,
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
