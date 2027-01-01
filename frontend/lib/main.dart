import 'dart:async';
import 'utils/colors.dart';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:media_kit/media_kit.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'app.dart';
import 'services/api_client.dart';
import 'utils/logger.dart';
import 'utils/constants.dart';

/// 应用启动入口
/// - 预初始化日志系统，避免首次 WARN/ERROR 日志触发惰性 I/O
/// - 设置 Flutter 内置图片缓存的最大容量，避免长时间浏览导致 OOM
/// - 加载全局证书校验配置（P0-1）
/// - 初始化 Riverpod 状态管理
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // 初始化 MPV 引擎（多播放器 PRD 第三阶段）
  // 包 try-catch：原生库加载失败不阻塞 App 启动，回退到 ExoPlayer
  try {
    MediaKit.ensureInitialized();
  } catch (e) {
    // MPV 初始化失败不影响基本功能
    debugPrint('MediaKit init failed: $e');
  }
  await AppLogger.init();
  // 记录启动会话信息（App 版本、运行模式），导出日志时自动附带
  try {
    final info = await PackageInfo.fromPlatform();
    AppLogger.logSessionStart(appVersion: info.version);
  } catch (_) {
    // 版本信息获取失败不阻塞启动
  }
  // P0-1：加载全局 SSL 证书校验配置（允许自签名证书）
  // 必须在任何 ApiClient 实例创建之前调用
  await ApiClient.loadGlobalSettings();
  // 限制 Flutter 内置图片缓存：最多 50 张，总大小不超过 30MB
  // 这是防止长时间滑动 feed 视图导致图片内存积累的关键优化
  // - 512MB heap 限制的设备需更保守，避免 OOM
  // - 配合各组件的 memCacheWidth 限制图片解码尺寸，进一步降低占用
  if (!kIsWeb) {
    PaintingBinding.instance.imageCache
      ..maximumSize = 50
      ..maximumSizeBytes = 30 * 1024 * 1024; // 30MB
  }
  // 全面屏手势适配：冷启动第一帧之前（AnnotatedRegion 还没挂上时），
  // 先把系统栏背景设为透明、状态栏图标设为 light，避免启动闪黑/白。
  // 真正的"跟随主题切换"由 app.dart 的 AnnotatedRegion 在首帧后接管。
  if (!kIsWeb) {
    // 手机 App 默认锁定竖屏：主界面各页面为竖屏单列布局，跟随传感器转横屏
    // 会出现左右大片留白。全屏播放页内部会自行覆盖横屏偏好，退出时 dispose
    // 恢复回竖屏（见 fullscreen_video_page），此处仅为冷启动默认方向。
    SystemChrome.setPreferredOrientations(const [
      DeviceOrientation.portraitUp,
    ]);
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
        systemNavigationBarColor: Colors.transparent,
        systemNavigationBarIconBrightness: Brightness.light,
        systemNavigationBarDividerColor: Colors.transparent,
      ),
    );
  }

  // 全局异常兜底：release 模式下未捕获异常不再直接闪退。
  // 视频播放链路（ExoPlayer 平台通道、解码器错误等）存在少量
  // 未被 catch 的异步/平台异常路径，若无兜底会导致整个 App 闪退。
  // 兜底策略：记录日志 + 跳过该帧（build 异常用灰屏替代），App 继续运行。
  FlutterError.onError = (details) {
    FlutterError.presentError(details);
    AppLogger.error('Flutter 未捕获异常',
        error: details.exception, stackTrace: details.stack);
  };
  PlatformDispatcher.instance.onError = (error, stack) {
    AppLogger.error('Platform 未捕获异常', error: error, stackTrace: stack);
    return true; // 已处理，不终止 App
  };

  // 构建错误时显示友好界面而非红屏/灰屏
  ErrorWidget.builder = (details) {
    AppLogger.error('Widget 构建失败',
        error: details.exception, stackTrace: details.stack);
    return const Material(
      color: imagePlaceholderBackground,
      child: Center(
        child: Padding(
          padding: EdgeInsets.all(kSpacingXl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.error_outline, color: Colors.white54, size: 48),
              SizedBox(height: 16),
              Text(
                '页面渲染出现问题',
                style: TextStyle(color: Colors.white70, fontSize: 16),
              ),
              SizedBox(height: 8),
              const Text(
                '请返回上一页重试',
                style: const TextStyle(color: Colors.white38, fontSize: 13),
              ),
            ],
          ),
        ),
      ),
    );
  };

  runZonedGuarded(
    () => runApp(const ProviderScope(child: EmbyTokApp())),
    (error, stackTrace) {
      AppLogger.error('Zone 未捕获异步异常',
          error: error, stackTrace: stackTrace);
    },
  );
}
