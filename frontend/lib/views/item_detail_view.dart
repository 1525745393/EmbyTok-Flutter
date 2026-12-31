// 媒体项详情页：展示海报、标题、评分、简介、演员、集数列表
// 支持影片/剧集/音乐视频等类型，剧集类显示集数列表
// 路由：/item/:itemId

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../models/models.dart';
import '../utils/constants.dart';
import '../providers/providers.dart';
import '../utils/image_cache_manager.dart';
import '../utils/logger.dart';
import '../widgets/person_avatar_image.dart';
import '../widgets/video/video_sheet_utils.dart';
import '../widgets/error_state_card.dart';
import '../widgets/empty_state_card.dart';
import '../widgets/loading_state_card.dart';
import '../widgets/expandable_text.dart';
part 'item_detail_widgets.dart';

class ItemDetailView extends ConsumerStatefulWidget {
  const ItemDetailView({
    super.key,
    required this.itemId,
    this.initialItem,
  });
  final String itemId;
  // 可选：直接传入已加载的 MediaItem，避免重复请求
  final MediaItem? initialItem;

  @override
  ConsumerState<ItemDetailView> createState() => _ItemDetailViewState();
}

class _ItemDetailViewState extends ConsumerState<ItemDetailView> {
  MediaItem? _item;
  bool _loading = true;
  String? _error;
  // 剧集类：季列表和当前选中季的集数列表
  List<MediaItem> _seasons = const <MediaItem>[];
  List<MediaItem> _episodes = const <MediaItem>[];
  String? _selectedSeasonId;
  bool _loadingEpisodes = false;
  bool _studiosExpanded = false;
  bool _genresExpanded = false;
  // 相关推荐
  List<MediaItem> _similarItems = const <MediaItem>[];
  bool _loadingSimilar = false;

