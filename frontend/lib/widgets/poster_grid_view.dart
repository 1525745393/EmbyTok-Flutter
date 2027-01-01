import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../models/models.dart';
import '../providers/providers.dart';
import '../utils/app_preferences.dart' show FeedType, ViewMode;
import '../utils/image_cache_manager.dart';
import '../utils/logger.dart';
import '../widgets/loading_state_card.dart';
import '../widgets/empty_state_card.dart';
import '../widgets/tv_focusable.dart';
import '../utils/constants.dart';
import '../utils/responsive.dart';

// 网格布局常量：定位计算与 GridView delegate 共用，避免两处数值漂移
const int _gridCrossAxisCount = 3;
const double _gridChildAspectRatio = 0.65;
const double _gridCrossAxisSpacing = 8.0;
const double _gridMainAxisSpacing = 8.0;
const double _gridPadding = kSpacingSm;

/// 海报墙视图：网格布局展示视频缩略图
/// 参考 EmbyX 实现：
/// - 3列网格布局
/// - 顶部 Header 显示媒体库名、总数、换一批按钮、分页控件
/// - 支持分页导航（上一页/下一页）
class PosterGridView extends ConsumerStatefulWidget {

  const PosterGridView({super.key, this.scrollController});
  final ScrollController? scrollController;

  @override
  ConsumerState<PosterGridView> createState() => _PosterGridViewState();
}

class _PosterGridViewState extends ConsumerState<PosterGridView> {
  // 已滚动的目标 ID（避免重复滚动到同一位置）
  String? _lastScrolledPlayingId;
  // 上次滚动时的 gridItems 引用（用于检测 gridItems 是否被换了一批）
  List<MediaItem>? _lastScrolledGridItems;
  // 上次 viewMode 是否为 grid（用于检测"hidden → visible"切换）
  bool _wasGridVisible = false;

