import 'dart:io';
import '../../utils/logger.dart';
import '../../utils/colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:photo_manager/photo_manager.dart';
import '../../providers/local_video_provider.dart';
import '../../models/local_video_item.dart';
import '../../services/local_video_service.dart';
import '../../services/tmdb_service.dart';
import '../../services/scrape_service.dart';
import '../../services/scrape_media_store.dart';
import 'person_detail_view.dart';
import '../../widgets/local/local_images.dart';
import '../../utils/constants.dart';

/// 本地视频详情页（P1 #7）
class LocalDetailPage extends ConsumerStatefulWidget {
  // 播放回调（列表页注入）
  const LocalDetailPage({super.key, required this.item, this.onPlay});
  final LocalVideoItem item;
  final VoidCallback? onPlay;

  @override
  ConsumerState<LocalDetailPage> createState() => _LocalDetailPageState();
}

class _LocalDetailPageState extends ConsumerState<LocalDetailPage> {
  /// 缓存继续观看进度 future，避免 ref.watch 触发 rebuild 时重新请求
  late final Future<int?> _resumeFuture =
      LocalVideoService().readResumeMs(widget.item.pathHash);

  /// 评论 future（P3）：缓存于 State，避免每次 build 重复请求 TMDB；刷新/换片时重建
  Future<List<Map<String, dynamic>>>? _reviewsFuture;

  /// 相关推荐 future：缓存于 State，避免每次 build 重复请求 TMDB；换片时重建
  Future<List<Map<String, dynamic>>>? _recsFuture;

  /// 演员头像本地文件探测 future 缓存（personId -> future）：
  /// future 不能内联写在 build 里，否则每次 rebuild（如切换收藏）都会重新 stat，
  /// 头像会闪回 CDN 图。
  final Map<int, Future<File?>> _castAvatarFutures = {};

