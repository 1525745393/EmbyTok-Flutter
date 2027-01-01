// 从 synology_music_view.dart 拆分（part 文件，无行为变化）

part of '../synology_music_view.dart';

// ==================== _MusicListBuilders ====================

extension _MusicListBuilders on _SynologyMusicViewState {
  /// 取歌手名首字母用于 A-Z 索引；非 A-Z 或空名归为 '#'。
  ///
  /// 用代码点判断而非每次 `RegExp('[A-Z]')`：该函数在每次 build 都按歌手
  /// 列表全量调用，正则对象反复编译是纯浪费。非 ASCII（中文歌手、emoji 首字
  /// 符）统一落 '#'，emoji 也不会被截成半个代理对。
  String _artistLetterKey(AudioArtist artist) {
    final name = artist.name.trim();
    if (name.isEmpty) return '#';
    final code = name.codeUnitAt(0);
    if (code >= 0x41 && code <= 0x5A) return name[0];
    if (code >= 0x61 && code <= 0x7A) {
      return String.fromCharCode(code - 0x20); // a-z → A-Z
    }
    return '#';
  }

  Widget _buildLoadingIndicator(ColorScheme scheme) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: kSpacingMd),
      child: Center(
        child: SizedBox(
          width: _kLoadingIndicatorSize,
          height: _kLoadingIndicatorSize,
          child: CircularProgressIndicator(
            strokeWidth: _kLoadingIndicatorStrokeWidth,
            color: scheme.primary,
          ),
        ),
      ),
    );
  }

  /// 触底加载更多失败时的底部槽位：保留旧列表，内联提示并提供点击重试入口。
  /// 与首屏整页错误卡区分——仅用于已有数据、分页拉取下一页失败的场景。
  Widget _buildLoadMoreError(ColorScheme scheme, VoidCallback onRetry) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: kSpacingMd),
      child: Center(
        child: InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: onRetry,
          child: Padding(
            padding: const EdgeInsets.symmetric(
                horizontal: kSpacingMd, vertical: kSpacingSm),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.error_outline, size: 18, color: scheme.error),
                const SizedBox(width: kSpacingSm),
                Text(
                  '加载失败，点击重试',
                  style: TextStyle(
                      color: scheme.onSurfaceVariant,
                      fontSize: _kFontSizeSmall),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildError(String error, ColorScheme scheme) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.error_outline, size: 48, color: scheme.error),
          const SizedBox(height: kSpacingMd),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: kSpacingXxl),
            child: Text(
              error,
              textAlign: TextAlign.center,
              style: TextStyle(
                  color: scheme.onSurfaceVariant, fontSize: _kFontSizeBody),
            ),
          ),
          const SizedBox(height: kSpacingLg),
          // 复用首页刷新链路：首页 Tab 的 loadTab(home) 为空操作，
          // 由 _refreshCurrentTab 路由到 loadHomeData(force:true)
          OutlinedButton.icon(
            onPressed: _refreshCurrentTab,
            icon: const Icon(Icons.refresh, size: 18),
            label: const Text('重试'),
          ),
        ],
      ),
    );
  }

  Widget _buildSongList(List<AudioSong> songs, ColorScheme scheme,
      {bool paginated = true, bool shrinkWrap = false}) {
    if (songs.isEmpty) {
      return _buildEmpty('暂无歌曲', scheme);
    }
    final playback = ref.watch(synologyPlaybackProvider);
    final musicState = ref.watch(synologyMusicProvider);
    // batch124-F1 搜索结果嵌入外层 ListView 时必须 shrinkWrap + 禁滚动，
    // 否则垂直嵌套无界高度直接抛 unbounded height 异常
    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: kSpacingXs),
      shrinkWrap: shrinkWrap,
      physics: shrinkWrap ? const NeverScrollableScrollPhysics() : null,
      itemCount: songs.length +
          (paginated &&
                  (musicState.hasMoreSongs || musicState.loadMoreFailedSongs)
              ? 1
              : 0),
      itemBuilder: (context, index) {
        // 触底加载更多（搜索结果列表不分页，paginated=false 不渲染加载槽）
        if (index >= songs.length) {
          if (musicState.loadMoreFailedSongs) {
            return _buildLoadMoreError(scheme, () {
              ref.read(synologyMusicProvider.notifier).loadMoreSongs();
            });
          }
          if (paginated && !musicState.isLoadingMoreSongs) {
            // 延迟到下一帧触发，避免 build 中副作用
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted) {
                ref.read(synologyMusicProvider.notifier).loadMoreSongs();
              }
            });
          }
          return _buildLoadingIndicator(scheme);
        }
        final song = songs[index];
        final isCurrent = playback.currentSong?.id == song.id;
        return Padding(
          padding: const EdgeInsets.symmetric(
              horizontal: _kSongListHorizontalPadding,
              vertical: _kSongListVerticalPadding),
          child: InkWell(
            borderRadius: BorderRadius.circular(_kSongListBorderRadius),
            onTap: () {
              ref
                  .read(synologyPlaybackProvider.notifier)
                  .playQueue(songs, index);
            },
            onLongPress: () => _showSongOptions(context, scheme, song),
            child: Row(
              children: [
                SongCover(songId: song.id, size: _kSongCoverSize),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          if (isCurrent && playback.isPlaying)
                            Padding(
                              padding: const EdgeInsets.only(right: 6),
                              child: EqualizerBars(
                                color: scheme.primary,
                                size: 12,
                              ),
                            ),
                          Flexible(
                            child: Text(
                              song.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: _kFontSizeMedium,
                                fontWeight: isCurrent
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                                color: isCurrent
                                    ? scheme.primary
                                    : scheme.onSurface,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 3),
                      Text(
                        [
                          if (song.artistDisplay.isNotEmpty) song.artistDisplay,
                          if (song.albumDisplay.isNotEmpty) song.albumDisplay,
                        ].join(' · '),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                            fontSize: _kFontSizeSmall,
                            color: scheme.onSurfaceVariant),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  song.durationText,
                  style: TextStyle(
                      fontSize: _kFontSizeSmall,
                      color: scheme.onSurfaceVariant),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildAlbumGrid(List<AudioAlbum> albums, ColorScheme scheme,
      {bool paginated = true, bool shrinkWrap = false}) {
    if (albums.isEmpty) {
      return _buildEmpty('暂无专辑', scheme);
    }
    final musicState = ref.watch(synologyMusicProvider);
    final showLoadingCell = paginated &&
        (musicState.hasMoreAlbums || musicState.loadMoreFailedAlbums);
    final crossColumn = responsiveGridColumns(
      MediaQuery.sizeOf(context).width,
      _kAlbumGridCrossAxisCount,
    );
    // batch124-F1 搜索结果嵌入外层 ListView 时必须 shrinkWrap + 禁滚动
    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(kSpacingMd, kSpacingXs, kSpacingMd, kSpacingMd),
      shrinkWrap: shrinkWrap,
      physics: shrinkWrap ? const NeverScrollableScrollPhysics() : null,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossColumn,
        childAspectRatio: _kAlbumGridChildAspectRatio,
        mainAxisSpacing: _kAlbumGridMainAxisSpacing,
        crossAxisSpacing: _kAlbumGridCrossAxisSpacing,
      ),
      itemCount: albums.length + (showLoadingCell ? 1 : 0),
      itemBuilder: (context, index) {
        // 触底加载更多
        if (index >= albums.length) {
          if (musicState.loadMoreFailedAlbums) {
            return _buildLoadMoreError(scheme, () {
              ref.read(synologyMusicProvider.notifier).loadMoreAlbums();
            });
          }
          if (!musicState.isLoadingMoreAlbums && paginated) {
            // 延迟到下一帧触发，避免 build 中副作用
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted) {
                ref.read(synologyMusicProvider.notifier).loadMoreAlbums();
              }
            });
          }
          return _buildLoadingIndicator(scheme);
        }
        final album = albums[index];
        return InkWell(
          borderRadius: BorderRadius.circular(_kAlbumGridBorderRadius),
          onTap: () => _showAlbumSongs(album),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 大封面卡片（QQ音乐/酷狗专辑风格）
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius:
                        BorderRadius.circular(_kAlbumGridBorderRadius),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.12),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius:
                        BorderRadius.circular(_kAlbumGridBorderRadius),
                    child: AlbumCover(album: album),
                  ),
                ),
              ),
              const SizedBox(height: kSpacingSm),
              Text(
                album.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                    fontSize: _kFontSizeBody,
                    fontWeight: FontWeight.w600,
                    color: scheme.onSurface),
              ),
              const SizedBox(height: kSpacingXs),
              Text(
                album.artistDisplay.isEmpty ? '未知歌手' : album.artistDisplay,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 11, color: scheme.onSurfaceVariant),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildArtistList(List<AudioArtist> artists, ColorScheme scheme,
      {bool paginated = true}) {
    if (artists.isEmpty) {
      return _buildEmpty('暂无歌手', scheme);
    }
    final musicState = ref.watch(synologyMusicProvider);
    final showLoadingCell = paginated &&
        (musicState.hasMoreArtists || musicState.loadMoreFailedArtists);
    final crossColumn = responsiveGridColumns(
      MediaQuery.sizeOf(context).width,
      _kArtistGridCrossAxisCount,
    );
    final grid = GridView.builder(
      controller: _artistScrollController,
      padding: const EdgeInsets.fromLTRB(kSpacingMd, kSpacingSm, kSpacingXxl, kSpacingMd),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossColumn,
        childAspectRatio: _kArtistGridChildAspectRatio,
        mainAxisSpacing: _kArtistGridMainAxisSpacing,
        crossAxisSpacing: _kArtistGridCrossAxisSpacing,
      ),
      itemCount: artists.length + (showLoadingCell ? 1 : 0),
      itemBuilder: (context, index) {
        // 触底加载更多
        if (index >= artists.length) {
          if (musicState.loadMoreFailedArtists) {
            return _buildLoadMoreError(scheme, () {
              ref.read(synologyMusicProvider.notifier).loadMoreArtists();
            });
          }
          if (!musicState.isLoadingMoreArtists && paginated) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted) {
                ref.read(synologyMusicProvider.notifier).loadMoreArtists();
              }
            });
          }
          return _buildLoadingIndicator(scheme);
        }
        final artist = artists[index];
        // 圆形头像网格（QQ音乐/酷狗歌手风格）：优先显示 NAS 歌手图，
        // 无图时回退为首字母渐变头像
        return InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () => _showArtistSongs(artist),
          child: Column(
            children: [
              ArtistAvatar(artistName: artist.name, size: 72),
              const SizedBox(height: kSpacingSm),
              Text(
                artist.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: TextStyle(
                    fontSize: _kFontSizeBody,
                    fontWeight: FontWeight.w600,
                    color: scheme.onSurface),
              ),
            ],
          ),
        );
      },
    );

    // 右侧 A-Z 字母索引：预建字母 → 首个歌手索引映射，点击 O(1) 查表
    final letterFirstIndex = <String, int>{};
    for (var i = 0; i < artists.length; i++) {
      letterFirstIndex.putIfAbsent(_artistLetterKey(artists[i]), () => i);
    }
    final sortedLetters = letterFirstIndex.keys.toList()..sort();
    if (sortedLetters.length < 2) return grid;
    return Stack(
      children: [
        grid,
        Positioned(
          right: 0,
          top: 0,
          bottom: 0,
          child: Center(
            // 字母较多（A-Z + #）时横屏/小屏高度不够，Column 会溢出报错；
            // 整体等比缩小而不是截断，保证索引始终完整可用。
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: sortedLetters.map((ch) {
                  return GestureDetector(
                    onTap: () {
                      final idx = letterFirstIndex[ch] ?? -1;
                      if (idx < 0 || !_artistScrollController.hasClients) return;
                      // batch124-F2 行高按网格真实尺寸计算（单元格宽 / 纵横比 +
                      // 主轴间距），取代固定 96 估算，避免索引导航系统性偏移；
                      // 可用宽度直接由网格左右内边距常量推出，不再写死 12/32
                      final availWidth = MediaQuery.sizeOf(context).width -
                          kSpacingMd -
                          kSpacingXxl;
                      final cellWidth =
                          availWidth / _kArtistGridCrossAxisCount;
                      final rowHeight =
                          cellWidth / _kArtistGridChildAspectRatio +
                              _kArtistGridMainAxisSpacing;
                      final row = idx ~/ _kArtistGridCrossAxisCount;
                      _artistScrollController.animateTo(
                        (row * rowHeight).toDouble(),
                        duration: const Duration(milliseconds: 200),
                        curve: Curves.easeOut,
                      );
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                          vertical: 1.5, horizontal: 4),
                      child: Text(ch,
                          style: TextStyle(
                              fontSize: 12,
                              color: scheme.onSurface.withValues(alpha: 0.7))),
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPlaylistList(List<AudioPlaylist> playlists, ColorScheme scheme) {
    if (playlists.isEmpty) {
      return _buildEmpty('暂无歌单', scheme);
    }
    final crossColumn = responsiveGridColumns(
      MediaQuery.sizeOf(context).width,
      _kPlaylistGridCrossAxisCount,
    );
    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(kSpacingMd, kSpacingXs, kSpacingMd, kSpacingMd),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossColumn,
        childAspectRatio: _kPlaylistGridChildAspectRatio,
        mainAxisSpacing: _kPlaylistGridMainAxisSpacing,
        crossAxisSpacing: _kPlaylistGridCrossAxisSpacing,
      ),
      itemCount: playlists.length,
      itemBuilder: (context, index) {
        final playlist = playlists[index];
        // 歌单封面渐变取色（QQ音乐/酷狗歌单卡风格）
        final colors = _kPlaylistGradients[index % _kPlaylistGradients.length];
        return InkWell(
          borderRadius: BorderRadius.circular(_kPlaylistGridBorderRadius),
          onTap: () => _showPlaylistSongs(playlist),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius:
                        BorderRadius.circular(_kPlaylistGridBorderRadius),
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: colors,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: colors.last.withValues(alpha: 0.35),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Stack(
                    children: [
                      Center(
                        child: Icon(
                          Icons.queue_music,
                          color: Colors.white.withValues(alpha: 0.9),
                          size: _kPlaylistCoverIconSize,
                        ),
                      ),
                      // 右上角类型角标
                      Positioned(
                        top: 8,
                        right: 8,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.25),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            playlist.type == 'smart' ? '智能' : '普通',
                            style: const TextStyle(
                              fontSize: _kFontSizeTiny,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: kSpacingSm),
              Text(
                playlist.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                    fontSize: _kFontSizeBody,
                    fontWeight: FontWeight.w600,
                    color: scheme.onSurface),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSearchResult(SynologyMusicState state, ColorScheme scheme) {
    if (state.isLoading && state.searchResult == null) {
      return LoadingStateCard.generic();
    }
    final result = state.searchResult;
    if (result == null ||
        (result.songs.isEmpty &&
            result.albums.isEmpty &&
            result.artists.isEmpty)) {
      return _buildEmpty('未找到「${state.searchKeyword}」相关内容', scheme);
    }
    return ListView(
      padding: const EdgeInsets.symmetric(vertical: kSpacingXs),
      children: [
        if (result.songs.isNotEmpty) ...[
          _buildSectionHeader('歌曲 (${result.songs.length})', scheme),
          _buildSongList(result.songs, scheme,
              paginated: false, shrinkWrap: true),
        ],
        if (result.albums.isNotEmpty) ...[
          _buildSectionHeader('专辑 (${result.albums.length})', scheme),
          _buildAlbumGrid(result.albums, scheme,
              paginated: false, shrinkWrap: true),
        ],
        if (result.artists.isNotEmpty) ...[
          _buildSectionHeader('歌手 (${result.artists.length})', scheme),
          // 搜索结果：头像 + 简介 + 出处 列表（供用户选择）
          _buildArtistSearchList(result.artists, scheme),
        ],
      ],
    );
  }

  Widget _buildSectionHeader(String title, ColorScheme scheme) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(kSpacingLg, kSpacingMd, kSpacingLg, kSpacingXs),
      child: Text(
        title,
        style: TextStyle(
          fontSize: _kFontSizeBody,
          fontWeight: FontWeight.w700,
          color: scheme.onSurfaceVariant,
        ),
      ),
    );
  }

  Widget _buildArtistSearchList(List<AudioArtist> artists, ColorScheme scheme) {
    return Column(
      children: [
        for (final artist in artists)
          ArtistSearchTile(
            artist: artist,
            // 顶部全局搜索只查群晖本地库
            hitSource: ArtistInfoSource.synology,
            onTap: () => _showArtistSongs(artist),
          ),
      ],
    );
  }

  Widget _buildEmpty(String text, ColorScheme scheme) {
    // 使用可滚动容器保证下拉刷新可用
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: SizedBox(
          height: constraints.maxHeight,
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.music_off_outlined,
                    size: 48, color: scheme.onSurfaceVariant),
                const SizedBox(height: kSpacingMd),
                Text(
                  text,
                  style: TextStyle(
                      color: scheme.onSurfaceVariant,
                      fontSize: _kFontSizeMedium),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
