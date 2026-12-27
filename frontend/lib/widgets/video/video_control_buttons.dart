// 视频播放控制按钮组件
// 拆分自 video_page_item.dart 中大量 _buildXxxButton() 方法
// 每个按钮都是独立的 Widget，便于复用和测试

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:video_player/video_player.dart';

import '../../models/models.dart';
import '../../providers/local_video_provider.dart';
import '../../providers/providers.dart';
import '../../utils/image_cache_manager.dart';
import '../person_avatar_image.dart';
import '../../utils/constants.dart';

// ===== 响应式尺寸工具 =====
double responsiveSize(BuildContext context, double base,
    [double maxScale = 1.7]) {
  final screenWidth = MediaQuery.of(context).size.width;
  final double scale;
  if (screenWidth <= 480.0) {
    scale = 1.0;
  } else if (screenWidth <= 800.0) {
    scale = 1.0 + ((screenWidth - 480.0) / 320.0) * 0.3;
  } else if (screenWidth <= 1200.0) {
    scale = 1.3 + ((screenWidth - 800.0) / 400.0) * 0.3;
  } else {
    scale = 1.6 + ((screenWidth - 1200.0) / 720.0) * 0.1;
  }
  return base * (scale > maxScale ? maxScale : scale);
}

// ===== 演员头像/视频封面按钮 =====
class PosterAvatar extends ConsumerWidget {
  // 点击演员跳转到详情

