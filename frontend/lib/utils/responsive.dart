// 响应式适配工具：按屏幕宽度计算网格列数、大屏限宽等。
// 纯函数，不依赖 BuildContext，便于单测与复用。

/// 窄屏宽度断点（dp）：小于该值网格降一列。
const double kNarrowScreenWidth = 360.0;

/// 大屏宽度断点（dp）：大于该值网格升一列。
const double kWideScreenWidth = 480.0;

/// 大屏下列内容允许的最大宽度（dp）：超过后居中限宽，避免卡片被拉到很宽。
const double kMaxContentWidth = 720.0;

/// 竖屏网格按屏宽返回列数。
///
/// - [baseColumns] 为常规宽度下的基准列数；
/// - 窄屏（< [kNarrowScreenWidth]）降一列，大屏（> [kWideScreenWidth]）升一列；
/// - 返回列数不低于 2，避免网格塌成单列。
///
/// 各网格的 childAspectRatio 固定，列数变化只改变每格宽度，
/// SliverGrid 会按比例重算行高，不会产生横向溢出。
int responsiveGridColumns(double width, int baseColumns) {
  if (width < kNarrowScreenWidth) {
    return (baseColumns - 1).clamp(2, 99);
  }
  if (width > kWideScreenWidth) {
    return baseColumns + 1;
  }
  return baseColumns;
}
