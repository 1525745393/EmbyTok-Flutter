/// 亮/暗主题 ColorScheme 稳健性回归测试
///
/// 背景：
/// - 颜色常量、系统栏 overlay 图标方向已由 colors_test / system_overlay_style_test 覆盖。
/// - 本文件补缺口：buildLightTheme / buildDarkTheme 生成的 ThemeData 中，
///   关键语义色（primary/onPrimary/surface/onSurface/...）成对存在、
///   brightness 对齐、脚手架背景取自 surface；常用控件在亮暗两套主题下
///   泵入不抛布局或样式异常。
library;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:embytok_flutter/theme/app_theme.dart';

void main() {
  group('ColorScheme 语义色成对与 brightness 对齐', () {
    test('亮色主题：brightness=light，关键语义色可取', () {
      final theme = buildLightTheme();
      final scheme = theme.colorScheme;

      expect(scheme.brightness, Brightness.light);
      expect(theme.scaffoldBackgroundColor, scheme.surface);

      for (final color in [
        scheme.primary,
        scheme.onPrimary,
        scheme.primaryContainer,
        scheme.onPrimaryContainer,
        scheme.surface,
        scheme.onSurface,
        scheme.outline,
      ]) {
        expect(color, isA<Color>());
      }
    });

    test('暗色主题：brightness=dark，关键语义色可取', () {
      final theme = buildDarkTheme();
      final scheme = theme.colorScheme;

      expect(scheme.brightness, Brightness.dark);
      expect(theme.scaffoldBackgroundColor, scheme.surface);

      for (final color in [
        scheme.primary,
        scheme.onPrimary,
        scheme.primaryContainer,
        scheme.onPrimaryContainer,
        scheme.surface,
        scheme.onSurface,
        scheme.outline,
      ]) {
        expect(color, isA<Color>());
      }
    });

    test('onSurface 前景色亮度方向随主题翻转', () {
      final light = buildLightTheme().colorScheme;
      final dark = buildDarkTheme().colorScheme;

      // 亮色前景偏深、暗色前景偏浅（onSurface 亮度方向相反）
      expect(light.onSurface.computeLuminance(), lessThan(0.5));
      expect(dark.onSurface.computeLuminance(), greaterThan(0.5));
    });
  });

  group('常用控件在亮/暗主题下泵入无异常', () {
    Widget sampleHome() => Scaffold(
          body: ListView(
            children: [
              const Card(
                child: ListTile(
                  leading: Icon(Icons.movie),
                  title: Text('样例标题'),
                  subtitle: Text('样例副标题'),
                ),
              ),
              FilledButton(onPressed: () {}, child: const Text('按钮')),
              const Icon(Icons.music_note),
            ],
          ),
        );

    testWidgets('亮色主题下控件布局/样式正常', (tester) async {
      await tester.pumpWidget(
        MaterialApp(theme: buildLightTheme(), home: sampleHome()),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });

    testWidgets('暗色主题下控件布局/样式正常', (tester) async {
      await tester.pumpWidget(
        MaterialApp(theme: buildDarkTheme(), home: sampleHome()),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  });
}