  @override
  void initState() {
    super.initState();
    // 首帧后：若初始就是 grid 视图，强制触发一次定位滚动
    // 原因：grid view 在 IndexedStack 中如果从一开始就是 visible，
    // 第一次 build 时 _scrollToPlayingId 同步执行，controller 可能尚未 attach
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final viewMode = ref.read(viewModeProvider);
      if (viewMode == ViewMode.grid) {
        _wasGridVisible = true;
        _resetAndTryScroll(reason: 'initState/postFrame');
      }
    });
  }

  // 重置去重状态并重试滚动
  // 触发时机：grid view 从 hidden 变 visible 时（IndexedStack 切换）
  // 原因：grid view 在 IndexedStack 中 hidden 时 GridView 不渲染，
  // controller 没 attach，之前 _scrollToPlayingId 帧轮询 30 次后会放弃
  // 切回 visible 时必须重新触发，否则用户看不到定位
  void _resetAndTryScroll({required String reason}) {
    _lastScrolledPlayingId = null;
    _lastScrolledGridItems = null;
    final playingId = ref.read(playbackStateProvider).id;
    if (playingId != null && playingId.isNotEmpty) {
      AppLogger.debug('网格：重置去重并重试滚动',
          data: {'reason': reason, 'itemId': playingId});
      _scrollToPlayingId(playingId);
    }
  }

  // 滚动到当前正在播放的视频位置
  // 设计：feed 切回 grid 时，gridItems 已包含 playbackStateProvider 指示的当前在播视频。
  // 这里只需在 gridItems 中找到它并滚动到对应位置。
  // 路径：feed.onPageChanged → playbackStateProvider → 本视图 watch → 滚动。
  void _scrollToPlayingId(String playingId) {
    final controller = widget.scrollController;
    if (controller == null) return;

    // 帧轮询：等待 controller attach
    if (!controller.hasClients) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _scrollToPlayingId(playingId);
      });
      return;
    }

    // ★ 关键：gridItems 引用变化时，重置去重状态
    // 场景：用户在 grid 点了"换一批"(shuffleRandom) → gridItems 引用变了
    // 此时 _lastScrolledPlayingId 跟 playingId 相同（都是当前在播视频 id），
    // 但 gridItems 内容已变，必须允许重新滚动
    final gridItems = ref.read(videoListProvider).gridItems;
    if (!identical(_lastScrolledGridItems, gridItems)) {
      _lastScrolledGridItems = gridItems;
      _lastScrolledPlayingId = null;
    }

    if (_lastScrolledPlayingId == playingId) return; // 已经处理过

    final targetIndex = gridItems.indexWhere((item) => item.id == playingId);
    if (targetIndex < 0) {
      // gridItems 中暂无目标
      AppLogger.debug('网格定位：目标不在 gridItems，等待更新', data: {'itemId': playingId});
      return;
    }

    _lastScrolledPlayingId = playingId;
    _scrollToGridIndex(targetIndex);
  }

  // 滚动到网格中指定索引位置（3列布局，居中对齐）
  // 使用帧轮询等待 controller attach，确保 GridView 构建完成后再执行滚动
  void _scrollToGridIndex(int indexInGrid, {int retryCount = 0}) {
    final controller = widget.scrollController;
    if (controller == null) return;

    if (retryCount > 30) return; // 最多等待约1.5秒

    if (!controller.hasClients) {
      // GridView 还未构建完成，等待下一帧重试
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          _scrollToGridIndex(indexInGrid, retryCount: retryCount + 1);
        }
      });
      return;
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !controller.hasClients) return;

      final viewportWidth = MediaQuery.of(context).size.width;
      final viewportHeight = controller.position.viewportDimension;
      final crossAxisCount = responsiveGridColumns(
        viewportWidth,
        _gridCrossAxisCount,
      );

      final availableWidth =
          viewportWidth - _gridPadding * 2 -
          (crossAxisCount - 1) * _gridCrossAxisSpacing;
      final itemWidth = availableWidth / crossAxisCount;
      final itemHeight = itemWidth / _gridChildAspectRatio;
      final rowHeight = itemHeight + _gridMainAxisSpacing;
      final row = indexInGrid ~/ crossAxisCount;

      final targetTop = _gridPadding + row * rowHeight;
      final scrollOffset = targetTop - (viewportHeight / 2) + (itemHeight / 2);

      final maxScroll = controller.position.maxScrollExtent;
      final safeOffset = scrollOffset.clamp(0.0, maxScroll);

      controller.animateTo(
        safeOffset,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final videoState = ref.watch(videoListProvider);
    final gridItems = videoState.gridItems;
    final selectedLibraries = ref.watch(selectedLibrariesProvider);
    // 全局"当前在播"信号源：用于定位 + 高亮回显
    final playingId = ref.watch(playbackStateProvider.select((s) => s.id));
    // 视图模式：用于检测 grid view 从 hidden → visible
    final viewMode = ref.watch(viewModeProvider);
    final isGridVisible = viewMode == ViewMode.grid;

    // ★ 关键：grid view 从 hidden 变 visible 时重置去重状态
    // 原因：grid view 在 IndexedStack 中 hidden 时 GridView 不渲染，
    // controller 没 attach，之前 _scrollToPlayingId 帧轮询 30 次后会放弃
    // 切到 visible 时必须重新触发，否则用户看不到定位
    if (isGridVisible && !_wasGridVisible) {
      _wasGridVisible = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _resetAndTryScroll(reason: 'hidden→visible');
      });
    } else if (!isGridVisible && _wasGridVisible) {
      _wasGridVisible = false;
    }

    if (gridItems.isEmpty && videoState.isLoading) {
      return const LoadingStateCard(title: '加载中...');
    }
    if (gridItems.isEmpty) {
      // 网格空态提供「返回视频流」入口：未选库/无视频时顶部工具栏与网格 Header
      // 都不渲染，避免被困在网格形态、回不到视频流首页（与 feed 空态文案对齐）。
      final noLibrary = selectedLibraries.isEmpty;
      return EmptyStateCard(
        icon: noLibrary ? Icons.library_add_outlined : Icons.movie_outlined,
        title: noLibrary ? '还没有选择视频媒体库' : '暂无视频',
        subtitle: noLibrary
            ? '可在设置 → 视频库 → 视频流使用 中选择'
            : '请选择其他媒体库',
        actionLabel: '返回视频流',
        onAction: () =>
            ref.read(viewModeProvider.notifier).setMode(ViewMode.feed),
      );
    }

    // 定位到当前正在播放的视频（feed 切回 grid 时由 video_list_provider 已加载对应页）
    if (playingId != null && playingId.isNotEmpty) {
      _scrollToPlayingId(playingId);
    }

    // 响应式列数：窄屏降列、大屏升列，与定位行高计算口径一致。
    final crossAxisCount = responsiveGridColumns(
      MediaQuery.sizeOf(context).width,
      _gridCrossAxisCount,
    );

    final totalCount = videoState.totalCount;
    final countStr = totalCount > 999 ? '999+' : '$totalCount';

    // 计算分页信息（直接从 state 计算，确保 UI 响应式更新）
    const gridPageSize = 150;
    final gridStartIndex = videoState.gridStartIndex;
    final currentPage =
        totalCount > 0 ? (gridStartIndex ~/ gridPageSize) + 1 : 1;
    final totalPages = totalCount > 0 ? (totalCount / gridPageSize).ceil() : 1;
    final hasPrevPage = currentPage > 1;
    final hasNextPage = currentPage < totalPages;

    // 获取媒体库名称
    String libraryName = '全部视频';
    if (videoState.feedType == FeedType.favorites) {
      libraryName = '收藏夹';
    } else if (selectedLibraries.isNotEmpty) {
      final firstLib = selectedLibraries.first;
      libraryName = firstLib.name;
    }

    // 判断是否显示分页控件（仅单库模式且多页时显示）
    final showPager = selectedLibraries.length == 1 && totalPages > 1;

    return Column(
      children: [
        // 顶部 Header：媒体库名 + 总数 + 换一批 + 分页控件
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: kSpacingMd, vertical: kSpacingSm),
          decoration: BoxDecoration(
            color: scheme.surface.withValues(alpha: 0.5),
            border: Border(
              bottom:
                  BorderSide(color: scheme.onSurface.withValues(alpha: 0.1)),
            ),
          ),
          child: SafeArea(
            bottom: false,
            child: Row(
              children: [
                // 媒体库名称（可压缩省略，避免长库名挤占徽章/分页控件）
                Flexible(
                  child: Text(
                    libraryName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: scheme.onSurface,
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                // 总数 + 换一批按钮
                Material(
                  color: scheme.onSurface.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () {
                      // 换一批：随机获取 150 条
                      ref.read(videoListProvider.notifier).shuffleRandom();
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: kSpacingSm, vertical: kSpacingXs),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            countStr,
                            style: TextStyle(
                              color: scheme.primary.withValues(alpha: 0.7),
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Icon(
                            Icons.auto_awesome,
                            size: 14,
                            color: scheme.onSurface.withValues(alpha: 0.7),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const Spacer(),
                // 视图切换按钮
                IconButton(
                  onPressed: () {
                    ref.read(viewModeProvider.notifier).setMode(ViewMode.feed);
                  },
                  icon: Icon(
                    Icons.phone_android,
                    color: scheme.onSurface.withValues(alpha: 0.7),
                    size: 20,
                  ),
                  padding: EdgeInsets.zero,
                  constraints:
                      const BoxConstraints(minWidth: 40, minHeight: 40),
                  tooltip: '切换到视频流',
                ),
                // 分页控件：仅在单库模式且多页时显示
                if (showPager) ...[
                  // 上一页按钮
                  IconButton(
                    onPressed: hasPrevPage
                        ? () => ref.read(videoListProvider.notifier).prevPage()
                        : null,
                    icon: Icon(
                      Icons.chevron_left,
                      color: hasPrevPage
                          ? scheme.onSurface.withValues(alpha: 0.7)
                          : scheme.onSurface.withValues(alpha: 0.3),
                    ),
                    iconSize: 20,
                    padding: EdgeInsets.zero,
                    constraints:
                        const BoxConstraints(minWidth: 40, minHeight: 40),
                    tooltip: '上一页',
                  ),
                  // 页码显示
                  Text(
                    '$currentPage/$totalPages',
                    style: TextStyle(
                      color: scheme.onSurface,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  // 下一页按钮
                  IconButton(
                    onPressed: hasNextPage
                        ? () => ref.read(videoListProvider.notifier).nextPage()
                        : null,
                    icon: Icon(
                      Icons.chevron_right,
                      color: hasNextPage
                          ? scheme.onSurface.withValues(alpha: 0.7)
                          : scheme.onSurface.withValues(alpha: 0.3),
                    ),
                    iconSize: 20,
                    padding: EdgeInsets.zero,
                    constraints:
                        const BoxConstraints(minWidth: 40, minHeight: 40),
                    tooltip: '下一页',
                  ),
                ],
              ],
            ),
          ),
        ),
        // 网格内容
        Expanded(
          child: GridView.builder(
            controller: widget.scrollController,
            padding: const EdgeInsets.all(_gridPadding),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: crossAxisCount,
              childAspectRatio: _gridChildAspectRatio,
              crossAxisSpacing: _gridCrossAxisSpacing,
              mainAxisSpacing: _gridMainAxisSpacing,
            ),
            itemCount:
                gridItems.length + (videoState.hasMore && !showPager ? 1 : 0),
            itemBuilder: (context, index) {
              if (index >= gridItems.length) {
                return Center(
                    child: CircularProgressIndicator(color: scheme.primary));
              }
              final item = gridItems[index];
              return _PosterCard(
                key: Key(item.id),
                item: item,
                isPlaying: item.id == playingId, // 标记"当前正在播"高亮
              );
            },
          ),
        ),
      ],
    );
  }
}

/// 单个海报卡片
class _PosterCard extends ConsumerWidget {

  const _PosterCard({
    super.key,
    required this.item,
    this.isPlaying = false,
  });
  final MediaItem item;
  // 是否为当前正在播放的视频（用于回显高亮）
  final bool isPlaying;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final authState = ref.watch(authProvider);
    final thumbnailUrl =
        item.thumbnailUrlWithAuth(authState.embyServerUrl, authState.token);

    return TvFocusable(
      onTap: () {
        // PR #76：grid 跳 feed 时同步跳到用户点的视频
        // 解决"有正在播放 + 换库 + grid 点 video"场景下跳错的 bug
        // 之前 setItemsFromGrid + setMode(feed) + context.go 三步分开，
        // 依赖 widget.initialItemId 变化触发 _waitForInitialItemToLoad，
        // 但 setMode 触发的 build 中 initialId 可能还没更新（context.go 时序）
        // 现在 setItemsFromGridAndJumpTo 显式触发 feedViewPageJumpRequestProvider，
        // FeedView.initState 中 listen 这个 provider，强制 jumpToPage(targetIndex)
        ref.read(videoListProvider.notifier).setItemsFromGridAndJumpTo(item.id);
        // 切换到 feed 模式（让 PageView 渲染新 items）
        ref.read(viewModeProvider.notifier).setMode(ViewMode.feed);
        // 路由透传 initialId（保持 _waitForInitialItemToLoad 逻辑一致）
        context.go('/?initialId=${Uri.encodeComponent(item.id)}');
      },
      borderRadius: 8,
      borderWidth: isPlaying ? 3 : 2,
      // isPlaying 时显示醒目边框
      borderColor: isPlaying ? scheme.primary : null,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (thumbnailUrl != null && thumbnailUrl.isNotEmpty)
              CachedNetworkImage(
                imageUrl: thumbnailUrl,
                cacheManager: AppImageCacheManager.thumbnail,
                fit: BoxFit.cover,
                httpHeaders: item.authHeaders(authState.token),
                memCacheWidth: 400,
                placeholder: (_, __) => _coverPlaceholder(scheme),
                errorWidget: (_, __, ___) =>
                    _coverPlaceholder(scheme, icon: Icons.broken_image_outlined),
              )
            else
              _coverPlaceholder(scheme),
            // "正在播放"角标：左上角小播放图标
            if (isPlaying)
              Positioned(
                left: 6,
                top: 6,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: scheme.primary,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.play_arrow, size: 10, color: scheme.onPrimary),
                      const SizedBox(width: 2),
                      Text(
                        '播放中',
                        style: TextStyle(
                          color: scheme.onPrimary,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            // 底部渐变 + 标题
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: Container(
                padding: const EdgeInsets.all(kSpacingSm),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                    colors: [
                      scheme.surface.withValues(alpha: 0.75),
                      Colors.transparent,
                    ],
                  ),
                ),
                child: Text(
                  item.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                      color: scheme.onSurface,
                      fontSize: 13,
                      fontWeight: FontWeight.w500),
                ),
              ),
            ),
            // 继续观看进度条：当有播放位置时在底部显示细粉色条
            if (item.hasProgress)
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: LinearProgressIndicator(
                  value: item.progressPercent,
                  minHeight: 3,
                  backgroundColor: scheme.onSurface.withValues(alpha: 0.15),
                  valueColor: AlwaysStoppedAnimation<Color>(scheme.primary),
                ),
              ),
          ],
        ),
      ),
    );
  }

  /// 封面占位/错误兜底：主题底色 + 居中图标，与 PosterCard 口径一致
  Widget _coverPlaceholder(ColorScheme scheme,
      {IconData icon = Icons.movie_outlined}) {
    return Container(
      color: scheme.surfaceContainerHighest,
      child: Center(
        child: Icon(icon, size: 32, color: scheme.outline),
      ),
    );
  }
}
