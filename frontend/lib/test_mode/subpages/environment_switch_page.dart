// 环境切换：临时覆盖 ApiClient baseUrl，不写入正式服务器列表
// 退出测试模式或重启 App 后自动恢复原配置

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../providers/providers.dart';
import '../../services/emby_server_api.dart';
import '../test_env_provider.dart';
import '../../utils/constants.dart';

const _kTestEnvKey = 'test_mode_override_base_url';

class EnvironmentSwitchPage extends ConsumerStatefulWidget {
  const EnvironmentSwitchPage({super.key});

  @override
  ConsumerState<EnvironmentSwitchPage> createState() => _EnvironmentSwitchPageState();
}

class _EnvironmentSwitchPageState extends ConsumerState<EnvironmentSwitchPage> {
  static const _presets = [
    ['正式', ''],
    ['开发', 'http://192.168.1.100:8096'],
    ['测试', 'http://test.emby.example.com:8096'],
  ];

  late TextEditingController _customController;
  String _current = '';

  @override
  void initState() {
    super.initState();
    _customController = TextEditingController();
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _current = prefs.getString(_kTestEnvKey) ?? '';
      _customController.text = _current;
    });
  }

  Future<void> _apply(String url) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kTestEnvKey, url);
    // 作用于全局真实 ApiClient（batch153-F1）：此前 new 孤儿实例，切换对实际请求链无效
    (ref.read(mediaServerApiProvider) as EmbyServerApi)
        .apiClient
        .setBaseUrl(url);
    // 更新全局 provider，触发红色横幅显示
    ref.read(testEnvOverrideProvider.notifier).state =
        url.isEmpty ? null : url;
    setState(() => _current = url);
  }

  @override
  void dispose() {
    _customController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('环境切换')),
      body: ListView(
        children: [
          const Padding(
            padding: EdgeInsets.all(kSpacingLg),
            child: Text(
              '临时覆盖 ApiClient baseUrl，不写入正式服务器列表。\n'
              '设置后重启 App 继续生效；点"正式"或应用空地址即恢复默认（batch153-F6）。',
              style: TextStyle(color: Colors.grey, fontSize: 12),
            ),
          ),
          RadioGroup<String>(
            groupValue: _current,
            onChanged: (v) => _apply(v ?? ''),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final p in _presets)
                  RadioListTile<String>(
                    title: Text(p[0]),
                    subtitle: Text(p[1].isEmpty ? '（恢复默认）' : p[1]),
                    value: p[1],
                  ),
              ],
            ),
          ),
          const Divider(),
          Padding(
            padding: const EdgeInsets.all(kSpacingLg),
            child: TextField(
              controller: _customController,
              decoration: const InputDecoration(
                labelText: '自定义地址',
                hintText: 'http://host:port',
                border: OutlineInputBorder(),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: kSpacingLg),
            child: ElevatedButton(
              onPressed: () => _apply(_customController.text.trim()),
              child: const Text('应用自定义地址'),
            ),
          ),
        ],
      ),
    );
  }
}
