// 从 video_page_item.dart 拆分（part 文件，无行为变化）

part of 'video_page_item.dart';

// ==================== 播放页辅助组件 ====================

class _RightActionButtons extends ConsumerWidget {
  const _RightActionButtons({
    required this.item,
    required this.controller,
    required this.discRotation,
    required this.posterUrl,
    required this.posterHeaders,
    required this.toolbarVisible,
    required this.bottomPadding,
    required this.onToggleFullscreen,
    required this.onInfoTap,
    required this.onDeleteTap,
    required this.onShareTap,
    required this.onCommentTap,
    this.handle,
    this.onSpeedTap,
    this.onSubtitleTap,
    this.onAudioTap,
    this.onChapterTap,
    this.onWatchlistTap,
  });
  final MediaItem item;
  final VideoPlayerController? controller;
  // batch 29：MPV/VLC 引擎下 controller 不可用，静音/倍速/章节走统一句柄
  final PlayerControlHandle? handle;
  final Animation<double> discRotation;
  final String posterUrl;
  final Map<String, String>? posterHeaders;
  final bool toolbarVisible;
  final double bottomPadding;
  final VoidCallback onToggleFullscreen;
  final VoidCallback onInfoTap;
  final VoidCallback onDeleteTap;
  final VoidCallback onShareTap;
  final VoidCallback onCommentTap;
  final VoidCallback? onSpeedTap;
  final VoidCallback? onSubtitleTap;
  final VoidCallback? onAudioTap;
  final VoidCallback? onChapterTap;
  final VoidCallback? onWatchlistTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    double rs(double base, [double maxScale = 1.7]) =>
        responsiveSize(context, base, maxScale);
    // 用 select 仅监听当前 item 的收藏状态，避免 favoritesProvider 任意变化触发重建
    // 本地文件源：走 localVideoProvider.favoriteHashes（pathHash）
    final bool favorited;
    if (item.isLocalFile) {
      final pathHash = item.id.replaceFirst('local_', '');
      favorited = ref.watch(
        localVideoProvider.select((s) => s.favoriteHashes.contains(pathHash)),
      );
    } else {
      favorited = ref.watch(
        favoritesProvider.select((s) => s.favoriteIds.contains(item.id)),
      );
    }
    // 本地评论数（select 精确监听当前 item，避免其他 item 评论变化触发重建）
    final commentCount = ref.watch(
      videoCommentsProvider.select((s) => s[item.id]?.length ?? 0),
    );