  Future<File?> _castAvatarFuture(int personId) =>
      _castAvatarFutures.putIfAbsent(personId,
          () => ScrapeMediaStore.castFileForVideo(personId, widget.item.path));

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final localState = ref.watch(localVideoProvider);
    final scraped = localState.scrapedMap[widget.item.pathHash];
    final isFav = localState.favoriteHashes.contains(widget.item.pathHash);
    // batch127-F1 本地已入库 TMDB ID 按媒体类型分开建集合：
    // 电影/剧集 ID 空间独立，混合集合会在跨类型同号时误标"已入库"
    final localMovieTmdbIds = localState.scrapedMap.values
        .where((s) => s.type == 'movie')
        .map((s) => s.tmdbId)
        .toSet();
    final localTvTmdbIds = localState.scrapedMap.values
        .where((s) => s.type == 'tv')
        .map((s) => s.tmdbId)
        .toSet();
    final totalMs = widget.item.duration.inMilliseconds;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // 顶部 backdrop：标题+播放按钮叠在底部渐变上（对齐在线 Emby 详情）
          SliverAppBar(
            expandedHeight: 280,
            pinned: true,
            backgroundColor: scheme.surface,
            actions: [
              // 重新刮削（解决旧缓存无演员头像问题）
              IconButton(
                icon: const Icon(Icons.refresh, color: Colors.white),
                tooltip: '重新刮削元数据',
                onPressed: () async {
                  final messenger = ScaffoldMessenger.of(context);
                  final oldScraped = ref
                      .read(localVideoProvider)
                      .scrapedMap[widget.item.pathHash];
                  messenger
                      .showSnackBar(const SnackBar(content: Text('正在重新刮削…')));
                  try {
                    final result = await ScrapeService.scrapeFile(
                      widget.item.pathHash,
                      widget.item.name,
                    );
                    if (result != null) {
                      // 拉取全部候选海报和背景图，供用户滑动选择
                      List<String> allPosters = [];
                      List<String> allBackdrops = [];
                      try {
                        if (result.tmdbId != null) {
                          if (result.type == 'tv') {
                            final imgs =
                                await TmdbService.getTvImages(result.tmdbId!);
                            allPosters = imgs.posters;
                            allBackdrops = imgs.backdrops;
                          } else {
                            final imgs = await TmdbService.getMovieImages(
                                result.tmdbId!);
                            allPosters = imgs.posters;
                            allBackdrops = imgs.backdrops;
                          }
                        }
                      } catch (e) { AppLogger.warn('加载详情失败', data: {'error': e.toString()}); }
                      // 保证当前主图在列表里
                      if (result.posterPath != null &&
                          !allPosters.contains(result.posterPath)) {
                        allPosters.insert(0, result.posterPath!);
                      }
                      if (result.backdropPath != null &&
                          !allBackdrops.contains(result.backdropPath)) {
                        allBackdrops.insert(0, result.backdropPath!);
                      }
                      // 有旧数据或有多张候选图 → 弹窗让用户选
                      if (context.mounted &&
                          (oldScraped != null ||
                              allPosters.isNotEmpty ||
                              allBackdrops.isNotEmpty)) {
                        String selectedPoster = result.posterPath ?? '';
                        String selectedBackdrop = result.backdropPath ?? '';
                        // PageController 必须在弹窗外创建，否则 setD 重建时会重置滚动位置
                        final posterController = PageController(
                          viewportFraction: 0.45,
                          initialPage: allPosters.isEmpty
                              ? 0
                              : allPosters
                                  .indexOf(selectedPoster)
                                  .clamp(0, allPosters.length - 1),
                        );
                        final backdropController = PageController(
                          viewportFraction: 0.8,
                          initialPage: allBackdrops.isEmpty
                              ? 0
                              : allBackdrops
                                  .indexOf(selectedBackdrop)
                                  .clamp(0, allBackdrops.length - 1),
                        );
                        bool? confirmed;
                        try {
                          confirmed = await showDialog<bool>(
                          context: context,
                          builder: (_) => StatefulBuilder(
                            builder: (ctx, setD) => AlertDialog(
                              backgroundColor: surfaceColorL2,
                              title: const Text('刮削完成，滑动选择图片',
                                  style: TextStyle(
                                      color: Colors.white, fontSize: 16)),
                              content: SizedBox(
                                width: double.infinity,
                                height: 420,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text('海报（${allPosters.length} 张）',
                                        style: const TextStyle(
                                            color: Colors.white70,
                                            fontSize: 12)),
                                    const SizedBox(height: 4),
                                    SizedBox(
                                      height: 130,
                                      child: allPosters.isEmpty
                                          ? const Center(
                                              child: Icon(Icons.image,
                                                  color: Colors.grey))
                                          : PageView.builder(
                                              itemCount: allPosters.length,
                                              controller: posterController,
                                              onPageChanged: (i) => setD(() =>
                                                  selectedPoster =
                                                      allPosters[i]),
                                              itemBuilder: (_, i) {
                                                final p = allPosters[i];
                                                final selected =
                                                    p == selectedPoster;
                                                return GestureDetector(
                                                  onTap: () {
                                                    setD(() =>
                                                        selectedPoster = p);
                                                    posterController
                                                        .animateToPage(i,
                                                            duration:
                                                                const Duration(
                                                                    milliseconds:
                                                                        200),
                                                            curve:
                                                                Curves.easeOut);
                                                  },
                                                  child: Container(
                                                    margin: const EdgeInsets
                                                        .symmetric(
                                                        horizontal: 4),
                                                    decoration: BoxDecoration(
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              6),
                                                      border: Border.all(
                                                        color: selected
                                                            ? Colors.pinkAccent
                                                            : Colors
                                                                .transparent,
                                                        width: 2,
                                                      ),
                                                    ),
                                                    child: ClipRRect(
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              4),
                                                      child: CachedNetworkImage(
                                                        imageUrl: TmdbService
                                                            .posterUrl(p,
                                                                size: 'w185'),
                                                        fit: BoxFit.cover,
                                                        placeholder: (_, __) =>
                                                            ColoredBox(
                                                                color: scheme
                                                                    .surfaceContainerHighest),
                                                        errorWidget: (_, __, ___) =>
                                                            Center(
                                                                child: Icon(
                                                                    Icons
                                                                        .broken_image,
                                                                    color: scheme.onSurface
                                                                        .withValues(alpha: 0.5)),
                                                              ),
                                                      ),
                                                    ),
                                                  ),
                                                );
                                              },
                                            ),
                                    ),
                                    const SizedBox(height: 12),
                                    Text('背景图（${allBackdrops.length} 张）',
                                        style: const TextStyle(
                                            color: Colors.white70,
                                            fontSize: 12)),
                                    const SizedBox(height: 4),
                                    SizedBox(
                                      height: 90,
                                      child: allBackdrops.isEmpty
                                          ? const Center(
                                              child: Icon(Icons.image,
                                                  color: Colors.grey))
                                          : PageView.builder(
                                              itemCount: allBackdrops.length,
                                              controller: backdropController,
                                              onPageChanged: (i) => setD(() =>
                                                  selectedBackdrop =
                                                      allBackdrops[i]),
                                              itemBuilder: (_, i) {
                                                final b = allBackdrops[i];
                                                final selected =
                                                    b == selectedBackdrop;
                                                return GestureDetector(
                                                  onTap: () {
                                                    setD(() =>
                                                        selectedBackdrop = b);
                                                    backdropController
                                                        .animateToPage(i,
                                                            duration:
                                                                const Duration(
                                                                    milliseconds:
                                                                        200),
                                                            curve:
                                                                Curves.easeOut);
                                                  },
                                                  child: Container(
                                                    margin: const EdgeInsets
                                                        .symmetric(
                                                        horizontal: 4),
                                                    decoration: BoxDecoration(
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              6),
                                                      border: Border.all(
                                                        color: selected
                                                            ? Colors.pinkAccent
                                                            : Colors
                                                                .transparent,
                                                        width: 2,
                                                      ),
                                                    ),
                                                    child: ClipRRect(
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              4),
                                                      child: CachedNetworkImage(
                                                        imageUrl: TmdbService
                                                            .backdropUrl(b,
                                                                size: 'w300'),
                                                        fit: BoxFit.cover,
                                                        placeholder: (_, __) =>
                                                            ColoredBox(
                                                                color: scheme
                                                                    .surfaceContainerHighest),
                                                        errorWidget: (_, __, ___) =>
                                                            Center(
                                                                child: Icon(
                                                                    Icons
                                                                        .broken_image,
                                                                    color: scheme.onSurface
                                                                        .withValues(alpha: 0.5)),
                                                              ),
                                                      ),
                                                    ),
                                                  ),
                                                );
                                              },
                                            ),
                                    ),
                                  ],
                                ),
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.of(ctx).pop(false),
                                  child: const Text('保留旧图片',
                                      style: TextStyle(color: Colors.grey)),
                                ),
                                ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.pinkAccent),
                                  onPressed: () => Navigator.of(ctx).pop(true),
                                  child: const Text('使用选中图片',
                                      style: TextStyle(color: Colors.white)),
                                ),
                              ],
                            ),
                          ),
                        );
                        } finally {
                          posterController.dispose();
                          backdropController.dispose();
                        }
                        if (confirmed == true) {
                          // 用用户选中的图片路径覆盖 result
                          final newResult = ScrapedMedia(
                            tmdbId: result.tmdbId,
                            type: result.type,
                            title: result.title,
                            year: result.year,
                            posterPath: selectedPoster.isEmpty
                                ? result.posterPath
                                : selectedPoster,
                            backdropPath: selectedBackdrop.isEmpty
                                ? result.backdropPath
                                : selectedBackdrop,
                            overview: result.overview,
                            rating: result.rating,
                            genres: result.genres,
                            cast: result.cast,
                            directors: result.directors,
                            studios: result.studios,
                            imdbId: result.imdbId,
                            stillPath: result.stillPath,
                            episodeTitle: result.episodeTitle,
                            season: result.season,
                            episode: result.episode,
                            tvId: result.tvId,
                            certification: result.certification,
                            lowConfidence: result.lowConfidence,
                            scrapedAt: result.scrapedAt,
                          );
                          await ScrapeService.saveCache(
                              widget.item.pathHash, newResult);
                          await ScrapeMediaStore.save(widget.item, newResult);
                          await ScrapeMediaStore.forceOverwriteSiblingImages(
                              widget.item);
                          final cached = Map<String, ScrapedMedia>.from(
                              ref.read(localVideoProvider).scrapedMap);
                          cached[widget.item.pathHash] = newResult;
                          ref
                              .read(localVideoProvider.notifier)
                              .updateScrapedMap(cached);
                          if (context.mounted) {
                            // 重刮换片后重置评论/推荐 future，随新 tmdbId 重新加载
                            setState(() {
                              _reviewsFuture = null;
                              _recsFuture = null;
                            });
                            messenger.showSnackBar(
                                const SnackBar(content: Text('已保存选中的图片')));
                          }
                        } else {
                          // 保留旧：只保存元数据不覆盖视频旁图片
                          await ScrapeService.saveCache(
                              widget.item.pathHash, result);
                          // batch52-F1：磁盘 .nfo/中央 JSON 同步新元数据（不下载图片，尊重"保留旧图片"）
                          await ScrapeMediaStore.save(widget.item, result,
                              downloadImages: false);
                          final cached = Map<String, ScrapedMedia>.from(
                              ref.read(localVideoProvider).scrapedMap);
                          cached[widget.item.pathHash] = result;
                          ref
                              .read(localVideoProvider.notifier)
                              .updateScrapedMap(cached);
                          if (context.mounted) {
                            // 换片后评论/推荐随新 tmdbId 重新加载
                            setState(() {
                              _reviewsFuture = null;
                              _recsFuture = null;
                            });
                            messenger.showSnackBar(
                                const SnackBar(content: Text('已保留旧图片')));
                          }
                        }
                      } else {
                        // 无旧数据也无候选图，直接保存
                        await ScrapeService.saveCache(
                            widget.item.pathHash, result);
                        await ScrapeMediaStore.save(widget.item, result);
                        final cached = Map<String, ScrapedMedia>.from(
                            ref.read(localVideoProvider).scrapedMap);
                        cached[widget.item.pathHash] = result;
                        ref
                            .read(localVideoProvider.notifier)
                            .updateScrapedMap(cached);
                        if (context.mounted) {
                          // 换片后评论/推荐随新 tmdbId 重新加载
                          setState(() {
                            _reviewsFuture = null;
                            _recsFuture = null;
                          });
                          messenger.showSnackBar(
                              const SnackBar(content: Text('刮削完成')));
                        }
                      }
                    } else {
                      // 系统媒体库 path 为空，用 assetId/文件名兜底，失败历史可定位
                      await ScrapeMediaStore.recordHistory(
                        videoPath: widget.item.path.isEmpty
                            ? (widget.item.assetId ?? widget.item.name)
                            : widget.item.path,
                        status: 'failed',
                        matchedTitle: widget.item.name,
                        error: '未找到匹配结果',
                      );
                      messenger.showSnackBar(
                          const SnackBar(content: Text('未找到匹配结果')));
                    }
                  } catch (e) {
                    await ScrapeMediaStore.recordHistory(
                      videoPath: widget.item.path.isEmpty
                          ? (widget.item.assetId ?? widget.item.name)
                          : widget.item.path,
                      status: 'failed',
                      matchedTitle: widget.item.name,
                      error: e.toString(),
                    );
                    messenger.showSnackBar(SnackBar(content: Text('刮削失败: $e')));
                  }
                },
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  scraped?.backdropPath != null
                      ? LocalBackdropImage(
                          item: widget.item,
                          backdropPath: scraped!.backdropPath,
                          scraped: scraped)
                      : Container(color: scheme.surfaceContainerHighest),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.transparent,
                          Colors.black.withValues(alpha: 0.85)
                        ],
                      ),
                    ),
                  ),
                  Positioned(
                    left: 16,
                    right: 16,
                    bottom: 16,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          scraped?.title ?? widget.item.name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            shadows: [
                              Shadow(blurRadius: 4, color: Colors.black54)
                            ],
                          ),
                        ),
                        const SizedBox(height: 4),
                        // 电视剧：显示 S01E01 · 单集标题
                        if (scraped?.type == 'tv' &&
                            scraped?.season != null &&
                            scraped?.episode != null)
                          Text(
                            'S${scraped!.season!.toString().padLeft(2, '0')}E${scraped.episode!.toString().padLeft(2, '0')}'
                            '${scraped.episodeTitle != null && scraped.episodeTitle!.isNotEmpty ? ' · ${scraped.episodeTitle}' : ''}',
                            style: const TextStyle(
                              color: Colors.pinkAccent,
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              shadows: [
                                Shadow(blurRadius: 4, color: Colors.black54)
                              ],
                            ),
                          ),
                        const SizedBox(height: 4),
                        Text(
                          '${scraped?.year ?? ''} · ${widget.item.durationLabel}${scraped?.rating != null ? ' · ★${scraped!.rating!.toStringAsFixed(1)}' : ''}',
                          style: const TextStyle(
                              color: Colors.white70, fontSize: 13),
                        ),
                        const SizedBox(height: 12),
                        // 操作行
                        Row(
                          children: [
                            FutureBuilder<int?>(
                              future: _resumeFuture,
                              builder: (_, snap) {
                                final ms = snap.data;
                                final progress = totalMs > 0 && ms != null
                                    ? (ms / totalMs).clamp(0.0, 1.0)
                                    : 0.0;
                                return ElevatedButton.icon(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.white,
                                    foregroundColor: Colors.black87,
                                    padding: const EdgeInsets.symmetric(horizontal: kSpacingLg, vertical: kSpacingSm),
                                    shape: RoundedRectangleBorder(
                                        borderRadius:
                                            BorderRadius.circular(20)),
                                  ),
                                  icon: const Icon(Icons.play_arrow, size: 18),
                                  label: Text(
                                    progress > 0.02
                                        ? '继续观看 ${(progress * 100).round()}%'
                                        : '立即播放',
                                    style: const TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600),
                                  ),
                                  onPressed: () {
                                    Navigator.pop(context);
                                    widget.onPlay?.call();
                                  },
                                );
                              },
                            ),
                            const SizedBox(width: 8),
                            IconButton(
                              onPressed: () => ref
                                  .read(localVideoProvider.notifier)
                                  .toggleFavorite(widget.item.pathHash),
                              icon: Icon(
                                  isFav
                                      ? Icons.favorite
                                      : Icons.favorite_border,
                                  color: isFav ? Colors.pink : Colors.white),
                              tooltip: isFav ? '取消收藏' : '收藏',
                            ),
                            IconButton(
                              // 系统媒体库 item path 为空：经 assetId 延迟取真实路径再分享
                              onPressed: () async {
                                final messenger = ScaffoldMessenger.of(context);
                                var sharePath = widget.item.path;
                                if (sharePath.isEmpty &&
                                    widget.item.assetId != null) {
                                  try {
                                    // fromId 可能返回 null（资产已被删除等），需判空后再访问 file
                                    final entity = await AssetEntity.fromId(
                                        widget.item.assetId!);
                                    final file = await entity?.file;
                                    sharePath = file?.path ?? '';
                                  } catch (_) {
                                    sharePath = '';
                                  }
                                }
                                if (sharePath.isEmpty) {
                                  messenger.showSnackBar(const SnackBar(
                                      content: Text('该文件暂不支持分享')));
                                  return;
                                }
                                await SharePlus.instance.share(
                                  ShareParams(
                                      files: [XFile(sharePath)],
                                      subject: widget.item.name),
                                );
                              },
                              icon:
                                  const Icon(Icons.share, color: Colors.white),
                              tooltip: '分享',
                            ),
                            IconButton(
                              onPressed: () async {
                                final ok = await showDialog<bool>(
                                  context: context,
                                  builder: (_) => AlertDialog(
                                    title: const Text('删除视频'),
                                    content: Text(
                                        '确定删除 ${widget.item.name} 吗？此操作不可恢复。'),
                                    actions: [
                                      TextButton(
                                          onPressed: () =>
                                              Navigator.pop(context, false),
                                          child: const Text('取消')),
                                      TextButton(
                                        onPressed: () =>
                                            Navigator.pop(context, true),
                                        style: TextButton.styleFrom(
                                            foregroundColor: Colors.red),
                                        child: const Text('删除'),
                                      ),
                                    ],
                                  ),
                                );
                                if (ok == true) {
                                  // 仅真正删除成功才返回列表；用户取消系统删除确认时不跳页
                                  final deleted = await ref
                                      .read(localVideoProvider.notifier)
                                      .deleteByIds({widget.item.id});
                                  if (context.mounted && deleted > 0)
                                    Navigator.pop(context);
                                }
                              },
                              icon: const Icon(Icons.delete_outline,
                                  color: Colors.white),
                              tooltip: '删除',
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ..._buildPosterThumbRow(context, scraped),
                  ..._buildMetaChips(scraped, scheme),
                  ..._buildOverviewSection(scraped),
                  ..._buildCastRow(context, scraped, scheme),
                  ..._buildRecommendations(
                      scraped, localTvTmdbIds, localMovieTmdbIds),
                  ..._buildExternalLinks(context, scraped),
                  ..._buildAddedAt(scraped),
                  ..._buildReviews(scraped),
                  ..._buildMediaInfo(scraped),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// posterThumb
  List<Widget> _buildPosterThumbRow(
      BuildContext context, ScrapedMedia? scraped) {
    if (scraped?.posterPath == null) return const [];
    return [
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 海报（点击放大，本地 .nfo 旁原图优先，无本地回退 CDN）
          GestureDetector(
            onTap: () => _openImageViewer(
              context,
              TmdbService.posterUrl(scraped!.posterPath!),
              localFile: ScrapeMediaStore.posterFile(widget.item),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: SizedBox(
                width: 90,
                height: 135,
                child: LocalPosterImage(
                  item: widget.item,
                  posterPath: scraped!.posterPath,
                  fit: BoxFit.cover,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          // 缩略图（点击放大，本地原图优先）：电视剧优先单集剧照，电影用 backdrop
          Expanded(
            child: Builder(builder: (_) {
              final isTvStill = scraped!.type == 'tv' &&
                  scraped!.stillPath != null &&
                  scraped!.stillPath!.isNotEmpty;
              final cdnUrl = isTvStill
                  ? TmdbService.posterUrl(scraped!.stillPath!)
                  : (scraped!.backdropPath != null
                      ? TmdbService.backdropUrl(scraped!.backdropPath!)
                      : null);
              return GestureDetector(
                onTap: cdnUrl != null
                    ? () => _openImageViewer(
                          context,
                          cdnUrl,
                          localFile: isTvStill
                              ? ScrapeMediaStore.stillFile(widget.item)
                              : ScrapeMediaStore.backdropFile(widget.item),
                        )
                    : null,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: SizedBox(
                    height: 135,
                    width: double.infinity,
                    child: isTvStill
                        ? LocalStillImage(
                            item: widget.item,
                            stillPath: scraped!.stillPath,
                            fit: BoxFit.cover,
                          )
                        : LocalBackdropImage(
                            item: widget.item,
                            backdropPath: scraped!.backdropPath,
                            scraped: scraped,
                            fit: BoxFit.cover,
                          ),
                  ),
                ),
              );
            }),
          ),
        ],
      ),
      const SizedBox(height: 12),
    ];
  }

  /// metaChips
  List<Widget> _buildMetaChips(ScrapedMedia? scraped, ColorScheme scheme) {
    if (scraped == null || scraped.genres.isEmpty) return const [];
    return [
      Wrap(
        spacing: 6,
        runSpacing: 4,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          ...scraped.genres.map((g) => Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: scheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  g
                      .replaceAll('&amp;', '&')
                      .replaceAll('&lt;', '<')
                      .replaceAll('&gt;', '>')
                      .replaceAll('&quot;', '"'),
                  style: const TextStyle(fontSize: 11),
                ),
              )),
          if (scraped.year != null)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: scheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(4),
              ),
              child:
                  Text('${scraped.year}', style: const TextStyle(fontSize: 11)),
            ),
          if (scraped.rating != null)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: Colors.amber.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                const Icon(Icons.star, size: 12, color: Colors.amber),
                const SizedBox(width: 2),
                Text(scraped.rating!.toStringAsFixed(1),
                    style: const TextStyle(fontSize: 11)),
              ]),
            ),
        ],
      ),
      const SizedBox(height: 16),
    ];
  }

  /// overview
  List<Widget> _buildOverviewSection(ScrapedMedia? scraped) {
    if (scraped?.overview == null || scraped!.overview!.isEmpty)
      return const [];
    return [
      _ExpandableOverview(text: scraped.overview!),
      const SizedBox(height: 20),
    ];
  }

  /// cast
  List<Widget> _buildCastRow(
      BuildContext context, ScrapedMedia? scraped, ColorScheme scheme) {
    if (scraped == null || scraped.cast.isEmpty) return const [];
    return [
      const Text('演员',
          style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
      const SizedBox(height: 8),
      SizedBox(
        height: 120,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          itemCount: scraped.cast.length,
          separatorBuilder: (_, __) => const SizedBox(width: 12),
          itemBuilder: (_, i) {
            final c = scraped.cast[i];
            final profile = c['profilePath'];
            final personId = int.tryParse(c['id'] ?? '');
            return GestureDetector(
              onTap: () {
                if (personId != null && personId > 0) {
                  Navigator.push(
                    context,
                    MaterialPageRoute<Widget>(
                      builder: (_) => PersonDetailPage(
                        personId: personId,
                        name: c['name'] ?? '',
                        profilePath: profile,
                      ),
                    ),
                  );
                } else if (profile != null && profile.isNotEmpty) {
                  _openImageViewer(context, TmdbService.personUrl(profile));
                }
              },
              child: Column(
                children: [
                  ClipOval(
                    child: SizedBox(
                      width: 64,
                      height: 64,
                      child: personId != null && personId > 0
                          ? FutureBuilder<File?>(
                              future: _castAvatarFuture(personId),
                              builder: (_, snap) {
                                if (snap.hasData && snap.data != null) {
                                  return Image.file(snap.data!,
                                      fit: BoxFit.cover);
                                }
                                return _castAvatar(profile, scheme);
                              },
                            )
                          : _castAvatar(profile, scheme),
                    ),
                  ),
                  const SizedBox(height: 4),
                  SizedBox(
                    width: 72,
                    child: Text(
                      c['name'] ?? '',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 11),
                    ),
                  ),
                  if ((c['role'] ?? '').isNotEmpty ||
                      (c['character'] ?? '').isNotEmpty)
                    SizedBox(
                      width: 72,
                      child: Text(
                        c['character'] ?? c['role'] ?? '',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        style:
                            const TextStyle(fontSize: 11, color: Colors.white54),
                      ),
                    ),
                ],
              ),
            );
          },
        ),
      ),
    ];
  }

  /// recs
  List<Widget> _buildRecommendations(ScrapedMedia? scraped,
      Set<int> localTvTmdbIds, Set<int> localMovieTmdbIds) {
    if (scraped == null || scraped.tmdbId <= 0) return const [];
    return [
      const SizedBox(height: 20),
      const Text('相关推荐',
          style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
      const SizedBox(height: 8),
      SizedBox(
        height: 180,
        child: FutureBuilder<List<Map<String, dynamic>>>(
          future: _recsFuture ??= scraped.type == 'tv'
              ? TmdbService.getTvRecommendations(scraped.tvId ?? scraped.tmdbId)
              : TmdbService.getRecommendations(scraped.tmdbId),
          builder: (_, snap) {
            if (!snap.hasData || snap.data!.isEmpty) {
              return const SizedBox.shrink();
            }
            final recs = snap.data!.take(10).toList();
            return ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: recs.length,
              separatorBuilder: (_, __) => const SizedBox(width: 10),
              itemBuilder: (_, i) {
                final r = recs[i];
                final poster = r['poster_path'] as String?;
                final scheme = Theme.of(context).colorScheme;
                // 推荐列表按 scraped.type 分流（纯电影/纯剧集），
                // 用对应类型的已入库集合判断
                final inLibrary =
                    (scraped.type == 'tv' ? localTvTmdbIds : localMovieTmdbIds)
                        .contains(r['id']);
                return SizedBox(
                  width: 110,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Stack(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(kRadiusMd),
                            child: poster != null
                                ? CachedNetworkImage(
                                    imageUrl: TmdbService.posterUrl(poster),
                                    height: 140,
                                    width: 110,
                                    fit: BoxFit.cover,
                                    placeholder: (_, __) => ColoredBox(
                                        color: scheme.surfaceContainerHighest),
                                    errorWidget: (_, __, ___) => ColoredBox(
                                        color: scheme.surfaceContainerHighest),
                                  )
                                : Container(
                                    height: 140,
                                    width: 110,
                                    color: scheme.surfaceContainerHighest),
                          ),
                          if (inLibrary)
                            Positioned(
                              top: 4,
                              left: 4,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                    color: Colors.green,
                                    borderRadius: BorderRadius.circular(4)),
                                child: const Text('已入库',
                                    style: TextStyle(
                                        fontSize: 11,
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold)),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        r['title'] ?? r['name'] ?? '',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 11),
                      ),
                    ],
                  ),
                );
              },
            );
          },
        ),
      ),
    ];
  }

  /// links
  List<Widget> _buildExternalLinks(
      BuildContext context, ScrapedMedia? scraped) {
    if (scraped == null || scraped.tmdbId <= 0) return const [];
    return [
      const SizedBox(height: 20),
      const Text('外部链接',
          style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
      const SizedBox(height: 8),
      Wrap(
        spacing: 8,
        children: [
          ActionChip(
            avatar: const Icon(Icons.link, size: 16),
            label: const Text('TheMovieDb'),
            onPressed: () => _openTmdbUrl(scraped.tmdbId, scraped.type),
          ),
          if (scraped.imdbId != null && scraped.imdbId!.isNotEmpty)
            ActionChip(
              avatar: const Icon(Icons.movie, size: 16),
              label: const Text('IMDb'),
              onPressed: () async {
                await launchUrl(
                  Uri.parse('https://www.imdb.com/title/${scraped.imdbId}'),
                  mode: LaunchMode.externalApplication,
                );
              },
            ),
        ],
      ),
    ];
  }

  /// addedAt
  List<Widget> _buildAddedAt(ScrapedMedia? scraped) {
    if (scraped == null || scraped.scrapedAt <= 0) return const [];
    return [
      const SizedBox(height: 16),
      Text(
        '加入时间: ${DateTime.fromMillisecondsSinceEpoch(scraped.scrapedAt).toString().substring(0, 16)}',
        style: const TextStyle(color: Colors.white54, fontSize: 12),
      ),
    ];
  }

  /// reviews
  List<Widget> _buildReviews(ScrapedMedia? scraped) {
    if (scraped == null || scraped.tmdbId <= 0) return const [];
    return [
      const SizedBox(height: 20),
      const Text('评论',
          style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
      const SizedBox(height: 8),
      FutureBuilder<List<Map<String, dynamic>>>(
        future: _reviewsFuture ??= ScrapeService.fetchReviews(
            scraped.type, scraped.tvId ?? scraped.tmdbId),
        builder: (_, snap) {
          if (snap.hasError) {
            return _retryReviews(scraped, failed: true);
          }
          if (!snap.hasData || snap.data!.isEmpty) {
            return _retryReviews(scraped);
          }
          return Column(
            children: snap.data!.map((r) {
              final author = r['author'] ?? '';
              final content = r['content'] ?? '';
              final rating = r['author_details']?['rating'];
              return Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.white10,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.person,
                            size: 14, color: Colors.white54),
                        const SizedBox(width: 4),
                        Text(author,
                            style: const TextStyle(
                                fontSize: 12, fontWeight: FontWeight.w600)),
                        if (rating != null) ...[
                          const SizedBox(width: 8),
                          Text('★$rating',
                              style: const TextStyle(
                                  fontSize: 11, color: Colors.amber)),
                        ],
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(content,
                        style: const TextStyle(
                            fontSize: 12, color: Colors.white70)),
                  ],
                ),
              );
            }).toList(),
          );
        },
      ),
    ];
  }

  /// mediaInfo
  List<Widget> _buildMediaInfo(ScrapedMedia? scraped) {
    return [
      const SizedBox(height: 16),
      const Text('媒体信息',
          style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
      const SizedBox(height: 8),
      if (scraped != null && scraped.directors.isNotEmpty)
        _infoRow('导演', scraped.directors.join(' / ')),
      if (scraped != null && scraped.studios.isNotEmpty)
        _infoRow('出品', scraped.studios.join(' / ')),
      _infoRow('分辨率', widget.item.resolutionLabel),
      _infoRow('时长', widget.item.durationLabel),
      _infoRow('大小', widget.item.sizeLabel),
    ];
  }

  /// 信息行
  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 70,
            child: Text(label,
                style: const TextStyle(color: Colors.white54, fontSize: 12)),
          ),
          Expanded(
              child: Text(value,
                  style: const TextStyle(color: Colors.white, fontSize: 12))),
        ],
      ),
    );
  }

  /// 评论为空/加载失败时的占位 + 手动刷新（P3：失败可重试）
  Widget _retryReviews(ScrapedMedia scraped, {bool failed = false}) {
    final scheme = Theme.of(context).colorScheme;
    return Row(
      children: [
        Text(
          failed ? '评论加载失败' : '暂无评论',
          style: TextStyle(color: scheme.onSurfaceVariant, fontSize: 12),
        ),
        TextButton.icon(
          icon: const Icon(Icons.refresh, size: 14),
          label: const Text('刷新', style: TextStyle(fontSize: 12)),
          onPressed: () => setState(() {
            _reviewsFuture = ScrapeService.fetchReviews(
              scraped.type,
              scraped.tvId ?? scraped.tmdbId,
              force: true,
            );
          }),
        ),
      ],
    );
  }

  /// 打开 TMDB 网页
  Widget _castAvatar(String? profile, ColorScheme scheme) {
    final placeholder = ColoredBox(
      color: scheme.surfaceContainerHighest,
      child: Center(
        child: Icon(Icons.person,
            size: 32, color: scheme.onSurface.withValues(alpha: 0.5)),
      ),
    );
    if (profile != null && profile.isNotEmpty) {
      return CachedNetworkImage(
        imageUrl: TmdbService.personUrl(profile, size: 'w185'),
        fit: BoxFit.cover,
        placeholder: (_, __) => ColoredBox(color: scheme.surfaceContainerHighest),
        errorWidget: (_, __, ___) => placeholder,
      );
    }
    return placeholder;
  }

  void _openTmdbUrl(int tmdbId, String type) async {
    final url = type == 'tv'
        ? 'https://www.themoviedb.org/tv/$tmdbId'
        : 'https://www.themoviedb.org/movie/$tmdbId';
    await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
  }

  /// 全屏查看图片（点击海报/缩略图放大）：本地 .nfo 旁原图优先（更高清），无本地回退 CDN
  void _openImageViewer(BuildContext context, String url,
      {Future<File?>? localFile}) {
    Navigator.push(
      context,
      MaterialPageRoute<Widget>(
        builder: (_) => Scaffold(
          backgroundColor: Colors.black,
          appBar: AppBar(
              backgroundColor: Colors.transparent,
              iconTheme: const IconThemeData(color: Colors.white)),
          body: Center(
            child: InteractiveViewer(
              child: localFile != null
                  ? FutureBuilder<File?>(
                      future: localFile,
                      builder: (_, snap) => snap.data != null
                          ? Image.file(snap.data!, fit: BoxFit.contain)
                          : CachedNetworkImage(
                              imageUrl: url, fit: BoxFit.contain),
                    )
                  : CachedNetworkImage(imageUrl: url, fit: BoxFit.contain),
            ),
          ),
        ),
      ),
    );
  }
}

/// 可展开/收起的简介（对齐在线详情）
class _ExpandableOverview extends StatefulWidget {
  const _ExpandableOverview({required this.text});
  final String text;

  @override
  State<_ExpandableOverview> createState() => _ExpandableOverviewState();
}

class _ExpandableOverviewState extends State<_ExpandableOverview> {
  bool _expanded = false;
  static const _maxLines = 4;

  @override
  Widget build(BuildContext context) {
    final style = TextStyle(fontSize: 13, color: Theme.of(context).colorScheme.onSurface, height: 1.5);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('简介',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
        const SizedBox(height: 8),
        Text(
          widget.text,
          style: style,
          maxLines: _expanded ? null : _maxLines,
          overflow: _expanded ? null : TextOverflow.ellipsis,
        ),
        if (widget.text.length > 120)
          TextButton(
            onPressed: () => setState(() => _expanded = !_expanded),
            style: TextButton.styleFrom(
                padding: EdgeInsets.zero, minimumSize: const Size(0, 32)),
            child: Text(_expanded ? '收起' : '展开',
                style: const TextStyle(fontSize: 13)),
          ),
      ],
    );
  }
}