  const PosterAvatar({
    super.key,
    required this.item,
    this.onTap,
  });
  final MediaItem item;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authProvider);
    final embyServerUrl = authState.embyServerUrl;
    final token = authState.token;
    final scheme = Theme.of(context).colorScheme;
    double rs(double base, [double max = 1.7]) =>
        responsiveSize(context, base, max);

    final people = item.people;
    final Person? firstActor = people != null && people.isNotEmpty
        ? people.firstWhere((p) => p.type.toLowerCase() == 'actor',
            orElse: () => people.first)
        : null;

    // 本地文件：从刮削缓存里取第一个演员头像
    String? localActorImage;
    String? localActorName;
    if (item.isLocalFile) {
      final pathHash = item.id.replaceFirst('local_', '');
      final scraped = ref.read(localVideoProvider).scrapedMap[pathHash];
      if (scraped != null && scraped.cast.isNotEmpty) {
        final c = scraped.cast.first;
        localActorName = c['name'];
        final pp = c['profilePath'];
        if (pp != null && pp.isNotEmpty) {
          localActorImage = 'https://image.tmdb.org/t/p/w185$pp';
        }
      }
    }

    final actorId = firstActor?.id;
    if (firstActor != null && actorId != null && actorId.isNotEmpty) {
      // batch150：URL 不再拼接明文 api_key（token 已由 authHeaders 随请求携带），
      // 避免 token 进入图片缓存/日志（对齐 batch28 帧预览去明文 token 的做法）
      final actorImageUrl = (embyServerUrl != null && token != null)
          ? (actorId.startsWith('person_') || actorId.startsWith('demo_')
              ? 'https://picsum.photos/seed/embytok_$actorId/200/200'
              : firstActor.imageUrl?.startsWith('http') == true
                  ? firstActor.imageUrl
                  : (firstActor.primaryImageTag?.isNotEmpty ?? false)
                      ? '$embyServerUrl/Items/$actorId/Images/Primary?MaxWidth=200&Tag=${Uri.encodeQueryComponent(firstActor.primaryImageTag!)}'
                      : null)
          : firstActor.imageUrl;
      final headers = item.authHeaders(token);
      final isFavorited =
          ref.watch(favoritesProvider).favoriteIds.contains(actorId);
      final actorMediaItem = MediaItem(
        id: actorId,
        title: firstActor.name,
        type: 'Person',
        imageTags: {'Primary': firstActor.imageUrl ?? 'primary'},
      );

      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: rs(48),
            height: rs(48),
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned.fill(
                  child: GestureDetector(
                    onTap: onTap ??
                        () {
                          context.push('/person/${actorMediaItem.id}',
                              extra: actorMediaItem);
                        },
                    child: Container(
                      width: rs(48),
                      height: rs(48),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: scheme.onSurface.withValues(alpha: 0.4),
                          width: 2,
                        ),
                        color: scheme.surface.withValues(alpha: 0.15),
                      ),
                      child: ClipOval(
                        child: PersonAvatarImage(
                          imageUrl: actorImageUrl,
                          httpHeaders: headers.isNotEmpty ? headers : null,
                          size: rs(48),
                          memCacheWidth: 96,
                        ),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  right: 0,
                  bottom: 0,
                  child: GestureDetector(
                    onTap: () {
                      ref
                          .read(favoritesProvider.notifier)
                          .toggleFavorite(actorMediaItem);
                    },
                    child: Container(
                      width: rs(20),
                      height: rs(20),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: scheme.tertiary,
                        border: Border.all(color: scheme.onSurface, width: 1.5),
                      ),
                      child: Icon(
                        isFavorited ? Icons.check : Icons.add,
                        color: scheme.onTertiary,
                        size: rs(12),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: rs(4)),
          Text(
            firstActor.name.length > 4
                ? '${firstActor.name.substring(0, 4)}..'
                : firstActor.name,
            style: TextStyle(
              color: scheme.onSurface.withValues(alpha: 0.7),
              fontSize: rs(9, 1.3),
              fontWeight: FontWeight.bold,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      );
    }

    // 本地文件：有刮削演员头像时显示圆形头像 + 收藏角标
    if (item.isLocalFile && localActorImage != null) {
      final actorKey = localActorName ?? '';
      final isFavActor = ref.watch(
        localVideoProvider.select((s) => s.favoriteActorIds.contains(actorKey)),
      );
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: rs(48),
            height: rs(48),
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned.fill(
                  child: GestureDetector(
                    onTap: actorKey.isEmpty
                        ? null
                        : () => context.push('/person/$actorKey',
                            extra: MediaItem(
                              id: 'local_person_$actorKey',
                              title: actorKey,
                              type: 'Person',
                            )),
                    child: ClipOval(
                      child: PersonAvatarImage(
                        imageUrl: localActorImage,
                        size: rs(48),
                        memCacheWidth: 96,
                      ),
                    ),
                  ),
                ),
                Positioned(
                  right: 0,
                  bottom: 0,
                  child: GestureDetector(
                    onTap: actorKey.isEmpty
                        ? null
                        : () => ref
                            .read(localVideoProvider.notifier)
                            .toggleFavoriteActor(actorKey),
                    child: Container(
                      width: rs(20),
                      height: rs(20),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: scheme.tertiary,
                        border: Border.all(color: scheme.onSurface, width: 1.5),
                      ),
                      child: Icon(
                        isFavActor ? Icons.check : Icons.add,
                        color: scheme.onTertiary,
                        size: rs(12),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: rs(4)),
          Text(
            actorKey.length > 4 ? '${actorKey.substring(0, 4)}..' : actorKey,
            style: TextStyle(
              color: scheme.onSurface.withValues(alpha: 0.7),
              fontSize: rs(9, 1.3),
              fontWeight: FontWeight.bold,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      );
    }

    final posterUrl = item.imageUrl('Primary',
        embyServerUrl: embyServerUrl, apiKey: token, maxWidth: 200);
    final posterHeaders = item.authHeaders(token);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: rs(40),
        height: rs(40),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
              color: scheme.onSurface.withValues(alpha: 0.4), width: 2),
          color: scheme.surface.withValues(alpha: 0.15),
        ),
        child: ClipOval(
          child: posterUrl != null && posterUrl.isNotEmpty
              ? CachedNetworkImage(
                  imageUrl: posterUrl,
                  cacheManager: AppImageCacheManager.thumbnail,
                  fit: BoxFit.cover,
                  httpHeaders: posterHeaders.isNotEmpty ? posterHeaders : null,
                  memCacheWidth: 80,
                  placeholder: (_, __) => Icon(Icons.music_video,
                      color: scheme.onSurface.withValues(alpha: 0.54),
                      size: rs(20)),
                  errorWidget: (_, __, ___) => Icon(Icons.music_video,
                      color: scheme.onSurface.withValues(alpha: 0.54),
                      size: rs(20)),
                )
              : Icon(Icons.music_video,
                  color: scheme.onSurface.withValues(alpha: 0.54)),
        ),
      ),
    );
  }
}

// ===== 自动播放开关（∞ 图标）=====
class AutoPlayButton extends ConsumerWidget {
  const AutoPlayButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isAutoPlay = ref.watch(isAutoPlayProvider);
    final scheme = Theme.of(context).colorScheme;
    double rs(double base, [double max = 1.7]) =>
        responsiveSize(context, base, max);
    return GestureDetector(
      onTap: () {
        ref.read(isAutoPlayProvider.notifier).toggle();
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(isAutoPlay ? '连播模式已关闭' : '连播模式已开启',
                  style: TextStyle(color: scheme.onPrimary)),
              backgroundColor: isAutoPlay
                  ? scheme.primary.withValues(alpha: 0.8)
                  : scheme.onSurface.withValues(alpha: 0.6),
              duration: const Duration(seconds: 2),
              behavior: SnackBarBehavior.floating,
              margin: const EdgeInsets.only(bottom: 100, left: 20, right: 20),
            ),
          );
        }
      },
      child: Container(
        width: rs(40),
        height: rs(40),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: isAutoPlay
              ? scheme.primary.withValues(alpha: 0.8)
              : scheme.surface.withValues(alpha: 0.3),
        ),
        child: Icon(Icons.all_inclusive, color: scheme.onSurface, size: rs(24)),
      ),
    );
  }
}

