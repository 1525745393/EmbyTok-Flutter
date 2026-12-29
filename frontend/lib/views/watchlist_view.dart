// 稍后观看列表页
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/providers.dart';
import '../widgets/loading_state_card.dart';
import '../widgets/error_state_card.dart';
import '../widgets/empty_state_card.dart';
import '../utils/image_cache_manager.dart';

class WatchlistView extends ConsumerWidget {
  const WatchlistView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final watchlistAsync = ref.watch(watchlistProvider(100));

    return Scaffold(
      appBar: AppBar(
        title: const Text('稍后观看'),
      ),
      body: watchlistAsync.when(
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
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              childAspectRatio: 0.65,
              crossAxisSpacing: 8,
              mainAxisSpacing: 8,
            ),
            itemCount: items.length,
            itemBuilder: (context, index) {
              final item = items[index];
              return InkWell(
                onTap: () => context.push('/item/${item.id}', extra: item),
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
    );
  }
}
