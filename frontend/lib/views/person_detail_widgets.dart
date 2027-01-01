// 从 person_detail_view.dart 拆分（part 文件，无行为变化）

part of 'person_detail_view.dart';

// ==================== 私有组件 ====================

class _AvatarPlaceholder extends StatelessWidget {
  const _AvatarPlaceholder();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      color: scheme.surface.withValues(alpha: 0.3),
      child: Icon(Icons.person,
          color: scheme.onSurface.withValues(alpha: 0.5), size: 64),
    );
  }
}

class _WorkTile extends ConsumerWidget {
  const _WorkTile(
      {super.key,
      required this.item,
      required this.allItems,
      this.currentActorRole});
  final MediaItem item;
  final List<MediaItem> allItems;
  final String? currentActorRole;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final authState = ref.read(authProvider);
    final imageUrl = item.thumbnailUrlWithAuth(
      authState.embyServerUrl,
      authState.token,
      maxWidth: 300,
    );
    final headers = item.authHeaders(authState.token);

    return InkWell(
      onTap: () {
        // 合集/人物/文件夹等不可播类型没有媒体流；剧集进详情页选集
        if (item.isBoxSet) {
          context.push('/boxset/${item.id}', extra: item);
          return;
        }
        if (item.isSeries) {
          context.push('/item/${item.id}', extra: item);
          return;
        }
        if (!item.canPlay) return;
        // 设置播放列表后再跳转
        ref
            .read(playbackListProvider.notifier)
            .setPlaybackList(allItems, item.id);
        context.push('/play/${item.id}', extra: item);
      },
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(kSpacingMd),
        decoration: BoxDecoration(
          color: scheme.onSurface.withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: scheme.onSurface.withValues(alpha: 0.08)),
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: imageUrl != null && imageUrl.isNotEmpty
                  ? CachedNetworkImage(
                      imageUrl: imageUrl,
                      cacheManager: AppImageCacheManager.thumbnail,
                      width: 120,
                      height: 72,
                      fit: BoxFit.cover,
                      httpHeaders: headers.isNotEmpty ? headers : null,
                      memCacheWidth: 240,
                      placeholder: (_, __) => const _ThumbPlaceholder(),
                      errorWidget: (_, __, ___) => const _ThumbPlaceholder(),
                    )
                  : const _ThumbPlaceholder(),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: scheme.onSurface,
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (currentActorRole != null &&
                      (currentActorRole?.isNotEmpty ?? false)) ...[
                    const SizedBox(height: 3),
                    Text(
                      '饰：$currentActorRole',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: scheme.primary.withValues(alpha: 0.85),
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                  const SizedBox(height: 4),
                  Text(
                    _yearText,
                    style: TextStyle(
                        color: scheme.onSurface.withValues(alpha: 0.5),
                        fontSize: 12),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Icon(_trailingIcon, color: scheme.primary, size: 32),
          ],
        ),
      ),
    );
  }

  /// 尾部图标：合集/剧集跳详情页，可播作品进播放器，图标与行为对应
  IconData get _trailingIcon {
    if (item.isBoxSet) return Icons.collections_outlined;
    if (item.isSeries) return Icons.tv;
    return Icons.play_circle_fill;
  }

  String get _yearText {
    final year = item.productionYear ?? item.year;
    if (year != null) return year.toString();
    return mediaTypeLabelFromCode(item.type);
  }
}

class _ThumbPlaceholder extends StatelessWidget {
  const _ThumbPlaceholder();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: 120,
      height: 72,
      color: scheme.surface.withValues(alpha: 0.3),
      child: Icon(Icons.movie_outlined,
          color: scheme.onSurface.withValues(alpha: 0.5)),
    );
  }
}
