import 'package:flutter_test/flutter_test.dart';
import 'package:embytok_flutter/utils/responsive.dart';

void main() {
  group('responsiveGridColumns 响应式列数', () {
    test('窄屏（< 360）降一列，且不低于 2 列', () {
      expect(responsiveGridColumns(320, 3), 2);
      expect(responsiveGridColumns(320, 4), 3);
      // 基准为 2 时 clamp 到下限 2
      expect(responsiveGridColumns(320, 2), 2);
    });

    test('常规宽度（360–480）保持基准列数', () {
      expect(responsiveGridColumns(360, 3), 3);
      expect(responsiveGridColumns(400, 3), 3);
      expect(responsiveGridColumns(400, 2), 2);
      expect(responsiveGridColumns(480, 3), 3);
    });

    test('大屏（> 480）升一列', () {
      expect(responsiveGridColumns(600, 3), 4);
      expect(responsiveGridColumns(600, 2), 3);
      expect(responsiveGridColumns(600, 4), 5);
    });

    test('断点边界：360 与 480 归为常规区间', () {
      expect(responsiveGridColumns(359, 3), 2);
      expect(responsiveGridColumns(481, 3), 4);
    });
  });
}
