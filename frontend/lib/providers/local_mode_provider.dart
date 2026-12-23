import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../utils/constants.dart';
import '../utils/logger.dart';

/// 本地媒体库模式开关（P0）
///
/// true 表示用户选择了"本地媒体库"入口，无需登录 Emby 服务器。
/// 路由守卫据此视为已登录状态；首页媒体库 Tab 显示 LocalVideoView。
/// 开关持久化到 SP，App 重启后自动恢复，避免每次重开都要重新进入本地模式。
class LocalModeNotifier extends StateNotifier<bool> {
  LocalModeNotifier() : super(false) {
    _load();
  }

  // 用户是否已主动切换：启动期 _load() 异步读回未完成前，
  // 若用户已主动 set，迟到的读回不得再用旧值覆盖当前选择（启动竞态）。
  bool _settled = false;

  Future<void> _load() async {
    try {
      final sp = await SharedPreferences.getInstance();
      if (!_settled) state = sp.getBool(kStorageKeyLocalMode) ?? false;
    } catch (e) {
      AppLogger.warn('本地模式开关读取失败', data: {'error': e.toString()});
    }
  }

  /// 更新开关并持久化；false 时移除键而非存 false，与"未设置"口径一致。
  Future<void> set(bool value) async {
    _settled = true;
    state = value;
    try {
      final sp = await SharedPreferences.getInstance();
      if (value) {
        await sp.setBool(kStorageKeyLocalMode, true);
      } else {
        await sp.remove(kStorageKeyLocalMode);
      }
    } catch (e) {
      AppLogger.warn('本地模式开关持久化失败', data: {'error': e.toString()});
    }
  }
}

final localModeProvider =
    StateNotifierProvider<LocalModeNotifier, bool>((ref) => LocalModeNotifier());
