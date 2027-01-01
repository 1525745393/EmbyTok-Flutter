// 稍后观看列表页
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/providers.dart';
import '../widgets/loading_state_card.dart';
import '../widgets/error_state_card.dart';
import '../widgets/empty_state_card.dart';
import '../utils/constants.dart';
import '../utils/responsive.dart';
import '../utils/image_cache_manager.dart';

class WatchlistView extends ConsumerWidget {
  const WatchlistView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final crossAxisCount = responsiveGridColumns(
      MediaQuery.sizeOf(context).width,
      3,
    );
    final watchlistAsync = ref.watch(watchlistProvider(100));

    return Scaffold(
      appBar: AppBar(
        title: const Text('稍后观看'),
      ),
      body: SafeArea(
        child: watchlistAsync.when(
          loading: () => LoadingStateCard.generic(),
          error: (e, _) => ErrorStateCard(
            title: '加载失败',
            subtitle: e.toString(),
            actionLabel: '重试',
            onAction: () => ref.invalidate(watchlistProvider),
          ),
          data: (items) {
            if (items.isEmpty) {
              return const EmptyStateCard(
                icon: Icons.bookmark_border,
                title: '暂无稍后观看的影片',
                subtitle: '在影片详情页点击书签按钮即可添加',
              );
            }
            return GridView.builder(
              padding: const EdgeInsets.all(kSpacingSm),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: crossAxisCount,
                childAspectRatio: 0.65,
                crossAxisSpacing: 8,
                mainAxisSpacing: 8,
              ),
              itemCount: items.length,
              itemBuilder: (context, index) {
                final item = items[index];
                return InkWell(
                  onTap: () {
                    // 剧集本体无媒体流，点击进详情页选集，不直接进播放器
                    if (item.isSeries) {
                      context.push('/item/${item.id}', extra: item);
                      return;
                    }
                    // 与其他海报入口同口径：整列表传入播放页，可上下滑动切换
                    ref
                        .read(playbackListProvider.notifier)
                        .setPlaybackList(items, item.id);
                    context.push('/play/${item.id}', extra: {
                      'item': item,
                      'items': items,
                      'source': 'watchlist',
                    });
                  },
                  borderRadius: BorderRadius.circular(8),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        CachedNetworkImage(
                          imageUrl: item.thumbnailUrlWithAuth(
                                ref.read(authProvider).embyServerUrl,
                                ref.read(authProvider).token,
                              ) ??
                              '',
                          fit: BoxFit.cover,
                          cacheManager: AppImageCacheManager.thumbnail,
                          placeholder: (_, __) => Container(
                            color: scheme.surfaceContainerHighest,
                            child: Center(
                              child: Icon(Icons.movie_outlined,
                                  size: 32, color: scheme.outline),
                            ),
                          ),
                          errorWidget: (_, __, ___) => Container(
                            color: scheme.surfaceContainerHighest,
                            child: Center(
                              child: Icon(Icons.broken_image_outlined,
                                  size: 32, color: scheme.outline),
                            ),
                          ),
                        ),
                        Positioned(
                          left: 0,
                          right: 0,
                          bottom: 0,
                          child: Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [
                                  Colors.transparent,
                                  Colors.black.withValues(alpha: 0.8),
                                ],
                              ),
                            ),
                            child: Text(
                              item.title,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}