// ===== 倍速调节按钮 =====
class SpeedControlButton extends StatelessWidget {
  const SpeedControlButton({
    super.key,
    required this.controller,
    required this.onTap,
    this.handle,
  });
  final VideoPlayerController? controller;
  final VoidCallback onTap;
  // batch 29：MPV/VLC 引擎下 controller 不可用，倍速显示值回退统一句柄
  final PlayerControlHandle? handle;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final currentSpeed = handle?.playbackRate ??
        controller?.value.playbackSpeed ??
        1.0;
    double rs(double base, [double max = 1.7]) =>
        responsiveSize(context, base, max);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: rs(40),
        height: rs(40),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: currentSpeed > 1.0
              ? scheme.tertiary.withValues(alpha: 0.8)
              : scheme.surface.withValues(alpha: 0.3),
        ),
        child: Icon(Icons.speed, color: scheme.onSurface, size: rs(20)),
      ),
    );
  }
}

// ===== 画质选择按钮 =====
class QualityButton extends StatelessWidget {
  const QualityButton({
    super.key,
    required this.onTap,
  });
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    double rs(double base, [double max = 1.7]) =>
        responsiveSize(context, base, max);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: rs(40),
        height: rs(40),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: scheme.surface.withValues(alpha: 0.3),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.hd, color: scheme.onSurface, size: rs(18)),
            Text(
              '原画',
              style: TextStyle(
                color: scheme.onSurface,
                fontSize: rs(9),
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ===== 字幕按钮 =====
class SubtitleButton extends ConsumerWidget {
  const SubtitleButton({
    super.key,
    required this.hasSubtitles,
    this.onTap,
  });
  final bool hasSubtitles;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final subtitleSelected = ref.watch(selectedSubtitleProvider);
    final scheme = Theme.of(context).colorScheme;
    final isEnabled = subtitleSelected != null;
    double rs(double base, [double max = 1.7]) =>
        responsiveSize(context, base, max);
    return GestureDetector(
      onTap: hasSubtitles ? onTap : null,
      child: Container(
        width: rs(40),
        height: rs(40),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: isEnabled
              ? scheme.primary.withValues(alpha: 0.8)
              : (hasSubtitles
                  ? scheme.surface.withValues(alpha: 0.3)
                  : scheme.surface.withValues(alpha: 0.1)),
        ),
        child: Icon(Icons.subtitles, color: scheme.onSurface, size: rs(20)),
      ),
    );
  }
}

