// 从 synology_music_view.dart 拆分（part 文件，无行为变化）

part of '../synology_music_view.dart';

// ==================== _MusicHomeTabBuilders ====================

extension _MusicHomeTabBuilders on _SynologyMusicViewState {
  /// 精选专辑抽样：与最近添加去重后随机取前 N 首（纯计算，无缓存副作用）。
  List<AudioAlbum> _featuredAlbums(SynologyMusicState state) {
    if (state.albums.isEmpty) return const [];
    final recentKeys = state.recentAlbums
        .map((e) => '${e.name}||${e.displayArtist ?? e.albumArtist}')
        .toSet();
    final candidates = state.albums
        .where((a) => !recentKeys.contains(
            '${a.name}||${a.displayArtist ?? a.albumArtist}'))
        .toList()
      ..shuffle();
    return candidates.take(_kFeaturedAlbumsCount).toList();
  }

  Widget _buildHomeTab(SynologyMusicState state, ColorScheme scheme) {
    // 最近播放记录（客户端本地存储，PRD 首屏核心模块）
    final recentPlaybacks = ref.watch(recentPlaybacksProvider);

    // 精选专辑：从全量专辑中随机抽样，与最近添加去重（name+artist 组合，避免同名不同艺术家被错误去重）
    // 首次计算后缓存，避免每次 build 重新 shuffle 导致内容频繁跳变；
    // 仅当 state.albums 非空时才缓存，避免异步数据未加载时缓存空列表导致模块永远不显示；
    // 专辑数量变化时（如分页加载更多）清除缓存重新抽样。
    if (_cachedFeaturedAlbums != null &&
        _cachedAlbumsLength != state.albums.length) {
      _cachedFeaturedAlbums = null;
      _cachedAlbumsLength = null;
    }
    var featured = _cachedFeaturedAlbums;
    if (featured == null) {
      featured = _featuredAlbums(state);
      if (state.albums.isNotEmpty) {
        _cachedFeaturedAlbums = featured;
        _cachedAlbumsLength = state.albums.length;
      }
    }

    // 下拉刷新由外层 RefreshIndicator（synology_music_view.dart）统一处理，
    // 其 onRefresh 已对首页走 loadHomeData(force:true) + 清精选缓存；
    // 此处不再包一层 RefreshIndicator，避免内层拦截手势导致首页刷新退化为
    // loadTab(home) 空操作。
    return ListView(
      controller: _homeScrollController,
      padding: const EdgeInsets.only(
          top: _kSectionTitleTopPadding, bottom: _kSectionTitleBottomPadding),
      children: [
          // 快捷入口
          _buildQuickEntries(scheme),
          const SizedBox(height: kSpacingXl),
          // 最近播放（无记录时整个模块隐藏，PRD 要求）
          if (recentPlaybacks.isNotEmpty) ...[
            _buildHomeSectionHeader(
                _kHomeSectionRecentPlaybacks, SynologyMusicTab.songs, scheme),
            const SizedBox(height: kSpacingSm),
            _buildRecentPlaybacksList(recentPlaybacks, scheme),
            const SizedBox(height: kSpacingXl),
          ],
          // 最近添加（time_add 倒序，NAS 原生接口）
          if (state.recentAlbums.isNotEmpty) ...[
            _buildHomeSectionHeader(
                _kHomeSectionRecentAlbums, SynologyMusicTab.albums, scheme),
            const SizedBox(height: kSpacingSm),
            AlbumHorizontalList(
                albums: state.recentAlbums,
                scheme: scheme,
                onAlbumTap: _showAlbumSongs),
            const SizedBox(height: kSpacingXl),
          ],
          // 我的锁定（My Pins / 用户收藏，SYNO.AudioStation.Pin）
          if (state.pins.isNotEmpty) ...[
            _buildHomeSectionHeader(_kHomeSectionPins, null, scheme),
            const SizedBox(height: kSpacingSm),
            _buildPinsList(state.pins, scheme),
            const SizedBox(height: kSpacingXl),
          ],
          // 我的歌单
          if (state.playlists.isNotEmpty) ...[
            _buildHomeSectionHeader(
                _kHomeSectionPlaylists, SynologyMusicTab.playlists, scheme),
            const SizedBox(height: kSpacingSm),
            PlaylistHorizontalList(
                playlists: state.playlists.take(_kHomePlaylistsCount).toList(),
                scheme: scheme,
                onPlaylistTap: _showPlaylistSongs),
            const SizedBox(height: kSpacingXl),
          ],
          // 精选专辑（客户端随机抽样，与最近添加去重）
          if (featured.isNotEmpty) ...[
            _buildHomeSectionHeader(
                _kHomeSectionFeaturedAlbums, SynologyMusicTab.albums, scheme),
            const SizedBox(height: kSpacingSm),
            AlbumHorizontalList(
                albums: featured, scheme: scheme, onAlbumTap: _showAlbumSongs),
            const SizedBox(height: kSpacingXl),
          ],
          // 艺术家（契约 name 序，DSM 不支持按歌曲数排序）
          if (state.topArtists.isNotEmpty) ...[
            _buildHomeSectionHeader(
                _kHomeSectionTopArtists, SynologyMusicTab.artists, scheme),
            const SizedBox(height: kSpacingSm),
            ArtistHorizontalList(
                artists: state.topArtists,
                scheme: scheme,
                onArtistTap: _showArtistSongs),
            const SizedBox(height: kSpacingXl),
          ],
          // 音乐流派（2列网格色块卡片，PRD 页面最底部模块）
          if (state.genres.isNotEmpty) ...[
            _buildHomeSectionHeader(_kHomeSectionGenres, null, scheme),
            const SizedBox(height: kSpacingSm),
            _buildGenreGrid(state.genres, scheme),
          ],
          // 全空占位（检查所有模块，包括我的锁定）
          if (state.recentAlbums.isEmpty &&
              state.topArtists.isEmpty &&
              state.genres.isEmpty &&
              state.playlists.isEmpty &&
              state.albums.isEmpty &&
              state.songs.isEmpty &&
              state.pins.isEmpty &&
              recentPlaybacks.isEmpty)
            Padding(
              padding: const EdgeInsets.only(top: _kTopSpacing),
              child: Center(
                child: Column(
                  children: [
                    Icon(Icons.library_music_outlined,
                        size: _kEmptyIconSize, color: scheme.onSurfaceVariant),
                    const SizedBox(height: _kEmptyIconTextSpacing),
                    Text(_kHomeEmptyText,
                        style: TextStyle(color: scheme.onSurfaceVariant)),
                    const SizedBox(height: kSpacingSm),
                    FilledButton.icon(
                      onPressed:
                          state.isLoading ? null : _refreshCurrentTab,
                      icon: const Icon(Icons.refresh, size: 18),
                      label: const Text('刷新音乐库'),
                    ),
                  ],
                ),
              ),
            ),
        ],
      );
  }

