/// AppPreferencesService.resetAllSettings 回归测试
///
/// 验证：
/// - 重置设置清理播放器引擎 / 外观 / 均衡器 / 调试代理等设置类 key
/// - 保留账户凭据、观看历史等用户数据 key（不应被重置误删）
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:embytok_flutter/utils/app_preferences.dart';

void main() {
  setUpAll(() {
    TestWidgetsFlutterBinding.ensureInitialized();
  });

  test('resetAllSettings 清除设置类新纳入 key，保留账户/历史 key', () async {
    SharedPreferences.setMockInitialValues({
      // 播放器引擎设置
      'player_default_engine': 'mpv',
      'player_third_party_fallback': false,
      'player_mpv_hwdec': 'hard',
      'player_mpv_cache_size': 64,
      'player_mpv_force_ass_style': true,
      // 外观
      'notchAvoidance': false,
      // 音乐均衡器
      'syno_eq_enabled': false,
      'syno_eq_levels_mb': '[1, 2]',
      // 调试代理
      'test_mode_proxy': '192.168.1.100:8888',
      // 媒体库-本地流选中源
      'local_feed_source_id': 'local-src-1',
      // 应保留：观看历史 / 会话凭据
      'embytok_history': '[]',
      'embytok_session_x': 'token',
    });

    await const AppPreferencesService().resetAllSettings();

    final sp = await SharedPreferences.getInstance();

    // 设置类 key 已被清除
    expect(sp.getString('player_default_engine'), isNull);
    expect(sp.getBool('player_third_party_fallback'), isNull);
    expect(sp.getString('player_mpv_hwdec'), isNull);
    expect(sp.getInt('player_mpv_cache_size'), isNull);
    expect(sp.getBool('player_mpv_force_ass_style'), isNull);
    expect(sp.getBool('notchAvoidance'), isNull);
    expect(sp.getBool('syno_eq_enabled'), isNull);
    expect(sp.getString('syno_eq_levels_mb'), isNull);
    expect(sp.getString('test_mode_proxy'), isNull);
    expect(sp.getString('local_feed_source_id'), isNull);

    // 用户数据 key 保留
    expect(sp.getString('embytok_history'), '[]');
    expect(sp.getString('embytok_session_x'), 'token');
  });
}
