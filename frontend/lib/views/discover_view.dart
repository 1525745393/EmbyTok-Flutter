// 发现页（PRD：视频库首页顶栏「发现」）
//
// 按用户设置的 Emby 合集（BoxSet）、类型（Genres）与标签（Tags）展示发现内容。
// - 顶部：AppBar + 「编辑发现」按钮（跳设置选择）
// - 主体：网格展示已选类型/标签/合集下的影片（合并去重）
// - 未配置任何来源：引导空态，点击去设置
// - 点击影片 → 进入播放页（整列表传入，可上下滑刷视频）
// - 「上次看到」标记：读取播放页位置记忆，标记上次观看的视频

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../models/models.dart';
import '../providers/providers.dart';
import '../utils/playback_position_memory.dart';
import '../widgets/empty_state_card.dart';
import '../widgets/error_state_card.dart';
import '../widgets/poster_card.dart';
import '../widgets/resume_play_banner.dart';
import '../widgets/skeleton_loading.dart';
import '../utils/constants.dart';

// 网格布局常量：滚动定位与 GridView delegate 共用，避免两处数值漂移
const double _discoverGridSpacing = 8.0;
const double _discoverGridMaxExtent = 160.0;
// 与主流海报墙（poster_grid_view）宽高比对齐
const double _discoverGridAspectRatio = 0.65;

class DiscoverView extends ConsumerStatefulWidget {
  const DiscoverView({super.key});

  @override
  ConsumerState<DiscoverView> createState() => _DiscoverViewState();
}

class _DiscoverViewState extends ConsumerState<DiscoverView> {
  /// 本列表上次观看的视频 id（位置记忆标记）
  String? _lastWatchedId;

  /// 已定位过的列表签名（防止浏览中 rebuild 反复拉回）
  String? _lastScrolledSignature;

  /// 已定位过的视频 id
  String? _lastScrolledId;

  /// 网格滚动控制器（用于定位到上次观看的视频）
  final ScrollController _gridController = ScrollController();

  /// 位置记忆读取在途标志：防止高频 rebuild 并发堆叠多个异步读
  bool _lastWatchedLoading = false;

  @override
  void dispose() {
    _gridController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final state = ref.watch(discoverProvider);

    // 异步读取「上次看到」标记：每次 build 都重读，从播放页返回
    // （State 存活）时也能拿到最新记忆；读取结果与当前值相同则不
    // setState，不会触发重建循环
    _scheduleLoadLastWatched(state.items);

    return Scaffold(
      backgroundColor: scheme.surface,
      appBar: AppBar(
        title: const Text('发现'),
        backgroundColor: scheme.surface,
        actions: [
          TextButton.icon(
            onPressed: () => context.push('/settings'),
            icon: const Icon(Icons.tune, size: 18),
            label: const Text('编辑发现'),
          ),
        ],
      ),
      body: SafeArea(child: _buildBody(context, ref, state)),
    );
  }

  void _scheduleLoadLastWatched(List<MediaItem> items) {
    if (items.isEmpty || _lastWatchedLoading) return;
    final signature = items.first.id;
    _lastWatchedLoading = true;
    Future.microtask(() async {
      String? id;
      try {
        id = await PlaybackPositionMemory.lastWatchedItemId(
          source: 'discover',
          listSignature: signature,
        );
      } finally {
        _lastWatchedLoading = false;
      }
      if (!mounted) return;
      final isNewSignature = signature != _lastScrolledSignature;
      if (isNewSignature || id != _lastWatchedId) {
        setState(() => _lastWatchedId = id);
      }
      // 仅列表签名变化（首次进入/切换数据源/刷新）或上次观看视频变化
      // （从播放页返回）时滚动定位，避免浏览中任何 rebuild 反复把用户
      // 拉回旧位置打断浏览。
      if (id != null && (isNewSignature || id != _lastScrolledId)) {
        _lastScrolledSignature = signature;
        _lastScrolledId = id;
        _scrollToLastWatched(items, id);
      }
    });
  }

