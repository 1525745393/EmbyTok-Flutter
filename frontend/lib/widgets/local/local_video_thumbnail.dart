// 本地视频统一缩略图组件
//
// 缩略图来源按优先级收口为单一组件，避免列表/网格/文件夹卡片各写一套渲染分支：
// 1. 刮削得到的 TMDB 海报（scraped.posterPath，走 CDN）；
// 2. 视频旁/中央沙箱本地海报文件（ScrapeMediaStore.posterFile）；
// 3. 系统图库封面（photo_manager，仅 assetId 非空的相册资产可取）；
// 4. 本地真实文件首帧（LocalFrameExtractor，localDir 扫入、无 assetId 的视频兜底）；
// 5. 以上均无 → 灰色兜底图标。
import 'dart:io';
import 'dart:typed_data';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:photo_manager/photo_manager.dart';

import '../../models/local_video_item.dart';
import '../../services/local_frame_extractor.dart';
import '../../services/scrape_media_store.dart';
import '../../services/scrape_service.dart';
import '../../services/tmdb_service.dart';
import '../../utils/logger.dart';

class LocalVideoThumbnail extends StatefulWidget {
  const LocalVideoThumbnail({
    super.key,
    required this.item,
    this.scraped,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.fallbackIcon = Icons.movie,
  });

  final LocalVideoItem item;
  final ScrapedMedia? scraped;
  final double? width;
  final double? height;
  final BoxFit fit;
  final IconData fallbackIcon;

  /// 图库封面内存缓存：assetId → 字节（FIFO 上限，防大库滚动时无限驻留）
  static final Map<String, Uint8List> _galleryCache = {};
  static const int _maxGalleryEntries = 200;

  static void _cachePutGallery(String key, Uint8List bytes) {
    if (_galleryCache.length >= _maxGalleryEntries) {
      _galleryCache.remove(_galleryCache.keys.first);
    }
    _galleryCache[key] = bytes;
  }

  @override
  State<LocalVideoThumbnail> createState() => _LocalVideoThumbnailState();
}

class _LocalVideoThumbnailState extends State<LocalVideoThumbnail> {
  File? _sidecar;
  Uint8List? _bytes;

  LocalVideoItem get _item => widget.item;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(LocalVideoThumbnail oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.item.pathHash != widget.item.pathHash) {
      _sidecar = null;
      _bytes = null;
      _load();
    }
  }

  bool get _hasPoster =>
      widget.scraped?.posterPath != null && widget.scraped!.posterPath!.isNotEmpty;

  Future<void> _load() async {
    // 1) 本地旁置/沙箱海报文件：即使有 CDN 海报也先加载，CDN 失败时作为兜底。
    try {
      final file = await ScrapeMediaStore.posterFile(_item);
      if (mounted && file != null) {
        setState(() => _sidecar = file);
        return;
      }
    } catch (e) {
      AppLogger.debug('查询本地海报文件失败', data: {'error': e.toString()});
    }

    // CDN 海报存在时不再取图库封面/首帧，避免重复加载。
    if (_hasPoster) return;

    // 3) 系统图库封面（相册资产）
    final aid = _item.assetId;
    if (aid != null) {
      final cached = LocalVideoThumbnail._galleryCache[aid];
      if (cached != null) {
        if (mounted) setState(() => _bytes = cached);
        return;
      }
      try {
        final entity = AssetEntity(
          id: aid,
          typeInt: 1,
          width: 0,
          height: 0,
          duration: 0,
        );
        final data = await entity.thumbnailDataWithSize(
          const ThumbnailSize.square(200),
        );
        if (data != null) {
          LocalVideoThumbnail._cachePutGallery(aid, data);
          if (mounted) setState(() => _bytes = data);
        }
      } catch (e) {
        AppLogger.warn('图库封面加载失败', data: {'error': e.toString()});
      }
      return;
    }

    // 4) 本地真实文件首帧（localDir 扫入、未刮削的视频兜底）
    try {
      final frame = await LocalFrameExtractor.snapshot(_item);
      if (frame != null && mounted) setState(() => _bytes = frame);
    } catch (e) {
      AppLogger.debug('首帧缩略图加载失败', data: {'error': e.toString()});
    }
  }

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(4),
      child: SizedBox(
        width: widget.width,
        height: widget.height,
        child: _hasPoster ? _posterCdn() : _localContent(context),
      ),
    );
  }

  Widget _posterCdn() => CachedNetworkImage(
        imageUrl: TmdbService.posterUrl(widget.scraped!.posterPath!),
        fit: widget.fit,
        placeholder: (_, __) => const _ThumbPlaceholder(),
        errorWidget: (_, __, ___) => _localContent(context),
      );

  Widget _localContent(BuildContext context) {
    if (_sidecar != null) {
      return Image.file(_sidecar!,
          fit: widget.fit, errorBuilder: (_, __, ___) => _fallback(context));
    }
    if (_bytes != null) return Image.memory(_bytes!, fit: widget.fit);
    return _fallback(context);
  }

  Widget _fallback(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return _ThumbPlaceholder(
      icon: widget.fallbackIcon,
      color: scheme.onSurface.withValues(alpha: 0.5),
    );
  }
}

/// 缩略图统一占位：主题灰底 + 居中图标（避免兜底图标贴左上角）
class _ThumbPlaceholder extends StatelessWidget {
  const _ThumbPlaceholder({this.icon = Icons.movie, this.color});

  final IconData icon;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      color: scheme.surfaceContainerHighest,
      child: Center(child: Icon(icon, size: 20, color: color)),
    );
  }
}
