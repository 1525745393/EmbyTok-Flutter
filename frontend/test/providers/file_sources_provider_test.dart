/// FileSourcesNotifier 加载兜底测试
///
/// P3-13：SP 脏 JSON / 版本不匹配时回退默认本地源，不抛异常导致默认源也不插入。

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:embytok_flutter/providers/file_sources_provider.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<ProviderContainer> _containerWith(Map<String, Object> sp) async {
    SharedPreferences.setMockInitialValues(sp);
    final container = ProviderContainer();
    // 触发 _load() 并等待异步加载完成
    container.read(fileSourcesProvider.notifier);
    await Future.delayed(const Duration(milliseconds: 20));
    return container;
  }

  test('空 SP 回退仅默认本地源', () async {
    final c = await _containerWith({});
    final sources = c.read(fileSourcesProvider);
    expect(sources, hasLength(1));
    expect(sources.first.id, 'local_default');
    c.dispose();
  });

  test('脏 JSON 不抛异常并回退默认本地源', () async {
    final c = await _containerWith({'file_sources_v1': '{这不是合法 JSON'});
    final sources = c.read(fileSourcesProvider);
    expect(sources.any((s) => s.id == 'local_default'), isTrue);
    c.dispose();
  });

  test('合法列表解析后补齐缺失的默认本地源', () async {
    final c = await _containerWith({
      'file_sources_v1':
          '[{"id":"dir_1","type":"localDir","name":"我的文件夹",'
          '"config":{"mediaType":"short"},"enabled":true}]',
    });
    final sources = c.read(fileSourcesProvider);
    expect(sources.any((s) => s.id == 'dir_1'), isTrue);
    expect(sources.any((s) => s.id == 'local_default'), isTrue);
    c.dispose();
  });
}