  @override
  void initState() {
    super.initState();
    _item = widget.initialItem;
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadDetail());
  }

  // 加载详情：若已有 initialItem 则只补全剧集信息，否则通过缓存仓库请求详情
  // 加载季列表 - 通过缓存仓库复用中 TTL 缓存
  // 加载指定季的集数列表 - 通过缓存仓库复用中 TTL 缓存
  // 加载相似推荐 - 通过缓存仓库复用中 TTL 缓存，避免重复请求
  // 切换季
  // 立即播放：跳转到 VideoPageItem 播放页
  // 切换收藏
  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final authState = ref.watch(authProvider);
    final currentItem = _item;
    final favorited = currentItem != null &&
        ref.watch(favoritesProvider.select(
            (s) => s.favoriteIds.contains(currentItem.id)));
    final hasBackdrop = !_loading && _error == null && currentItem != null;

    return Scaffold(
      backgroundColor: scheme.surface,
      extendBodyBehindAppBar: hasBackdrop,
      appBar: AppBar(
        backgroundColor: hasBackdrop ? Colors.transparent : scheme.surface,
        foregroundColor: hasBackdrop ? Colors.white : scheme.onSurface,
        elevation: hasBackdrop ? 0 : null,
        title: const Text(''),
      ),
      body: _buildBody(authState, favorited, scheme),
    );
  }

  Widget _buildBody(AuthState authState, bool favorited, ColorScheme scheme) {
    if (_loading) {
      return LoadingStateCard.generic();
    }
    if (_error != null) {
      return _buildErrorView();
    }
    final item = _item;
    if (item == null) {
      return const EmptyStateCard(
        icon: Icons.movie_outlined,
        title: '未找到内容',
      );
    }
    final overview = item.overview;
    final people = item.people;
    return RefreshIndicator(
      color: scheme.primary,
      onRefresh: _loadDetail,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        // 底部避让刘海屏黑条区域
        padding: EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 顶部大图（横屏海报）
            _buildBackdrop(item, authState, favorited),
            // Primary 海报 + Thumb 缩略图（对标视频流 info sheet，点击可放大）
            _buildPosterRow(item, authState),
            // 主信息区 + 操作栏
            _buildMainInfo(item),
            // 简介区（可展开折叠）
            if (overview != null && overview.isNotEmpty)
              _buildOverview(overview),
            // 演员区
            if (people != null && people.isNotEmpty)
              _buildCast(people, authState),
            // 集数区（仅 Series 类型）
            if (item.type == 'Series') _buildSeasonsAndEpisodes(authState),
            // 相关推荐区
            _buildSimilarItems(authState),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  // 顶部沉浸式背景大图 + 叠加标题/操作
  Widget _buildBackdrop(MediaItem item, AuthState authState, bool favorited) {
    final imageUrl = item.backdropUrl(
          embyServerUrl: authState.embyServerUrl,
          apiKey: authState.token,
        ) ??
        item.primaryUrl(
          embyServerUrl: authState.embyServerUrl,
          apiKey: authState.token,
        );
    final headers = item.authHeaders(authState.token);
    final scheme = Theme.of(context).colorScheme;
    final progress = item.progressPercent;

    return Stack(
      children: [
        AspectRatio(
          aspectRatio: 16 / 9,
          child: imageUrl != null && imageUrl.isNotEmpty
              ? CachedNetworkImage(
                  imageUrl: imageUrl,
                  cacheManager: AppImageCacheManager.largeImage,
                  fit: BoxFit.cover,
                  width: double.infinity,
                  httpHeaders: headers.isNotEmpty ? headers : null,
                  memCacheWidth: 1000,
                  placeholder: (_, __) => Container(
                      color: Theme.of(context).colorScheme.surface),
                  errorWidget: (_, __, ___) =>
                      _BackdropPlaceholder(type: item.type),
                )
              : _BackdropPlaceholder(type: item.type),
        ),
        // 底部渐变遮罩，使下面的文字可读
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: Container(
            height: 120,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.transparent,
                  scheme.surface.withValues(alpha: 0.8),
                ],
              ),
            ),
          ),
        ),
        // 叠加标题和播放按钮
        Positioned(
          left: 16,
          right: 16,
          bottom: 16,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                item.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  shadows: [
                    Shadow(blurRadius: 4, color: Colors.black54),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  // 播放按钮（合集/人物/文件夹等不可播类型不展示；
                  // 剧集本体无媒体流，选集加载完成后从选集进入播放）
                  if (item.canPlay || item.isSeries) ...[
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: Colors.black87,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 20, vertical: 10),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                      ),
                      icon: const Icon(Icons.play_arrow, size: 18),
                      label: Text(
                        progress > 0 ? '继续观看 ${(progress * 100).round()}%' : '立即播放',
                        style: const TextStyle(
                            fontSize: 13, fontWeight: FontWeight.w600),
                      ),
                      onPressed: _playButtonEnabled(item) ? () => _playItem(item) : null,
                    ),
                    const SizedBox(width: 8),
                  ],
                  // 收藏按钮（复用 build() 中已 watch 的 favorited，避免重复 watch）
                  _buildFavoriteButton(favorited, scheme, dark: true),
                  const SizedBox(width: 8),
                  // 稍后看按钮
                  _buildWatchlistButton(item, dark: true),
                  const SizedBox(width: 8),
                  // 标记已观看/未观看
                  _buildWatchedButton(item, scheme, authState),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  // Primary 竖版海报 + Thumb 横版缩略图（对标视频流 info sheet）
  Widget _buildPosterRow(MediaItem item, AuthState authState) {
    final headers = item.authHeaders(authState.token);
    final posterUrl = item.primaryUrl(
      embyServerUrl: authState.embyServerUrl,
      apiKey: authState.token,
      maxWidth: 300,
    );
    final posterHiRes = item.primaryUrl(
      embyServerUrl: authState.embyServerUrl,
      apiKey: authState.token,
      maxWidth: 1280,
    );
    final thumbUrl = item.imageUrl(
      'Thumb',
      embyServerUrl: authState.embyServerUrl,
      apiKey: authState.token,
      maxWidth: 600,
    );
    final thumbHiRes = item.imageUrl(
      'Thumb',
      embyServerUrl: authState.embyServerUrl,
      apiKey: authState.token,
      maxWidth: 1280,
    );

    if (posterUrl == null && thumbUrl == null) return const SizedBox.shrink();

    // 响应式尺寸：根据屏幕宽度缩放
    final screenWidth = MediaQuery.of(context).size.width;
    final posterW = (screenWidth * 0.28).clamp(90.0, 130.0);
    final posterH = posterW * 1.5;

    Widget buildImage({
      required String imageUrl,
      required String hiResUrl,
      required double width,
      required double height,
      required String label,
      required IconData placeholderIcon,
      required String heroTag,
      int memCacheWidth = 500,
    }) {
      return _AutoHideLabelImage(
        imageUrl: imageUrl,
        hiResUrl: hiResUrl,
        width: width,
        height: height,
        label: label,
        placeholderIcon: placeholderIcon,
        heroTag: heroTag,
        headers: headers,
        memCacheWidth: memCacheWidth,
      );
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (posterUrl != null)
            buildImage(
              imageUrl: posterUrl,
              hiResUrl: posterHiRes ?? posterUrl,
              width: posterW,
              height: posterH,
              label: '海报',
              placeholderIcon: Icons.movie,
              heroTag: 'poster_${item.id}',
              memCacheWidth: 220,
            ),
          if (posterUrl != null && thumbUrl != null) const SizedBox(width: 12),
          if (thumbUrl != null)
            Expanded(
              child: buildImage(
                imageUrl: thumbUrl,
                hiResUrl: thumbHiRes ?? thumbUrl,
                width: double.infinity,
                height: posterH,
                label: '视频缩略图',
                placeholderIcon: Icons.image,
                heroTag: 'thumb_${item.id}',
                memCacheWidth: 500,
              ),
            ),
        ],
      ),
    );
  }

  // 主信息区（类型标签、年份、评分、导演、时长、出品公司）
  Widget _buildMainInfo(MediaItem item) {
    final scheme = Theme.of(context).colorScheme;
    final year = item.productionYear ?? item.year;
    final rating = item.communityRating ?? item.rating;
    final director =
        item.people?.where((p) => p.type == 'Director').firstOrNull;
    final directorName = director?.name;
    final durationText = item.formattedDuration;
    return Padding(
      padding: const EdgeInsets.all(kSpacingLg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 影片类型标签 + 年份 + 评分 + 导演 + 时长 + 评级
          Wrap(
            spacing: 8,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              ..._buildGenresChips(item),
              if (year != null) _buildInfoChip(year.toString()),
              if (rating != null && rating > 0) _buildRatingChip(rating),
              // 家长评级（如 PG-13/R）
              if (item.officialRating != null && item.officialRating!.isNotEmpty)
                _buildInfoChip(item.officialRating!),
              if (directorName != null && directorName.isNotEmpty)
                _buildInfoChip('导演：$directorName'),
              if (durationText.isNotEmpty) _buildInfoChip(durationText),
            ],
          ),
          // 制作公司（超过3家可展开）
          if (item.studioNames != null && item.studioNames!.isNotEmpty) ...[
            const SizedBox(height: 10),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    '出品：${(_studiosExpanded ? item.studioNames! : item.studioNames!.take(3)).join("、")}',
                    style: TextStyle(
                      color: scheme.onSurfaceVariant,
                      fontSize: 12,
                    ),
                  ),
                ),
                if (item.studioNames!.length > 3)
                  InkWell(
                    onTap: () => setState(() => _studiosExpanded = !_studiosExpanded),
                    borderRadius: BorderRadius.circular(6),
                    child: Text(
                      _studiosExpanded ? '收起' : '展开全部(${item.studioNames!.length})',
                      style: TextStyle(
                        color: scheme.primary,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  // 收藏按钮
  Widget _buildFavoriteButton(bool favorited, ColorScheme scheme,
      {bool dark = false}) {
    final bg = dark ? Colors.white.withValues(alpha: 0.25) : scheme.onSurface.withValues(alpha: 0.1);
    // dark 模式下收藏变红，未收藏白色；普通模式收藏用 primary
    final iconColor = favorited
        ? (dark ? Colors.red : scheme.primary)
        : (dark ? Colors.white : scheme.onSurface);
    return Container(
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: dark ? Colors.white24 : scheme.outlineVariant),
      ),
      child: IconButton(
        icon: Icon(
          favorited ? Icons.favorite : Icons.favorite_border,
          color: iconColor,
          size: 20,
        ),
        onPressed: _toggleFavorite,
        tooltip: favorited ? '取消收藏' : '添加收藏',
        focusColor: scheme.primary.withValues(alpha: 0.2),
      ),
    );
  }

  // 稍后看按钮
  Widget _buildWatchlistButton(MediaItem item, {bool dark = false}) {
    final bg = dark ? Colors.white.withValues(alpha: 0.25) : Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.1);
    // 优先服务端 UserData.IsWatchlisted；本地 toggle 状态覆盖
    final serverWatchlisted = item.userData?.isWatchlisted ?? false;
    final localOverride = ref.watch(watchlistNotifierProvider)[item.id];
    final watchlisted = localOverride ?? serverWatchlisted;
    final iconColor = watchlisted
        ? (dark ? Colors.amber : Theme.of(context).colorScheme.primary)
        : (dark ? Colors.white : Theme.of(context).colorScheme.onSurface);
    return Container(
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: dark ? Colors.white24 : Theme.of(context).colorScheme.outlineVariant),
      ),
      child: IconButton(
        icon: Icon(
          watchlisted ? Icons.bookmark : Icons.bookmark_border,
          color: iconColor,
          size: 20,
        ),
        onPressed: () async {
          final messenger = ScaffoldMessenger.of(context);
          final theme = Theme.of(context);
          try {
            await ref.read(watchlistNotifierProvider.notifier).toggle(item, watchlisted);
            messenger.showSnackBar(
              SnackBar(
                content: Text(watchlisted ? '已取消稍后看' : '已加入稍后看'),
                duration: const Duration(seconds: 1),
              ),
            );
          } catch (e) {
            messenger.showSnackBar(
              SnackBar(
                content: const Text('操作失败：服务器可能不支持稍后观看功能'),
                backgroundColor: theme.colorScheme.error,
              ),
            );
          }
        },
        tooltip: watchlisted ? '取消稍后看' : '加入稍后看',
      ),
    );
  }

  // 标记已观看/未观看按钮
  Widget _buildWatchedButton(MediaItem item, ColorScheme scheme,
      AuthState authState) {
    final watched = item.isWatched;
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.25),
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white24),
      ),
      child: IconButton(
        icon: Icon(
          watched ? Icons.visibility : Icons.visibility_off,
          color: Colors.white,
          size: 20,
        ),
        tooltip: watched ? '标记为未观看' : '标记为已观看',
        onPressed: () async {
          // 乐观更新 UI
          final oldData = item.userData;
          final newData = UserData(
            playbackPositionTicks: oldData?.playbackPositionTicks ?? 0,
            isFavorite: oldData?.isFavorite ?? false,
            played: !watched,
            unplayedItemCount: oldData?.unplayedItemCount ?? 0,
            lastPlayedDate: oldData?.lastPlayedDate,
            playCount: oldData?.playCount ?? 0,
            rating: oldData?.rating,
          );
          setState(() {
            _item = item.copyWith(userData: newData);
          });

          final service = ref.read(embytokServiceProvider);
          try {
            if (watched) {
              await service.markAsUnplayed(item.id,
                  serverUrl: authState.embyServerUrl, token: authState.token);
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('已标记为未观看')),
                );
              }
            } else {
              await service.markAsPlayed(item.id,
                  serverUrl: authState.embyServerUrl, token: authState.token);
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('已标记为已观看')),
                );
              }
            }
            // 失效详情缓存，下次进入时获取最新状态
            try {
              final cacheController = ref.read(cacheControllerProvider);
              final serverUrl = authState.embyServerUrl;
              if (serverUrl != null) {
                cacheController.invalidateItemDetail(item.id, serverUrl);
              }
            } catch (e, st) {
              AppLogger.error('失效详情缓存失败', error: e, stackTrace: st);
            }
          } catch (e) {
            // 失败回滚
            if (mounted) {
              setState(() => _item = item);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('操作失败：$e')),
              );
            }
          }
        },
      ),
    );
  }

  // 普通信息标签
  Widget _buildInfoChip(String text) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: scheme.onSurface.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        text,
        style: TextStyle(color: scheme.onSurfaceVariant, fontSize: 12),
      ),
    );
  }

  // 构建影片类型标签（超过4个可展开，点击进入类型影片页，心形按钮加入发现筛选）
  List<Widget> _buildGenresChips(MediaItem item) {
    final discoverState = ref.watch(discoverProvider);
    final selectedGenres = discoverState.selectedGenreIds;
    // 构建 名称→ID 映射，兼容设置页保存的 ID 和详情页传入的名称
    final nameToId = <String, String>{
      for (final g in discoverState.genres) g.name: g.id,
    };
    bool isGenreSelected(String name) {
      if (selectedGenres.contains(name)) return true;
      final id = nameToId[name];
      return id != null && selectedGenres.contains(id);
    }

    final genres = item.displayGenres;
    final visible = _genresExpanded ? genres : genres.take(4).toList();
    return [
      ...visible.map((g) {
        final selected = isGenreSelected(g);
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            InkWell(
              onTap: () =>
                  context.push('/genre/${Uri.encodeComponent(g)}'),
              borderRadius: BorderRadius.circular(6),
              child: _buildInfoChip(g),
            ),
            const SizedBox(width: 2),
            InkWell(
              borderRadius: BorderRadius.circular(6),
              onTap: () {
                final notifier = ref.read(discoverProvider.notifier);
                if (selected) {
                  notifier.removeGenre(g);
                  final id = nameToId[g];
                  if (id != null) notifier.removeGenre(id);
                } else {
                  notifier.addGenre(g);
                }
              },
              child: Padding(
                padding: const EdgeInsets.all(kSpacingXs),
                child: Icon(
                  selected ? Icons.favorite : Icons.favorite_border,
                  size: 14,
                  color: selected
                      ? Theme.of(context).colorScheme.primary
                      : Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          ],
        );
      }),
      if (genres.length > 4)
        _buildExpandChip(
          _genresExpanded ? '收起' : '展开全部(${genres.length})',
          () => setState(() => _genresExpanded = !_genresExpanded),
        ),
    ];
  }

  // 展开/收起标签
  Widget _buildExpandChip(String text, VoidCallback onTap) {
    final scheme = Theme.of(context).colorScheme;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(6),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: scheme.primaryContainer.withValues(alpha: 0.3),
          borderRadius: BorderRadius.circular(6),
        ),
        child: Text(
          text,
          style: TextStyle(
            color: scheme.primary,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  // 评分标签（星标 + 数字）
  Widget _buildRatingChip(double rating) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: scheme.tertiary.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.star, color: scheme.tertiary, size: 14),
          const SizedBox(width: 4),
          Text(
            rating.toStringAsFixed(1),
            style: TextStyle(
              color: scheme.tertiary,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  // 简介区（可展开折叠）
  Widget _buildOverview(String overview) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: kSpacingLg, vertical: kSpacingSm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '简介',
            style: TextStyle(
              color: scheme.onSurface,
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          ExpandableText(
            text: overview,
            maxLines: 3,
            style: TextStyle(
              color: scheme.onSurfaceVariant,
              fontSize: 14,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  // 演员区：横向滚动头像 + 名称
  Widget _buildCast(List<Person> people, AuthState authState) {
    final scheme = Theme.of(context).colorScheme;
    final httpHeaders = authState.token != null && authState.token!.isNotEmpty
        ? embyAuthHeaders(authState.token!)
        : <String, String>{};
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: kSpacingSm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: kSpacingLg),
            child: Text(
              '演员',
              style: TextStyle(
                color: scheme.onSurface,
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 120,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: kSpacingLg),
              itemCount: people.length,
              separatorBuilder: (_, __) => const SizedBox(width: 12),
              itemBuilder: (context, index) {
                final person = people[index];
                // 构建演员头像完整 URL（Emby People 数组通常不返回完整 ImageUrl）
                String? avatarUrl;
                final pid = person.id ?? '';
                final imgTag = person.primaryImageTag ?? '';
                // 无头像时不拼服务端 Primary 兜底，避免无图人物触发 500
                if (person.hasPrimaryImage) {
                  // TMDB 演员：profile_path 以 / 开头，直拼 TMDB CDN
                  if (imgTag.startsWith('/')) {
                    avatarUrl = 'https://image.tmdb.org/t/p/w200$imgTag';
                  } else if (pid.startsWith('person_') || pid.startsWith('demo_')) {
                    avatarUrl = 'https://picsum.photos/seed/embytok_$pid/200/200';
                  } else if (person.imageUrl != null &&
                      person.imageUrl!.startsWith('http')) {
                    avatarUrl = person.imageUrl;
                  } else if (authState.embyServerUrl != null &&
                      authState.token != null &&
                      imgTag.isNotEmpty) {
                    final tagParam = '&Tag=${Uri.encodeQueryComponent(imgTag)}';
                    avatarUrl =
                        '${authState.embyServerUrl}/Items/$pid/Images/Primary?MaxWidth=200$tagParam&api_key=${authState.token}';
                  }
                }
                return _CastCard(
                  key: Key(person.id ?? person.name),
                  person: person,
                  avatarUrl: avatarUrl,
                  httpHeaders: httpHeaders,
                  onTap: () {
                    final pid = person.id;
                    if (pid == null || pid.isEmpty) return;
                    context.push('/person/$pid', extra: {
                      'item': MediaItem(
                        id: pid,
                        title: person.name,
                        type: 'Person',
                        thumbnailUrl: avatarUrl,
                        overview: person.overview,
                      ),
                      'personType': person.type,
                    });
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  // 季列表 + 集数列表
  Widget _buildSeasonsAndEpisodes(AuthState authState) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: kSpacingSm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 季选择器（横向滚动）
          if (_seasons.isNotEmpty) ...[
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: kSpacingLg),
              child: Text(
                '分集',
                style: TextStyle(
                  color: scheme.onSurface,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 40,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: kSpacingLg),
                itemCount: _seasons.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final season = _seasons[index];
                  final isSelected = season.id == _selectedSeasonId;
                  return InkWell(
                    onTap: () => _selectSeason(season.id),
                    borderRadius: BorderRadius.circular(8),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: kSpacingLg,
                        vertical: kSpacingSm,),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? scheme.primary
                            : scheme.onSurface.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: isSelected
                              ? scheme.primary
                              : scheme.outlineVariant,
                        ),
                      ),
                      child: Text(
                        season.title,
                        style: TextStyle(
                          color: isSelected
                              ? scheme.onPrimary
                              : scheme.onSurfaceVariant,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 12),
          ],
          // 集数列表
          if (_loadingEpisodes)
            Padding(
              padding: const EdgeInsets.all(kSpacingXxl),
              child: Center(
                child: CircularProgressIndicator(color: scheme.primary),
              ),
            )
          else if (_episodes.isEmpty)
            Padding(
              padding: const EdgeInsets.all(kSpacingXxl),
              child: Center(
                child: Text(
                  '暂无集数',
                  style: TextStyle(
                      color: scheme.onSurfaceVariant.withValues(alpha: 0.7),
                      fontSize: 14),
                ),
              ),
            )
          else
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: kSpacingLg),
              itemCount: _episodes.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final ep = _episodes[index];
                return _EpisodeTile(
                  key: Key(ep.id),
                  episode: ep,
                  authState: authState,
                  onTap: () => _playItem(ep),
                );
              },
            ),
        ],
      ),
    );
  }

  // 相关推荐区：横向滚动卡片列表
  Widget _buildSimilarItems(AuthState authState) {
    final scheme = Theme.of(context).colorScheme;
    // 加载完成但无数据，不显示
    if (!_loadingSimilar && _similarItems.isEmpty) {
      return const SizedBox.shrink();
    }
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: kSpacingSm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: kSpacingLg),
            child: Text(
              '相关推荐',
              style: TextStyle(
                color: scheme.onSurface,
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 200,
            child: _loadingSimilar
                ? ListView.separated(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: kSpacingLg),
                    itemCount: 7,
                    separatorBuilder: (_, __) => const SizedBox(width: 12),
                    itemBuilder: (_, __) =>
                        _SimilarCardSkeleton(scheme: scheme),
                  )
                : ListView.separated(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: kSpacingLg),
                    itemCount: _similarItems.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 12),
                    itemBuilder: (context, index) {
                      final item = _similarItems[index];
                      return _SimilarCard(
                        key: Key(item.id),
                        item: item,
                        authState: authState,
                        // 点击相似推荐：合集进专属详情，其余进通用详情页
                        onTap: () => context.push(
                          item.isBoxSet
                              ? '/boxset/${item.id}'
                              : '/item/${item.id}',
                          extra: item,
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  // 错误视图
  Widget _buildErrorView() {
    return ErrorStateCard(
      title: '加载失败',
      subtitle: _error,
      actionLabel: '重试',
      onAction: _loadDetail,
    );
  }

  // === 合并自 item_detail_loaders.dart ===
Future<void> _loadDetail() async {
    final auth = ref.read(authProvider);
    final currentItem = _item;

    // 有 initialItem 时先展示，再后台静默刷新完整数据（补全 People/BackdropImageTags 等）
    if (currentItem != null && currentItem.id == widget.itemId) {
      setState(() {
        _loading = false;
        _error = null;
      });
      // 剧集类：加载季列表
      if (currentItem.type == 'Series') {
        await _loadSeasons(currentItem.id);
      }
      // 异步加载相似推荐
      _loadSimilarItems(currentItem.id);
      // 后台静默刷新完整详情（不阻塞 UI，失败则保留 initialItem）
      _refreshFullDetail(auth);
      return;
    }

    setState(() {
      _loading = true;
      _error = null;
    });
    final serverUrl = auth.embyServerUrl;
    final token = auth.token;
    // 会话过期或未登录时（url/token 为 null）友好提示并提前返回，
    // 避免对 null 强制解包触发空指针崩溃；与 person_detail/boxset 口径一致
    if (serverUrl == null || token == null) {
      if (mounted) {
        setState(() {
          _error = '登录已过期，请重新登录';
          _loading = false;
        });
      }
      return;
    }
    try {
      // 通过缓存仓库获取，减少重复 API 请求
      final cachedRepo = ref.read(cachedMediaRepositoryProvider);
      final item = await cachedRepo.getItemDetail(
        widget.itemId,
        serverUrl: serverUrl,
        token: token,
        userId: auth.user?.id,
      );
      if (!mounted) return;
      setState(() {
        _item = item;
        _loading = false;
      });
      // 剧集类：加载季列表
      if (item.type == 'Series') {
        await _loadSeasons(item.id);
      }
      // 异步加载相似推荐（不阻塞主流程）
      _loadSimilarItems(item.id);
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e.toString();
          _loading = false;
        });
      }
    }
  }

  /// 后台静默刷新完整详情数据，失败不影响已有 UI
  Future<void> _refreshFullDetail(AuthState auth) async {
    final serverUrl = auth.embyServerUrl;
    final token = auth.token;
    if (serverUrl == null || token == null) return;
    try {
      final cachedRepo = ref.read(cachedMediaRepositoryProvider);
      final fresh = await cachedRepo.getItemDetail(
        widget.itemId,
        serverUrl: serverUrl,
        token: token,
        userId: auth.user?.id,
      );
      if (!mounted) return;
      // 保留当前 _item 的 userData（播放进度、收藏状态等本地乐观状态），
      // 用服务器返回的完整元数据合并，避免缓存旧数据覆盖用户刚操作的状态
      final current = _item;
      final merged = current != null
          ? fresh.copyWith(userData: current.userData ?? fresh.userData)
          : fresh;
      setState(() {
        _item = merged;
      });
    } catch (e) {
      AppLogger.warn('后台刷新详情失败，保留 initialItem', data: {
        'itemId': widget.itemId,
        'error': e.toString(),
      });
    }
  }

  Future<void> _loadSeasons(String seriesId) async {
    final auth = ref.read(authProvider);
    final serverUrl = auth.embyServerUrl;
    final token = auth.token;
    if (serverUrl == null || token == null) return;
    try {
      final cachedRepo = ref.read(cachedMediaRepositoryProvider);
      final seasons = await cachedRepo.getSeasons(
        seriesId,
        serverUrl: serverUrl,
        token: token,
      );
      if (!mounted) return;
      setState(() {
        _seasons = seasons;
        // batch33-F2 保留当前季选择：下拉刷新/重复加载时仅当无选中季或当前季已不在新列表中才重置到第一季
        final current = _selectedSeasonId;
        _selectedSeasonId = (current != null && seasons.any((s) => s.id == current))
            ? current
            : (seasons.isNotEmpty ? seasons.first.id : null);
      });
      final seasonId = _selectedSeasonId;
      if (seasonId != null) {
        await _loadEpisodes(seriesId, seasonId);
      }
    } catch (e) {
      // 季列表加载失败不阻塞详情页展示，但记录日志便于排查
      AppLogger.warn('季列表加载失败', data: {
        'seriesId': seriesId,
        'error': e.toString(),
      });
    }
  }

  Future<void> _loadEpisodes(String seriesId, String seasonId) async {
    final auth = ref.read(authProvider);
    final serverUrl = auth.embyServerUrl;
    final token = auth.token;
    if (serverUrl == null || token == null) {
      setState(() => _loadingEpisodes = false);
      return;
    }
    setState(() {
      _loadingEpisodes = true;
    });
    try {
      final cachedRepo = ref.read(cachedMediaRepositoryProvider);
      final resp = await cachedRepo.getEpisodes(
        seriesId,
        seasonId: seasonId,
        serverUrl: serverUrl,
        token: token,
      );
      if (!mounted) return;
      // batch33-F1 切季竞态保护：快速切换季时旧请求响应后到，仅当前选中季的响应生效
      if (_selectedSeasonId != seasonId) return;
      setState(() {
        _episodes = resp.items;
        _loadingEpisodes = false;
      });
    } catch (_) {
      if (mounted) {
        // batch33-F3 同样按选中季校验后再清空，并提示加载失败，避免"暂无集数"误导
        if (_selectedSeasonId != seasonId) return;
        setState(() {
          _episodes = const <MediaItem>[];
          _loadingEpisodes = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('剧集加载失败，请稍后重试')),
        );
      }
    }
  }

  Future<void> _loadSimilarItems(String itemId) async {
    final auth = ref.read(authProvider);
    final serverUrl = auth.embyServerUrl;
    final token = auth.token;
    if (serverUrl == null || token == null) {
      setState(() => _loadingSimilar = false);
      return;
    }
    setState(() {
      _loadingSimilar = true;
    });
    try {
      final cachedRepo = ref.read(cachedMediaRepositoryProvider);
      final items = await cachedRepo.getSimilarItems(
        itemId,
        limit: 12,
        serverUrl: serverUrl,
        token: token,
      );
      if (!mounted) return;
      setState(() {
        _similarItems = items;
        _loadingSimilar = false;
      });
    } catch (_) {
      if (mounted) {
        setState(() {
          _similarItems = const <MediaItem>[];
          _loadingSimilar = false;
        });
      }
    }
  }

  void _selectSeason(String seasonId) {
    if (seasonId == _selectedSeasonId) return;
    setState(() {
      _selectedSeasonId = seasonId;
    });
    final item = _item;
    if (item != null) {
      _loadEpisodes(item.id, seasonId);
    }
  }

  /// 播放按钮是否可用：可播本体直接可用；剧集需选集已加载且存在可播集
  bool _playButtonEnabled(MediaItem item) {
    if (item.canPlay) return true;
    if (!item.isSeries) return false;
    return !_loadingEpisodes && _episodes.isNotEmpty;
  }

  /// 剧集目标集：优先续看集（有进度/未看完），否则第一集；无可播集返回 null
  MediaItem? _resolveSeriesEpisode() {
    if (_episodes.isEmpty) return null;
    return _episodes.firstWhere(
      (e) => e.hasProgress || !e.isWatched,
      orElse: () => _episodes.first,
    );
  }

  void _playItem(MediaItem item) {
    // 合集/人物/文件夹等不可播类型没有媒体流，禁止进入播放页
    if (!item.canPlay && !item.isSeries) return;
    // 剧集本体无媒体流：选集后播放目标集，队列沿用当前季集列表
    if (item.isSeries) {
      final target = _resolveSeriesEpisode();
      if (target == null) return;
      ref
          .read(playbackListProvider.notifier)
          .setPlaybackList(_episodes, target.id);
      context.push('/play/${target.id}', extra: target);
      return;
    }
    // 设置播放列表后再跳转（剧集使用 _episodes 作为播放列表）
    final items = item.type == 'Episode' ? _episodes : [item];
    ref.read(playbackListProvider.notifier).setPlaybackList(items, item.id);
    context.push('/play/${item.id}', extra: item);
  }

  void _toggleFavorite() {
    final item = _item;
    if (item == null) return;
    ref.read(favoritesProvider.notifier).toggleFavorite(item);
  }
}

// 顶部背景图占位

/// 图注标签3秒后自动淡出隐藏的图片组件
class _AutoHideLabelImage extends StatefulWidget {
  const _AutoHideLabelImage({
    required this.imageUrl,
    required this.hiResUrl,
    required this.width,
    required this.height,
    required this.label,
    required this.placeholderIcon,
    required this.heroTag,
    required this.headers,
    this.memCacheWidth = 500,
  });

  final String imageUrl;
  final String hiResUrl;
  final double width;
  final double height;
  final String label;
  final IconData placeholderIcon;
  final String heroTag;
  final Map<String, String> headers;
  final int memCacheWidth;

  @override
  State<_AutoHideLabelImage> createState() => _AutoHideLabelImageState();
}

class _AutoHideLabelImageState extends State<_AutoHideLabelImage> {
  bool _labelVisible = true;

  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) setState(() => _labelVisible = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Hero(
          tag: widget.heroTag,
          child: GestureDetector(
            onTap: () => showFullScreenImageViewer(
              context,
              widget.hiResUrl,
              headers: widget.headers.isNotEmpty ? widget.headers : null,
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: CachedNetworkImage(
                imageUrl: widget.imageUrl,
                cacheManager: AppImageCacheManager.thumbnail,
                width: widget.width,
                height: widget.height,
                fit: BoxFit.cover,
                httpHeaders: widget.headers.isNotEmpty ? widget.headers : null,
                memCacheWidth: widget.memCacheWidth,
                placeholder: (_, __) => Container(
                  width: widget.width,
                  height: widget.height,
                  color: scheme.onSurface.withValues(alpha: 0.1),
                  child: const Center(child: CircularProgressIndicator()),
                ),
                errorWidget: (_, __, ___) => Container(
                  width: widget.width,
                  height: widget.height,
                  color: scheme.onSurface.withValues(alpha: 0.1),
                  child: Icon(widget.placeholderIcon,
                      size: 36, color: scheme.onSurfaceVariant),
                ),
              ),
            ),
          ),
        ),
        AnimatedSize(
          duration: const Duration(milliseconds: 300),
          child: _labelVisible
              ? Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(
                    widget.label,
                    style: TextStyle(
                      fontSize: 11,
                      color: scheme.onSurfaceVariant,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                )
              : const SizedBox.shrink(),
        ),
      ],
    );
  }
}
