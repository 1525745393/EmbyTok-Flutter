// 退出应用公共流程：根级页面（视频 HomeScaffold / 音乐 MainView）在栈底收到
// 系统返回手势/返回键时统一调用——先弹退出确认，确认后释放视频控制器池再退出。
//
// 抽为单一实现，避免根级两个页面各自维护一套对话框 + 释放 + SystemNavigator.pop 链路。

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/providers.dart';

/// 弹出退出确认框；用户确认后释放视频控制器池并退出应用。
///
/// 取消或页面已卸载时不做任何退出动作。
Future<void> confirmAndExitApp(BuildContext context, WidgetRef ref) async {
  final scheme = Theme.of(context).colorScheme;

  final shouldExit = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      backgroundColor: scheme.surface,
      title: const Text('退出应用？'),
      content: const Text('确定要退出吗？'),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(false),
          child: Text('取消', style: TextStyle(color: scheme.onSurface)),
        ),
        ElevatedButton(
          onPressed: () => Navigator.of(dialogContext).pop(true),
          style: ElevatedButton.styleFrom(
            backgroundColor: scheme.primary,
            foregroundColor: scheme.onPrimary,
          ),
          child: const Text('退出'),
        ),
      ],
    ),
  );

  // 对话框返回后检查 context 是否仍然有效
  if (!context.mounted) return;

  if (shouldExit == true) {
    // 主动释放视频控制器池，避免 SystemNavigator.pop() 回收时序与
    // FeedView.dispose() 中的批量 dispose 叠加导致 OOM
    try {
      await ref.read(videoPoolProvider).disposeAll();
    } catch (_) {
      // 操作失败不影响主流程，静默处理
    }
    // 让出一帧给 GC 和 native texture 回收
    await Future<void>.delayed(Duration.zero);
    if (context.mounted) {
      SystemNavigator.pop();
    }
  }
}
