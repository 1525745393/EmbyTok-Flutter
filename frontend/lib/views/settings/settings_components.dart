// 设置页通用组件（从 settings_view.dart 拆分，纯搬移无行为变化）
//
// 设置项的通用 Tile 构建：点击型 / 开关型 / 信息型 / 帮助按钮 / 媒体库
// chip 展示。常量值与原 settings_view.dart 保持一致的私有副本。

import 'package:flutter/material.dart';

import '../../models/models.dart' show Library;
import '../../utils/constants.dart';

const double _kFontSizeBody = 13;
const double _kFontSizeLarge = 15;
const double _kTileIconContainerSize = 36.0;
const double _kTileIconContainerRadius = 8.0;
const double _kTileIconContainerBgAlpha = 0.12;
const double _kTileIconSize = 20.0;
const double _kTileSubtitleAlpha = 0.8;

Widget settingsRuleSectionDivider(ColorScheme scheme) {
  return Divider(
    height: 1,
    indent: 20,
    endIndent: 20,
    color: scheme.outlineVariant.withValues(alpha: 0.4),
  );
}

/// 服务器/账户分组标签（batch126：从 settings_view 提取为共享函数，
/// 设置页「音乐库」分区与登录页「服务器与账户」区块共用，避免两套实现）
Widget buildServerGroupLabel(
  BuildContext context,
  IconData icon,
  String label,
) {
  final scheme = Theme.of(context).colorScheme;
  return Padding(
    padding: const EdgeInsets.fromLTRB(20, 12, 20, 2),
    child: Row(
      children: [
        Icon(icon, size: 15, color: scheme.onSurfaceVariant),
        const SizedBox(width: 6),
        Text(
          label,
          style: TextStyle(
            fontSize: kFontSizeBodySmall,
            fontWeight: FontWeight.w600,
            color: scheme.onSurfaceVariant,
          ),
        ),
      ],
    ),
  );
}

Widget settingsLibrarySelectionTile({
  required IconData icon,
  Color? iconColor,
  required String title,
  required List<Library> libraries,
  required bool favoritesMode,
  String favoritesLabel = '收藏夹',
  required VoidCallback onTap,

  /// 媒体库 chip 点击回调（快捷移除单个数据源，如 null 则 chips 只读）
  ValueChanged<String>? onChipTap,

  /// 帮助文本：非空时在 trailing 显示帮助按钮，点击弹出详细说明
  String? helpText,
}) {
  return Builder(builder: (context) {
    final scheme = Theme.of(context).colorScheme;
    final chips = <Widget>[
      if (favoritesMode)
        settingsLibraryChip(
          label: favoritesLabel,
          icon: Icons.star,
          color: scheme.primary,
          background: scheme.primaryContainer,
        ),
      if (!favoritesMode)
        for (final lib in libraries)
          settingsTapChip(
            onTap: onChipTap == null ? null : () => onChipTap(lib.id),
            chip: settingsLibraryChip(
              label: lib.name,
              icon: settingsLibraryTypeIcon(lib.type),
              color: scheme.onSurfaceVariant,
              background: scheme.surfaceContainerHighest,
            ),
          ),
      if (!favoritesMode && libraries.isEmpty)
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 2),
          child: Text(
            '未选择',
            style: TextStyle(
              color: scheme.onSurfaceVariant.withValues(alpha: 0.7),
              fontSize: _kFontSizeBody,
            ),
          ),
        ),
    ];
    return ListTile(
      leading:
          settingsIconContainer(icon: icon, color: iconColor ?? scheme.primary),
      title: Text(
        title,
        style: TextStyle(color: scheme.onSurface, fontSize: _kFontSizeLarge),
      ),
      subtitle: Padding(
        padding: const EdgeInsets.only(top: 6),
        child: Wrap(
          spacing: 6,
          runSpacing: 6,
          children: chips,
        ),
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          settingsHelpButton(helpText: helpText, title: title),
          Icon(Icons.chevron_right, color: scheme.onSurfaceVariant),
        ],
      ),
      onTap: onTap,
    );
  });
}

IconData settingsLibraryTypeIcon(String type) {
  switch (type.toLowerCase()) {
    case 'movies':
    case 'movie':
      return Icons.movie_outlined;
    case 'tvshows':
    case 'tvshow':
    case 'series':
      return Icons.live_tv_outlined;
    case 'music':
      return Icons.music_note_outlined;
    default:
      return Icons.folder_outlined;
  }
}

Widget settingsTapChip({
  required VoidCallback? onTap,
  required Widget chip,
}) {
  return onTap == null
      ? chip
      : GestureDetector(
          onTap: onTap,
          child: chip,
        );
}

Widget settingsLibraryChip({
  required String label,
  required IconData icon,
  required Color color,
  required Color background,
}) {
  return Container(
    padding: const EdgeInsets.symmetric(
        horizontal: kSpacingSm, vertical: kSpacingXs),
    decoration: BoxDecoration(
      color: background,
      borderRadius: BorderRadius.circular(12),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 13, color: color),
        const SizedBox(width: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: kFontSizeBodySmall,
            color: color,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    ),
  );
}

