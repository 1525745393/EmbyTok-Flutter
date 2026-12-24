/// 本地文件夹源挂载目录解析回归测试（O-2 口径收口）
///
/// 缺陷：paths/path 拆分合并曾在列表副标题、路径清单、换目录、加文件夹、
/// 浏览扫描、service 扫描六处手写，口径易分叉。收口到模型 [dirPathsFromConfig]，
/// 统一：paths（逗号分隔）优先，回退旧单目录 path，去重保序，过滤空白段。
library;

import 'package:flutter_test/flutter_test.dart';

import 'package:embytok_flutter/models/file_source.dart';

void main() {
  group('dirPathsFromConfig 挂载目录解析', () {
    test('仅旧单目录 path 时回退为单条', () {
      expect(dirPathsFromConfig({'path': '/Movies/A'}), ['/Movies/A']);
    });

    test('paths 逗号分隔拆分为多条并过滤空白段', () {
      expect(
        dirPathsFromConfig({'paths': '/Movies/A, /Movies/B,,'}),
        ['/Movies/A', '/Movies/B'],
      );
    });

    test('paths 优先，path 作为补充且不重复', () {
      expect(
        dirPathsFromConfig({'paths': '/Movies/A', 'path': '/Movies/A'}),
        ['/Movies/A'],
      );
      expect(
        dirPathsFromConfig({'paths': '/Movies/A', 'path': '/Movies/B'}),
        ['/Movies/A', '/Movies/B'],
      );
    });

    test('去重保序，重复目录只保留首次出现', () {
      expect(
        dirPathsFromConfig({'paths': '/A, /B, /A'}),
        ['/A', '/B'],
      );
    });

    test('空配置返回空列表', () {
      expect(dirPathsFromConfig(const {}), isEmpty);
      expect(dirPathsFromConfig({'path': '  '}), isEmpty);
    });
  });

  test('FileSource.dirPaths 与模型纯函数一致', () {
    const src = FileSource(
      id: 'd1',
      type: FileSourceType.localDir,
      name: '收藏',
      config: {'paths': '/A,/B', 'path': '/C'},
    );
    expect(src.dirPaths, ['/A', '/B', '/C']);
  });
}