    return Positioned(
      right: 0,
      top: 0,
      bottom: 0,
      width: rs(_kRightActionWidth, 2.0),
      child: RepaintBoundary(
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.centerRight,
              end: Alignment.centerLeft,
              colors: [
                scheme.surface.withValues(alpha: 0.36),
                Colors.transparent
              ],
            ),
          ),
          // 全屏按钮固定顶部（不随列表滚动）：避免 11 个按钮总高超出视口时，
          // reverse:true 的滚动把顶部全屏按钮滚出视口导致被遮挡 / 无法点击。
          child: Column(
            children: [
              Padding(
                padding: EdgeInsets.fromLTRB(
                  0,
                  // 右侧操作栏顶部避让受「避开刘海屏」开关控制
                  (ref.watch(notchAvoidanceProvider)
                          ? SafeInsets.topOf(context)
                          : 0.0) +
                      (toolbarVisible
                          ? _kRightActionTopWithToolbar
                          : _kRightActionTopNoToolbar),
                  _kRightActionRightPadding,
                  rs(16, 1.5),
                ),
                child: PressableActionButton(
                  icon: Icons.fullscreen,
                  label: '全屏',
                  color: scheme.onSurface,
                  onTap: onToggleFullscreen,
                ),
              ),
              // 小屏防溢出：reverse:true 保持其余按钮贴底，内容超出时从顶部滚动
              // （新增分享/评论按钮后元素较多，低矮屏必须可滚动而非 RenderFlex 溢出）
              Expanded(
                child: SingleChildScrollView(
                  reverse: true,
                  padding: EdgeInsets.fromLTRB(
                    0,
                    0,
                    _kRightActionRightPadding,
                    // 全面屏适配：底部叠加导航栏高度 kBottomNavHeight，避免最下方 2 个按钮
                    // （字幕按钮 / DiscMute 唱片+头像）被 HomeScaffold 的底部导航栏吃掉一半。
                    toolbarVisible
                        ? bottomPadding +
                            _kBottomControlBarHeight +
                            _kBottomInfoGradientHeight +
                            kBottomNavHeight
                        : bottomPadding +
                            _kBottomControlBarHeight +
                            kBottomNavHeight,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const AutoPlayButton(),
                      SizedBox(height: rs(16, 1.5)),
                      PosterAvatar(item: item),
                      SizedBox(height: rs(16, 1.5)),
                      PressableActionButton(
                        icon:
                            favorited ? Icons.favorite : Icons.favorite_border,
                        label: '点赞',
                        color: favorited ? scheme.primary : scheme.onSurface,
                        onTap: () {
                          if (item.isLocalFile) {
                            final pathHash = item.id.replaceFirst('local_', '');
                            ref.read(localVideoProvider.notifier).toggleFavorite(pathHash);
                          } else {
                            ref
                                .read(favoritesProvider.notifier)
                                .toggleFavorite(item);
                          }
                        },
                      ),
                      SizedBox(height: rs(16, 1.5)),
                      PressableActionButton(
                        icon: Icons.share_outlined,
                        label: '分享',
                        color: scheme.onSurface,
                        onTap: onShareTap,
                      ),
                      SizedBox(height: rs(16, 1.5)),
                      // 第三方播放器兜底：内置播放器无法解码时用外部播放器播放
                      PressableActionButton(
                        icon: Icons.open_in_new,
                        label: '外部播放',
                        color: scheme.onSurface,
                        onTap: () => _playWithExternalPlayer(
                          context,
                          item,
                          embyServerUrl: ref.read(authProvider).embyServerUrl,
                          token: ref.read(authProvider).token,
                        ),
                      ),
                      SizedBox(height: rs(16, 1.5)),
                      // 画中画 PiP
                      PressableActionButton(
                        icon: Icons.picture_in_picture_alt_outlined,
                        label: '画中画',
                        color: scheme.onSurface,
                        onTap: () async {
                          final ok = await PipUtil.enterPip();
                          if (!ok && context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('当前设备不支持画中画')),
                            );
                          }
                        },
                      ),
                      SizedBox(height: rs(16, 1.5)),
                      // 评论（TMDB 评论，本地也支持）
                      PressableActionButton(
                        icon: Icons.chat_bubble_outline,
                        label: '评论',
                        color: scheme.onSurface,
                        badgeCount: commentCount,
                        onTap: onCommentTap,
                      ),
                      SizedBox(height: rs(16, 1.5)),
                      PressableActionButton(
                        icon: Icons.info_outline,
                        label: '信息',
                        color: scheme.onSurface,
                        onTap: onInfoTap,
                      ),
                      // 章节导航：Emby 有章节数据直接显示；本地文件点击时异步加载
                      if ((item.chapters != null && item.chapters!.isNotEmpty) ||
                          item.isLocalFile) ...[
                        SizedBox(height: rs(16, 1.5)),
                        PressableActionButton(
                          icon: Icons.list_alt_outlined,
                          label: '章节',
                          color: scheme.onSurface,
                          onTap: () async {
                            if (item.chapters != null &&
                                item.chapters!.isNotEmpty) {
                              onChapterTap?.call();
                              return;
                            }
                            // 本地文件：异步读取章节
                            final path = item.localNetworkUrl ?? item.localPath;
                            if (path == null) return;
                            final chapters =
                                await LocalChapterService.getChapters(path);
                            if (chapters.isNotEmpty &&
                                context.mounted) {
                              showChapterPicker(
                                context: context,
                                chapters: chapters,
                                onSeek: (sec) {
                                  // batch 29：统一句柄优先 seek（MPV/VLC 下 controller 不可用），
                                  // fallback EXO controller（章节秒数为 double，需转 int）
                                  final target = Duration(
                                      seconds: sec.toInt());
                                  handle?.seekTo(target);
                                  controller?.seekTo(target);
                                },
                              );
                            } else if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('该文件无内嵌章节')),
                              );
                            }
                          },
                        ),
                      ],
                      SizedBox(height: rs(16, 1.5)),
                      PressableActionButton(
                        icon: Icons.delete_outline,
                        label: '删除',
                        color: scheme.error,
                        onTap: onDeleteTap,
                      ),
                      // 书签（稍后观看）：本地文件无 Emby 书签概念，隐藏
                      if (!item.isLocalFile) ...[
                        SizedBox(height: rs(16, 1.5)),
                        Builder(builder: (context) {
                          final override =
                              ref.watch(watchlistNotifierProvider)[item.id];
                          final isWl = override ??
                              (item.userData?.isWatchlisted ?? false);
                          return PressableActionButton(
                            icon: isWl ? Icons.bookmark : Icons.bookmark_border,
                            label: '书签',
                            color: isWl ? scheme.primary : scheme.onSurface,
                            onTap: onWatchlistTap ?? () {},
                          );
                        }),
                      ],
                      SizedBox(height: rs(16, 1.5)),
                      SpeedControlButton(
                        controller: controller,
                        handle: handle,
                        onTap: onSpeedTap ?? () {},
                      ),
                      SizedBox(height: rs(16, 1.5)),
                      SubtitleButton(
                        hasSubtitles: item.subtitleTracks.isNotEmpty,
                        onTap: onSubtitleTap,
                      ),
                      // 多音轨按钮：仅当有2个以上音轨时显示
                      if (item.audioTracks.length > 1) ...[
                        SizedBox(height: rs(16, 1.5)),
                        PressableActionButton(
                          icon: Icons.audiotrack,
                          label: '音轨',
                          color: scheme.onSurface,
                          onTap: onAudioTap ?? () {},
                        ),
                      ],
                      SizedBox(height: rs(16, 1.5)),
                      DiscMuteButton(
                        discRotation: discRotation,
                        controller: controller,
                        handle: handle,
                        posterUrl: posterUrl,
                        httpHeaders: posterHeaders,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 播放页面外壳：支持滑动切换视频列表
///
/// 使用 PageView 展示视频列表，支持上下滑动切换视频

class _BottomInfoBar extends StatelessWidget {
  const _BottomInfoBar({
    required this.item,
    required this.controller,
    required this.isVisible,
    required this.bottomPadding,
    required this.onToggleFullscreen,
    required this.onInfoTap,
    required this.formatDuration,
    this.handle,
  });
  final MediaItem item;
  final VideoPlayerController? controller;
  // batch 29：MPV/VLC 引擎下 controller 不可用，进度条走统一句柄
  final PlayerControlHandle? handle;
  final bool isVisible;
  final double bottomPadding;
  final VoidCallback onToggleFullscreen;
  final VoidCallback onInfoTap;
  final String Function(Duration) formatDuration;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    double rs(double base, [double maxScale = 1.7]) =>
        responsiveSize(context, base, maxScale);

    // batch 29：进度条可用条件 = EXO controller 已初始化，或统一句柄就绪（MPV/VLC）
    final hasController = controller != null && controller!.value.isInitialized;
    final hasProgress = hasController || (handle?.isReady ?? false);

    return Positioned(
      left: 0,
      right: 0,
      bottom: 0,
      // RepaintBoundary 放在 Positioned 内部，避免定位失效
      // 控制层与视频渲染层隔离，减少不必要的重绘
      child: RepaintBoundary(
        child: AnimatedOpacity(
          opacity: isVisible ? 1.0 : 0.0,
          duration: Duration(milliseconds: isVisible ? 300 : 500),
          curve: Curves.easeOut,
          child: Container(
            padding: EdgeInsets.fromLTRB(
              _kHorizontalPadding,
              0,
              rs(_kRightActionWidth, 2.0) + _kHorizontalPadding,
              // 全面屏适配：底部叠加导航栏高度，避免进度条 / 时间文字
              // 与 HomeScaffold 底部导航栏发生视觉重叠。
              bottomPadding + _kBottomControlBarHeight + kBottomNavHeight,
            ),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.bottomCenter,
                end: Alignment.topCenter,
                colors: [
                  Colors.black.withValues(alpha: 0.85),
                  Colors.black.withValues(alpha: 0.5),
                  Colors.transparent,
                ],
                stops: const [0.0, 0.6, 1.0],
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                GestureDetector(
                  onTap: onInfoTap,
                  behavior: HitTestBehavior.opaque,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // 类型标签（前2个genre）
                      Builder(
                        builder: (_) {
                          final tags =
                              (item.genres != null && item.genres!.isNotEmpty)
                                  ? item.genres!.take(2).toList()
                                  : [item.type];
                          return Wrap(
                            spacing: 6,
                            runSpacing: 4,
                            children: tags
                                .map((t) => Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: _kTagPaddingHorizontal,
                                          vertical: _kTagPaddingVertical),
                                      decoration: BoxDecoration(
                                        color: scheme.primary,
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Text(
                                        t,
                                        style: TextStyle(
                                          color: scheme.onPrimary,
                                          fontSize: _kFontSizeSmall,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ))
                                .toList(),
                          );
                        },
                      ),
                      const SizedBox(height: kSpacingSm),
                      // 标题 + 评分 + 时长
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        children: [
                          Expanded(
                            child: Text(
                              _buildTitle(item),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: scheme.onSurface,
                                fontSize: _kFontSizeLarge,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          const SizedBox(width: kSpacingMd),
                          if (item.displayRating != null &&
                              item.displayRating! > 0)
                            Text(
                              '★ ${item.displayRating!.toStringAsFixed(1)}',
                              style: TextStyle(
                                color: scheme.primary,
                                fontSize: _kFontSizeMedium,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          // 用户评分（如有）
                          if (item.userRating != null &&
                              item.userRating! > 0) ...[
                            const SizedBox(width: kSpacingSm),
                            Text(
                              '你 ★ ${item.userRating!.toStringAsFixed(0)}',
                              style: TextStyle(
                                color: scheme.tertiary,
                                fontSize: _kFontSizeMedium,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                          const SizedBox(width: kSpacingSm),
                          if (item.durationSeconds != null &&
                              item.durationSeconds! > 0)
                            Text(
                              _formatDurationFromSeconds(
                                  item.durationSeconds!.toInt()),
                              style: TextStyle(
                                color: scheme.onSurfaceVariant,
                                fontSize: _kFontSizeMedium,
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: kSpacingSm),
                      // 简介（1行）
                      if (item.overview != null && item.overview!.isNotEmpty)
                        Text(
                          item.overview!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: scheme.onSurfaceVariant,
                            fontSize: _kFontSizeMedium,
                          ),
                        ),
                      // 导演/主演 + 播放次数
                      Builder(
                        builder: (_) {
                          final peopleStr =
                              (item.people != null && item.people!.isNotEmpty)
                                  ? _buildPeopleSummary(item.people!)
                                  : null;
                          final playCountStr = (item.userData != null &&
                                  item.userData!.playCount > 0)
                              ? '已播放 ${item.userData!.playCount} 次'
                              : null;
                          if (peopleStr == null && playCountStr == null) {
                            return const SizedBox.shrink();
                          }
                          final text = [
                            if (peopleStr != null) peopleStr,
                            if (playCountStr != null) playCountStr,
                          ].join('  |  ');
                          return Padding(
                            padding: const EdgeInsets.only(top: kSpacingSm),
                            child: Text(
                              text,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.7),
                                fontSize: _kFontSizeSmall,
                              ),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
                // 进度条（不包在 GestureDetector 里，避免点击进度条弹出详情）
                if (hasProgress)
                  Padding(
                    padding: const EdgeInsets.only(top: kSpacingMd),
                    child: SeekableProgressBar(
                      controller: hasController ? controller : null,
                      handle: handle,
                      formatDuration: formatDuration,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// 右侧操作按钮组（非纯净模式）
///
/// 从 [VideoPageItem] 提取为独立 ConsumerWidget，
/// 收藏状态等局部变化只重建本组件，不触发父组件重建。

class _CenterPlayButtonWrapper extends ConsumerWidget {
  const _CenterPlayButtonWrapper({
    required this.controller,
    required this.onPlay,
    required this.visible,
    required this.isAutoPlay,
    this.handle,
  });
  final VideoPlayerController? controller;
  // batch 29：MPV/VLC 引擎下 controller 不可用，中央按钮按统一句柄就绪判定
  final PlayerControlHandle? handle;
  final VoidCallback onPlay;
  // 由父组件控制显示状态（非纯净模式下的自动隐藏）
  final bool visible;
  final bool isAutoPlay;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // 纯净模式不显示中央按钮（由 VideoControls 控制条操作）
    if (isAutoPlay) return const SizedBox.shrink();
    // 非纯净模式：由 visible 状态控制显示
    if (!visible) return const SizedBox.shrink();
    final controllerUsable =
        controller != null && controller!.value.isInitialized;
    final handleReady = handle?.isReady ?? false;
    if (!controllerUsable && !handleReady) {
      return const SizedBox.shrink();
    }
    final isPlaying = ref.watch(isPlayingProvider);
    return CenterPlayButton(onPlay: onPlay, isPlaying: isPlaying);
  }
}

/// 底部信息条：标题/简介/类型标签/进度条（非纯净模式）
///
/// 从 [VideoPageItem] 提取为独立 Widget，减少父组件 build 复杂度。
/// 内部大部分子组件不随父组件状态变化而重建，提升 PageView 滑动性能。

String _buildTitle(MediaItem item) {
  // 剧集：显示 S01E05 集名
  if (item.type == 'Episode' && item.parentIndexNumber != null) {
    final s = item.parentIndexNumber.toString().padLeft(2, '0');
    final e = (item.indexNumber ?? 0).toString().padLeft(2, '0');
    final series = item.seriesName != null ? '${item.seriesName} ' : '';
    return '$series[S$s E$e] ${item.title}';
  }
  // 电影：标题 (年份)
  if (item.year != null) return '${item.title} (${item.year})';
  return item.title;
}

String _formatDurationFromSeconds(int seconds) {
  final h = seconds ~/ 3600;
  final m = (seconds % 3600) ~/ 60;
  if (h > 0) return '${h}h ${m}m';
  return '${m}m';
}

String _buildPeopleSummary(List<Person> people) {
  final directors = people
      .where((p) => p.type == 'Director')
      .map((p) => p.name)
      .take(2)
      .join('、');
  final actors = people
      .where((p) => p.type == 'Actor')
      .map((p) => p.name)
      .take(3)
      .join('、');
  final parts = <String>[];
  if (directors.isNotEmpty) parts.add('导演：$directors');
  if (actors.isNotEmpty) parts.add('主演：$actors');
  return parts.join('  |  ');
}

/// 用第三方外部播放器播放当前视频
///
/// 当内置播放器无法解码时，通过 Android Intent 唤起已安装的第三方播放器
/// （VLC / MX Player 等）播放视频流。
/// batch148-F4：在线模式 playbackUrl 兼容字段恒为 null（Emby API 不返回），
/// 需用 computePlaybackUrl 动态构造带鉴权的流 URL 传给本机安装的
/// 第三方播放器（播放器需要 api_key 才能拉流）；本地文件优先用网络可访问 URL。
void _playWithExternalPlayer(
  BuildContext context,
  MediaItem item, {
  String? embyServerUrl,
  String? token,
}) async {
  final url = item.playbackUrl ??
      (item.isLocalFile
          ? (item.localNetworkUrl ?? item.localPath)
          : item.computePlaybackUrl(embyServerUrl, token));
  if (url == null || url.isEmpty) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('无法获取播放地址')),
    );
    return;
  }

  final success = await ExternalPlayerService.play(
    videoUrl: url,
    title: item.title,
  );

  if (context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(success
            ? '已唤起外部播放器'
            : '未找到可用的外部播放器，请安装 VLC 或 MX Player'),
      ),
    );
  }
}