Widget settingsTapTile({
  required IconData icon,
  Color? iconColor,
  required String title,
  String? subtitle,
  required VoidCallback onTap,

  /// 帮助文本：非空时在 trailing 显示帮助按钮，点击弹出详细说明
  String? helpText,
}) {
  return Builder(builder: (context) {
    final scheme = Theme.of(context).colorScheme;
    // 系统字号放大时（≥1.3x）leading 图标 + trailing（帮助按钮 + 箭头）会把标题列
    // 压到约 95dp：实测 320×568@1.3x 标题折 2 行、副标题折 4 行，360×800@2.0x 更差。
    // 此时收窄左右留白，并省掉冗余的 chevron（整行本就可点），把宽度让给文字。
    final largeText = MediaQuery.textScalerOf(context).scale(_kFontSizeLarge) >=
        _kFontSizeLarge * 1.3;
    return ListTile(
      contentPadding:
          largeText ? const EdgeInsets.symmetric(horizontal: kSpacingSm) : null,
      horizontalTitleGap: largeText ? kSpacingSm : null,
      leading:
          settingsIconContainer(icon: icon, color: iconColor ?? scheme.primary),
      title: Text(
        title,
        style: TextStyle(color: scheme.onSurface, fontSize: _kFontSizeLarge),
      ),
      subtitle: subtitle != null
          ? Text(
              subtitle,
              style: TextStyle(
                color: scheme.onSurfaceVariant
                    .withValues(alpha: _kTileSubtitleAlpha),
                fontSize: _kFontSizeBody,
              ),
            )
          : null,
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          settingsHelpButton(helpText: helpText, title: title),
          if (!largeText)
            Icon(Icons.chevron_right, color: scheme.onSurfaceVariant),
        ],
      ),
      onTap: onTap,
    );
  });
}

Widget settingsSwitchTile({
  required IconData icon,
  Color? iconColor,
  required String title,
  String? subtitle,
  required bool value,
  required ValueChanged<bool> onChanged,

  /// 帮助文本：非空时在 trailing 显示帮助按钮，点击弹出详细说明
  String? helpText,
}) {
  return Builder(builder: (context) {
    final scheme = Theme.of(context).colorScheme;
    return ListTile(
      leading:
          settingsIconContainer(icon: icon, color: iconColor ?? scheme.primary),
      title: Text(
        title,
        style: TextStyle(color: scheme.onSurface, fontSize: _kFontSizeLarge),
      ),
      subtitle: subtitle != null
          ? Text(
              subtitle,
              style: TextStyle(
                color: scheme.onSurfaceVariant
                    .withValues(alpha: _kTileSubtitleAlpha),
                fontSize: _kFontSizeBody,
              ),
            )
          : null,
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          settingsHelpButton(helpText: helpText, title: title),
          Switch(
            value: value,
            onChanged: onChanged,
            activeThumbColor: scheme.primary,
          ),
        ],
      ),
    );
  });
}

Widget settingsInfoTile({
  required IconData icon,
  Color? iconColor,
  required String title,
  String? subtitle,

  /// 帮助文本：非空时在 trailing 显示帮助按钮，点击弹出详细说明
  String? helpText,

  /// 可选点击回调；传入后整个 tile 可点击（帮助按钮仍独立响应）
  VoidCallback? onTap,

  /// 自定义 trailing（覆盖帮助按钮）
  Widget? trailing,
}) {
  return Builder(builder: (context) {
    final scheme = Theme.of(context).colorScheme;
    return ListTile(
      onTap: onTap,
      leading:
          settingsIconContainer(icon: icon, color: iconColor ?? scheme.primary),
      title: Text(
        title,
        style: TextStyle(color: scheme.onSurface, fontSize: _kFontSizeLarge),
      ),
      subtitle: subtitle != null
          ? Text(
              subtitle,
              style: TextStyle(
                color: scheme.onSurfaceVariant
                    .withValues(alpha: _kTileSubtitleAlpha),
                fontSize: _kFontSizeBody,
              ),
            )
          : null,
      trailing:
          trailing ?? settingsHelpButton(helpText: helpText, title: title),
    );
  });
}

Widget settingsHelpButton({
  required String? helpText,
  required String title,
}) {
  if (helpText == null || helpText.isEmpty) {
    return const SizedBox.shrink();
  }
  return Builder(builder: (context) {
    final scheme = Theme.of(context).colorScheme;
    return IconButton(
      icon: Icon(Icons.help_outline, size: 19, color: scheme.onSurfaceVariant),
      tooltip: '帮助',
      // 触控目标 ≥44×44（原 34 + VisualDensity.compact 实测只有 40×40）；
      // 去掉 compact 才不会把约束再缩 8dp，视觉仍靠 19px 图标保持紧凑
      constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
      padding: EdgeInsets.zero,
      onPressed: () => settingsShowHelp(context, title, helpText),
    );
  });
}

void settingsShowHelp(BuildContext context, String title, String helpText) {
  final scheme = Theme.of(context).colorScheme;
  showModalBottomSheet<void>(
    context: context,
    backgroundColor: scheme.surfaceContainerHigh,
    isScrollControlled: true,
    builder: (context) => SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.7,
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.help_outline, size: 22, color: scheme.primary),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      title,
                      style: TextStyle(
                        color: scheme.onSurface,
                        fontSize: kFontSizeBodyLarge,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: Icon(Icons.close,
                        size: 20, color: scheme.onSurfaceVariant),
                    tooltip: '关闭',
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              SelectableText(
                helpText,
                style: TextStyle(
                  color: scheme.onSurfaceVariant,
                  fontSize: kFontSizeBodyMedium,
                  height: 1.6,
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

Widget settingsIconContainer({required IconData icon, required Color color}) {
  return Container(
    width: _kTileIconContainerSize,
    height: _kTileIconContainerSize,
    decoration: BoxDecoration(
      color: color.withValues(alpha: _kTileIconContainerBgAlpha),
      borderRadius: BorderRadius.circular(_kTileIconContainerRadius),
    ),
    child: Icon(icon, color: color, size: _kTileIconSize),
  );
}