// ===== 唱片式静音按钮（播放时旋转，显示封面图，静音时红色边框）=====
class DiscMuteButton extends ConsumerWidget {
  const DiscMuteButton({
    super.key,
    required this.discRotation,
    this.controller,
    this.handle,
    required this.posterUrl,
    this.httpHeaders,
  });
  final Animation<double> discRotation;
  final VideoPlayerController? controller;
  // batch 29：MPV/VLC 引擎下 controller 不可用，静音走统一句柄
  final PlayerControlHandle? handle;
  final String posterUrl;
  final Map<String, String>? httpHeaders;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isMuted = ref.watch(isMutedProvider);
    final scheme = Theme.of(context).colorScheme;
    double rs(double base, [double max = 1.7]) =>
        responsiveSize(context, base, max);
    return GestureDetector(
      onTap: () {
        // batch150：取消静音恢复静音前音量（原实现硬回 1.0，音量记忆丢失）
        final volumeBeforeMute = ref.read(volumeBeforeMuteProvider);
        final handle = this.handle;
        if (!isMuted) {
          // 即将静音：记录当前音量
          final currentVol =
              handle?.volume ?? controller?.value.volume ?? 1.0;
          ref.read(volumeBeforeMuteProvider.notifier).state = currentVol;
          ref.read(isMutedProvider.notifier).toggle();
          if (handle != null) {
            handle.setVolume(0.0);
          } else {
            controller?.setVolume(0.0);
          }
        } else {
          // 取消静音：恢复静音前音量
          final prevVolume = volumeBeforeMute ?? 1.0;
          ref.read(isMutedProvider.notifier).toggle();
          if (handle != null) {
            handle.setVolume(prevVolume);
          } else {
            controller?.setVolume(prevVolume);
          }
        }
      },
      child: RotationTransition(
        turns: discRotation,
        child: Container(
          width: rs(40),
          height: rs(40),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: scheme.surface.withValues(alpha: 0.3),
            border: Border.all(
              color: isMuted
                  ? scheme.primary
                  : scheme.onSurface.withValues(alpha: 0.4),
              width: 2,
            ),
            image: posterUrl.isNotEmpty
                ? DecorationImage(
                    image: ResizeImage(
                      CachedNetworkImageProvider(
                        posterUrl,
                        headers: httpHeaders,
                      ),
                      width: 160,
                    ),
                    fit: BoxFit.cover,
                  )
                : null,
          ),
          child: posterUrl.isEmpty
              ? Center(
                  child: Icon(
                    isMuted ? Icons.volume_off : Icons.music_note,
                    color: isMuted ? scheme.primary : scheme.onSurface,
                    size: rs(20),
                  ),
                )
              : null,
        ),
      ),
    );
  }
}

// ===== 中央播放按钮（暂停时显示播放图标，播放时显示暂停图标）=====
class CenterPlayButton extends StatelessWidget {
  const CenterPlayButton({
    super.key,
    required this.onPlay,
    this.isPlaying = false,
  });
  final VoidCallback onPlay;
  // 是否正在播放：true 显示暂停图标，false 显示播放图标
  final bool isPlaying;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    double rs(double base, [double max = 1.7]) =>
        responsiveSize(context, base, max);
    return Positioned.fill(
      child: Center(
        child: GestureDetector(
          onTap: onPlay,
          child: Container(
            width: rs(60),
            height: rs(60),
            decoration: BoxDecoration(
              color: scheme.surface.withValues(alpha: 0.6),
              shape: BoxShape.circle,
            ),
            child: Icon(
              isPlaying ? Icons.pause : Icons.play_arrow,
              color: scheme.onSurface,
              size: rs(40),
            ),
          ),
        ),
      ),
    );
  }
}

// ===== 倍速状态徽章（与 EmbyTok 原版一致）=====
class SpeedBadge extends StatelessWidget {
  const SpeedBadge({super.key, required this.speed});
  final double speed;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    double rs(double base, [double max = 1.7]) =>
        responsiveSize(context, base, max);
    return Positioned(
      top: rs(40),
      left: 0,
      right: 0,
      child: Center(
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: rs(12), vertical: rs(6)),
          decoration: BoxDecoration(
            color: scheme.surface.withValues(alpha: 0.87),
            borderRadius: BorderRadius.circular(rs(16)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.flash_on, color: scheme.tertiary, size: rs(14)),
              SizedBox(width: rs(4)),
              Text('${speed.toStringAsFixed(1)}x',
                  style: TextStyle(
                      color: scheme.onSurface,
                      fontSize: rs(12, 1.3),
                      fontWeight: FontWeight.bold)),
            ],
          ),
        ),
      ),
    );
  }
}

// ===== 顶部操作区：全屏切换按钮 =====
class TopActions extends StatelessWidget {
  const TopActions({super.key, required this.onToggleFullscreen});
  final VoidCallback onToggleFullscreen;

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.of(context).padding.top;
    double rs(double base, [double max = 1.7]) =>
        responsiveSize(context, base, max);
    final scheme = Theme.of(context).colorScheme;
    return Positioned(
      top: topPadding + 8,
      right: 16,
      child: GestureDetector(
        onTap: onToggleFullscreen,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: EdgeInsets.all(rs(kSpacingSm)),
          decoration: BoxDecoration(
            color: scheme.surface.withValues(alpha: 0.4),
            borderRadius: BorderRadius.circular(rs(16)),
            boxShadow: [
              BoxShadow(
                  color: scheme.onSurface.withValues(alpha: 0.15),
                  blurRadius: 8)
            ],
          ),
          child: Icon(Icons.fullscreen, color: scheme.onSurface, size: rs(40)),
        ),
      ),
    );
  }
}