  /// 网格滚动定位：把上次观看的视频滚动到视口内（优先估算偏移粗定位，
  /// 目标卡片构建后 ensureVisible 精确居中），便于用户一眼看到角标。
  void _scrollToLastWatched(List<MediaItem> items, String id) {
    final index = items.indexWhere((i) => i.id == id);
    if (index < 0) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_gridController.hasClients) return;
      final position = _gridController.position;
      // 宽度取 MediaQuery 屏宽；纵向视口高度才是 viewportDimension（主轴方向）
      final viewportWidth = MediaQuery.of(context).size.width;
      final viewportHeight = position.viewportDimension;
      // 与 GridView 配置保持一致：padding 8、间距 8、maxCrossAxisExtent 160、比例 0.65
      const padding = kSpacingSm;
      const spacing = _discoverGridSpacing;
      const maxExtent = _discoverGridMaxExtent;
      const aspectRatio = _discoverGridAspectRatio;
      final contentWidth = viewportWidth - padding * 2;
      final cols = ((contentWidth + spacing) / (maxExtent + spacing)).ceil();
      final cellWidth = (contentWidth - spacing * (cols - 1)) / cols;
      final cellHeight = cellWidth / aspectRatio;
      final row = index ~/ cols;
      final target = row * (cellHeight + spacing);

      final viewport = viewportHeight;
      final current = position.pixels;
      final needsScroll =
          target < current || target > current + viewport - cellHeight;
      if (needsScroll) {
        final maxExtentOffset = position.maxScrollExtent;
        _gridController.animateTo(
          target.clamp(0.0, maxExtentOffset),
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Widget _buildBody(BuildContext context, WidgetRef ref, DiscoverState state) {
    if (state.isLoading && state.items.isEmpty) {
      return const SkeletonGrid();
    }
    if (state.error != null && state.items.isEmpty) {
      return ErrorStateCard(
        title: state.error!,
        actionLabel: '重试',
        onAction: () => ref.read(discoverProvider.notifier).load(),
      );
    }
    if (!state.hasSelection) {
      return EmptyStateCard(
        icon: Icons.explore_outlined,
        title: '还没有选择发现来源',
        subtitle: '在设置中选择 Emby 类型、标签或合集后，这里会展示对应的影片。',
        actionLabel: '去设置',
        onAction: () => context.push('/settings'),
      );
    }
    if (state.items.isEmpty) {
      return const EmptyStateCard(
        icon: Icons.movie_outlined,
        title: '所选来源下暂无内容',
        subtitle: '试试更换类型/标签/合集，或检查服务器媒体库。',
      );
    }

    // 网格 + 顶部「上次看到」续播横幅
    final lastWatchedItem = _lastWatchedItemOf(state.items);
    return Column(
      children: [
        if (lastWatchedItem != null)
          ResumePlayBanner(
            title: lastWatchedItem.title,
            onTap: () => _playFrom(context, ref, lastWatchedItem, state.items),
          ),
        Expanded(
          child: RefreshIndicator(
            onRefresh: () => ref.read(discoverProvider.notifier).load(),
            child: GridView.builder(
              controller: _gridController,
              padding: const EdgeInsets.all(kSpacingSm),
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: _discoverGridMaxExtent,
                mainAxisSpacing: _discoverGridSpacing,
                crossAxisSpacing: _discoverGridSpacing,
                childAspectRatio: _discoverGridAspectRatio,
              ),
              itemCount: state.items.length,
              itemBuilder: (context, i) => PosterCard(
                item: state.items[i],
                items: state.items,
                source: 'discover',
                isLastWatched: state.items[i].id == _lastWatchedId,
              ),
            ),
          ),
        ),
      ],
    );
  }

  /// 从当前列表中找到上次观看的视频（横幅续播用）
  MediaItem? _lastWatchedItemOf(List<MediaItem> items) {
    final id = _lastWatchedId;
    if (id == null) return null;
    for (final item in items) {
      if (item.id == id) return item;
    }
    return null;
  }

  /// 横幅一键续播：与海报点击同路径（整列表进入播放页）
  void _playFrom(BuildContext context, WidgetRef ref, MediaItem item,
      List<MediaItem> items) {
    // 剧集本体无媒体流，进详情页选集，不直接进播放器
    if (item.isSeries) {
      context.push('/item/${item.id}', extra: item);
      return;
    }
    ref.read(playbackListProvider.notifier).setPlaybackList(items, item.id);
    context.push('/play/${item.id}', extra: {
      'item': item,
      'items': items,
      'source': 'discover',
    });
  }
}