  Widget _buildQuickEntries(ColorScheme scheme) {
    final entries = [
      QuickEntry(
        icon: Icons.music_note,
        label: '歌曲',
        color: _kQuickEntryColorSongs,
        onTap: () => _switchTab(SynologyMusicTab.songs),
      ),
      QuickEntry(
        icon: Icons.album,
        label: '专辑',
        color: _kQuickEntryColorAlbums,
        onTap: () => _switchTab(SynologyMusicTab.albums),
      ),
      QuickEntry(
        icon: Icons.person,
        label: '歌手',
        color: _kQuickEntryColorArtists,
        onTap: () => _switchTab(SynologyMusicTab.artists),
      ),
      QuickEntry(
        icon: Icons.playlist_play,
        label: '歌单',
        color: _kQuickEntryColorPlaylists,
        onTap: () => _switchTab(SynologyMusicTab.playlists),
      ),
      QuickEntry(
        icon: Icons.category,
        label: '流派',
        color: _kQuickEntryColorGenres,
        onTap: _scrollToGenres,
      ),
      QuickEntry(
        icon: Icons.folder,
        label: '文件夹',
        color: _kQuickEntryColorFolders,
        onTap: () => context.go('/folder'),
      ),
      QuickEntry(
        icon: Icons.shuffle,
        label: 'Random100',
        color: _kQuickEntryColorRandom,
        onTap: _shufflePlay,
      ),
      QuickEntry(
        icon: Icons.settings,
        label: '设置',
        color: _kQuickEntryColorSettings,
        onTap: () => context.go('/settings'),
      ),
    ];
    return SizedBox(
      height: _kQuickEntriesHeight,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding:
            const EdgeInsets.symmetric(horizontal: _kListItemHorizontalPadding),
        itemCount: entries.length,
        separatorBuilder: (_, __) => const SizedBox(width: _kListItemSpacing),
        itemBuilder: (context, index) =>
            QuickEntryButton(entry: entries[index]),
      ),
    );
  }

  void _scrollToGenres() {
    final context = _genreKey.currentContext;
    if (context != null) {
      Scrollable.ensureVisible(
        context,
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeOutCubic,
        alignment: 0.1, // 滚动到距顶部 10% 的位置
      );
    } else if (_homeScrollController.hasClients) {
      // 兜底：如果 GlobalKey 未就绪，滚动到页面底部
      _homeScrollController.animateTo(
        _homeScrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeOutCubic,
      );
    }
  }

  Widget _buildRecentPlaybacksList(
      List<RecentPlayback> records, ColorScheme scheme) {
    // 动态计算卡片宽度：根据屏幕宽度自适应
    // 小屏手机(<360dp): 100, 中屏(360-414dp): 110, 大屏/平板(>414dp): 120
    final screenWidth = MediaQuery.of(context).size.width;
    final cardWidth = screenWidth < _kRecentCardSmallThreshold
        ? _kRecentCardWidthSmall
        : screenWidth <= _kRecentCardMediumThreshold
            ? _kRecentCardWidthMedium
            : _kRecentCardWidthLarge;
    // 列表高度 = 封面(正方形) + 间距 + 标题(1行) + 副标题(1行) + 边距
    final listHeight = cardWidth + 6 + 16 + 14 + 8; // 约 cardWidth + 44

    return SizedBox(
      height: listHeight,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding:
            const EdgeInsets.symmetric(horizontal: _kListItemHorizontalPadding),
        itemCount: records.length,
        separatorBuilder: (_, __) => const SizedBox(width: _kCardSpacing),
        itemBuilder: (context, index) {
          final record = records[index];
          // 第十二轮：移除横向 Dismissible 左滑删除。
          // 该卡片位于横向滚动的 ListView 内，Dismissible 的水平拖拽与列表
          // 自身水平滚动抢同一手势，导致「想滑动列表却把卡片删掉」；
          // 且删除即时生效、无撤销入口。移除操作统一走长按菜单（见
          // _showRecentPlaybackMenu），是有意触发且可看到菜单的显式操作。
          return Material(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(_kCardBorderRadius),
            child: InkWell(
              borderRadius: BorderRadius.circular(_kCardBorderRadius),
              onTap: () => _playRecentPlayback(record),
              onLongPress: () => _showRecentPlaybackMenu(record, scheme),
              child: SizedBox(
              width: cardWidth,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Stack(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(_kCardBorderRadius),
                        child: AspectRatio(
                          aspectRatio: 1,
                          child: record.coverUrl != null
                              ? CachedNetworkImage(
                                  imageUrl: record.coverUrl!,
                                  fit: BoxFit.cover,
                                  cacheManager:
                                      AppImageCacheManager.thumbnail,
                                  errorWidget: (_, __, ___) =>
                                      _albumCoverFallback(scheme),
                                )
                              : _albumCoverFallback(scheme),
                        ),
                      ),
                      // 右下角悬浮播放按钮
                      Positioned(
                        right: _kPlayButtonMargin,
                        bottom: _kPlayButtonMargin,
                        child: GestureDetector(
                          onTap: () => _playRecentPlayback(record),
                          child: Container(
                            width: _kPlayButtonSize,
                            height: _kPlayButtonSize,
                            decoration: BoxDecoration(
                              color: scheme.primary.withValues(alpha: 0.9),
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.2),
                                  blurRadius: 4,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: const Icon(Icons.play_arrow,
                                color: Colors.white,
                                size: _kPlayButtonIconSize),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: kSpacingSm),
                  Text(record.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                          fontSize: _kFontSizeBody,
                          fontWeight: FontWeight.w600,
                          color: scheme.onSurface)),
                  Text(record.subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                          fontSize: 11, color: scheme.onSurfaceVariant)),
                ],
              ),
            ),
          ),
          );
        },
      ),
    );
  }

  void _playRecentPlayback(RecentPlayback record) {
    if (record.mediaType != RecentPlaybackType.song) return;
    // 优先从已加载歌曲列表匹配完整歌曲（保留上下文）；未匹配到时（歌曲在分页
    // 已加载页之外，songs 默认仅前 200 首）按 id 构造最小可播放对象入队，
    // 与 _playPin 同策略，避免误报「该歌曲已不在当前列表中」导致无法播放。
    final songs = ref.read(synologyMusicProvider).songs;
    final match = songs.where((s) => s.id == record.mediaId).toList();
    if (match.isNotEmpty) {
      ref.read(synologyPlaybackProvider.notifier).playQueue(match, 0);
    } else {
      final song = AudioSong(
        id: record.mediaId,
        title: record.title,
        tag: AudioSongTag(artist: record.subtitle),
      );
      ref.read(synologyPlaybackProvider.notifier).playQueue([song], 0);
    }
  }

  Widget _buildPinsList(List<AudioPin> pins, ColorScheme scheme) {
    final gradients = [
      [const Color(0xFFFF6B6B), const Color(0xFFEE5A6F)],
      [const Color(0xFF4ECDC4), const Color(0xFF44A08D)],
      [const Color(0xFF667EEA), const Color(0xFF764BA2)],
      [const Color(0xFFF093FB), const Color(0xFFF5576C)],
      [const Color(0xFF43E97B), const Color(0xFF38F9D7)],
      [const Color(0xFFFFA751), const Color(0xFFFF6B6B)],
    ];
    return SizedBox(
      height: 150,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding:
            const EdgeInsets.symmetric(horizontal: _kListItemHorizontalPadding),
        itemCount: pins.length,
        separatorBuilder: (_, __) => const SizedBox(width: 12),
        itemBuilder: (context, index) {
          final pin = pins[index];
          final gradient = gradients[index % gradients.length];
          return Material(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(_kCardBorderRadius),
            child: InkWell(
              borderRadius: BorderRadius.circular(_kCardBorderRadius),
              onTap: () => _playPin(pin),
              child: SizedBox(
              width: 110,
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: AspectRatio(
                        aspectRatio: 1,
                        child: Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: gradient),
                          ),
                          child: const Icon(Icons.favorite,
                              color: Colors.white, size: 32),
                        ),
                      ),
                    ),
                    const SizedBox(height: kSpacingSm),
                    Text(pin.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                            fontSize: _kFontSizeBody,
                            fontWeight: FontWeight.w600,
                            color: scheme.onSurface)),
                    Text(pin.artist ?? '',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                            fontSize: 11, color: scheme.onSurfaceVariant)),
                  ]),
            ),
          ),
          );
        },
      ),
    );
  }

  void _playPin(AudioPin pin) {
    // Pin 接口只返回简化信息（id/title/artist/album），流地址仅需 song id，
    // 直接构造可播放的最小 AudioSong 入队即可。
    // 不依赖 state.songs 按 id 匹配：songs 是分页加载的（默认仅前 200 首），
    // 收藏歌曲在已加载页之外会误报「已不在列表中」导致无法播放。
    final song = AudioSong(
      id: pin.id,
      title: pin.title,
      tag: AudioSongTag(artist: pin.artist ?? '', album: pin.album ?? ''),
    );
    ref.read(synologyPlaybackProvider.notifier).playQueue([song], 0);
  }

  void _showRecentPlaybackMenu(RecentPlayback record, ColorScheme scheme) {
    showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.play_arrow),
              title: const Text('播放'),
              onTap: () {
                Navigator.pop(ctx);
                _playRecentPlayback(record);
              },
            ),
            ListTile(
              leading: const Icon(Icons.delete_outline),
              title: const Text('移除该记录'),
              onTap: () {
                Navigator.pop(ctx);
                ref
                    .read(recentPlaybacksProvider.notifier)
                    .remove(record.mediaId, record.mediaType);
                // 移除后给一次可见反馈：卡片消失 + 提示，避免用户不确定是否生效
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('已移除「${record.title}」')),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showSongOptions(
      BuildContext context, ColorScheme scheme, AudioSong song) {
    showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // 歌曲信息头部
            ListTile(
              leading: SongCover(songId: song.id, size: 48),
              title: Text(song.title,
                  maxLines: 1, overflow: TextOverflow.ellipsis),
              subtitle: Text(
                song.artistDisplay,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.play_arrow),
              title: const Text('播放'),
              onTap: () {
                Navigator.pop(ctx);
                final songs = ref.read(synologyMusicProvider).songs;
                final index = songs.indexWhere((s) => s.id == song.id);
                if (index >= 0) {
                  ref
                      .read(synologyPlaybackProvider.notifier)
                      .playQueue(songs, index);
                } else {
                  // 歌曲不在已加载分类页（如搜索结果）：以当前单曲入队，
                  // 避免未命中时静默不播（与最近播放/锁定兜底策略一致）。
                  ref
                      .read(synologyPlaybackProvider.notifier)
                      .playSong(song);
                }
              },
            ),
            ListTile(
              leading: const Icon(Icons.playlist_play),
              title: const Text('下一首播放'),
              onTap: () {
                Navigator.pop(ctx);
                // batch122-F1 诚实提示：播放队列尚无插入 API（provider 仅 next() 按
                // 模式切歌），原提示"已添加"为虚假成功反馈，误导用户
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('下一首播放功能暂未实现')),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.playlist_add),
              title: const Text('添加到歌单'),
              onTap: () {
                Navigator.pop(ctx);
                showAddToPlaylistSheet(context, song);
              },
            ),
            ListTile(
              leading: const Icon(Icons.favorite_border),
              title: const Text('收藏'),
              onTap: () {
                Navigator.pop(ctx);
                // batch122-F1 诚实提示：群晖 API 仅 getPins() 读接口无收藏写入，
                // 原提示"已收藏"为虚假成功反馈，误导用户
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('收藏功能暂未实现')),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGenreGrid(List<AudioGenre> genres, ColorScheme scheme) {
    final crossColumn = responsiveGridColumns(
      MediaQuery.sizeOf(context).width,
      2,
    );
    return Padding(
      key: _genreKey,
      padding:
          const EdgeInsets.symmetric(horizontal: _kListItemHorizontalPadding),
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: crossColumn,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 2.2,
        ),
        itemCount: genres.length,
        itemBuilder: (context, index) {
          final genre = genres[index];
          final gradient = _kGenreGradients[index % _kGenreGradients.length];
          return Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () => _playGenreShuffle(genre),
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: gradient,
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            genre.name.isEmpty ? '未分类' : genre.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                                color: Colors.white,
                                fontSize: _kFontSizeMedium,
                                fontWeight: FontWeight.w700),
                          ),
                        ),
                        const Icon(Icons.play_circle_outline,
                            color: Colors.white, size: 20),
                      ],
                    ),
                    const SizedBox(height: kSpacingXs),
                    Text(
                      '${genre.songCount} 首',
                      style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.8),
                          fontSize: 11),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Future<void> _playGenreShuffle(AudioGenre genre) async {
    final name = genre.name.isEmpty ? '未分类' : genre.name;
    // 过程提示：加载成功后必须收起，否则这条「正在加载…」会和后续提示
    // 排队叠在屏幕上（SnackBar 默认 4 秒一条），像卡在加载态。
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('正在加载「$name」流派...')),
    );
    try {
      final songs = await ref
          .read(synologyMusicProvider.notifier)
          .loadGenreSongs(genre.name);
      if (!mounted) return;
      ScaffoldMessenger.of(context).hideCurrentSnackBar();
      if (songs.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('「$name」流派暂无歌曲')),
        );
        return;
      }
      final shuffled = [...songs]..shuffle();
      ref.read(synologyPlaybackProvider.notifier).playQueue(shuffled, 0);
    } catch (e) {
      AppLogger.warn('流派歌曲加载失败',
          data: {'genre': name, 'error': e.toString()});
      if (mounted) {
        ScaffoldMessenger.of(context).hideCurrentSnackBar();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('加载「$name」失败：$e')),
        );
      }
    }
  }

  Widget _albumCoverFallback(ColorScheme scheme) {
    return Container(
      color: scheme.surfaceContainerHighest,
      child: Icon(Icons.album, color: scheme.onSurfaceVariant, size: 32),
    );
  }
}
