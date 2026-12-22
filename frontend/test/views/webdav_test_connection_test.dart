/// WebDAV 测试连接纯参数分支回归测试（O-U13）
///
/// 覆盖不联网即可判定的前置校验：空 / 空白地址直接返回错误文案，不发起网络探测。
/// 网络可达、认证失败、超时等分支依赖真实 HTTP 链路，与 SMB 测试连接口径一致，
/// 不在单测内 mock 覆盖（NOT RUN，静态核查）。
library;

import 'package:flutter_test/flutter_test.dart';

import 'package:embytok_flutter/services/webdav_scanner.dart';

void main() {
  group('WebdavScanner.testConnection 前置校验', () {
    test('空地址返回错误文案，不发起探测', () async {
      final err = await WebdavScanner.testConnection(url: '');
      expect(err, '请填写 WebDAV 地址');
    });

    test('纯空白地址 trim 后视为空，返回错误文案', () async {
      final err = await WebdavScanner.testConnection(url: '   ');
      expect(err, '请填写 WebDAV 地址');
    });
  });
}
