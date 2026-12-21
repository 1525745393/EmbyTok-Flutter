/// SMB 端口解析回归测试（P3-11）
///
/// 覆盖：空回退默认 445；合法端口（含首尾空格）通过；非数字、0、越界（>65535、负数）
/// 一律返回 null，由表单层提示"端口非法"，避免静默回退 445。
library;

import 'package:flutter_test/flutter_test.dart';

import 'package:embytok_flutter/views/local/file_source_edit_view.dart';

void main() {
  group('resolveSmbPort 端口解析', () {
    test('空串回退默认 445', () {
      expect(resolveSmbPort(''), 445);
      expect(resolveSmbPort('   '), 445);
    });

    test('合法端口通过，首尾空格被裁剪', () {
      expect(resolveSmbPort('445'), 445);
      expect(resolveSmbPort(' 139 '), 139);
      expect(resolveSmbPort('65535'), 65535);
      expect(resolveSmbPort('1'), 1);
    });

    test('非数字 / 小数返回 null', () {
      expect(resolveSmbPort('abc'), isNull);
      expect(resolveSmbPort('12.5'), isNull);
      expect(resolveSmbPort('445a'), isNull);
    });

    test('越界端口返回 null：0、负数、超过 65535', () {
      expect(resolveSmbPort('0'), isNull);
      expect(resolveSmbPort('-1'), isNull);
      expect(resolveSmbPort('65536'), isNull);
      expect(resolveSmbPort('70000'), isNull);
    });
  });
}
