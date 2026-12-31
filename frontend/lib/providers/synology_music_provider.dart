// 群晖 Audio Station 音乐库状态管理
//
// 管理歌曲/专辑/歌手/歌单列表的加载状态与错误处理。
// 数据按需加载（进入 Tab 才请求），支持下拉刷新。

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/audio_models.dart';
import '../services/synology_audio_api.dart';
import '../utils/logger.dart';
import 'synology_auth_provider.dart';

/// 音乐库分类
enum SynologyMusicTab {
  home('首页'),
  songs('歌曲'),
  albums('专辑'),
  artists('歌手'),
  playlists('歌单');
  const SynologyMusicTab(this.label);

  final String label;
}

/// 音乐库状态
class SynologyMusicState {

  const SynologyMusicState({
    this.isLoading = false,
    this.error,
    this.songs = const [],
    this.albums = const [],
    this.artists = const [],
    this.playlists = const [],
    this.recentAlbums = const [],
    this.topArtists = const [],
    this.genres = const [],
    this.pins = const [],
    this.isHomeLoaded = false,
    this.hasMoreSongs = false,
    this.isLoadingMoreSongs = false,
    this.hasMoreAlbums = false,
    this.isLoadingMoreAlbums = false,
    this.hasMoreArtists = false,
    this.isLoadingMoreArtists = false,
    this.loadMoreFailedSongs = false,
    this.loadMoreFailedAlbums = false,
    this.loadMoreFailedArtists = false,
    this.isSearching = false,
    this.searchKeyword = '',
    this.searchResult,
  });
  final bool isLoading;
  final String? error;

  final List<AudioSong> songs;
  final List<AudioAlbum> albums;
  final List<AudioArtist> artists;
  final List<AudioPlaylist> playlists;

  /// 首页专用数据（PRD 模块）
  final List<AudioAlbum> recentAlbums; // 最近添加（time_add 倒序）
  final List<AudioArtist> topArtists; // 首页艺术家（契约 name 序前 15，DSM 不支持按歌曲数排序）
  final List<AudioGenre> genres; // 音乐流派
  final List<AudioPin> pins; // 我的锁定（用户收藏的歌曲）
  final bool isHomeLoaded; // 首页数据是否已加载

  /// 歌曲分页状态
  final bool hasMoreSongs;
  final bool isLoadingMoreSongs;

  /// 专辑分页状态
  final bool hasMoreAlbums;
  final bool isLoadingMoreAlbums;

  /// 歌手分页状态
  final bool hasMoreArtists;
  final bool isLoadingMoreArtists;

  /// 各分类分页失败标记：触底加载更多失败后置位，底部槽位据此渲染重试入口；
  /// 重试成功或重新加载对应分类时复位。与首屏整页错误（`error`）区分。
  final bool loadMoreFailedSongs;
  final bool loadMoreFailedAlbums;
  final bool loadMoreFailedArtists;

  /// 搜索状态
  final bool isSearching;
  final String searchKeyword;
  final AudioSearchResult? searchResult;

  SynologyMusicState copyWith({
    bool? isLoading,
    String? error,
    List<AudioSong>? songs,
    List<AudioAlbum>? albums,
    List<AudioArtist>? artists,
    List<AudioPlaylist>? playlists,
    List<AudioAlbum>? recentAlbums,
    List<AudioArtist>? topArtists,
    List<AudioGenre>? genres,
    List<AudioPin>? pins,
    bool? isHomeLoaded,
    bool? hasMoreSongs,
    bool? isLoadingMoreSongs,
    bool? hasMoreAlbums,
    bool? isLoadingMoreAlbums,
    bool? hasMoreArtists,
    bool? isLoadingMoreArtists,
    bool? loadMoreFailedSongs,
    bool? loadMoreFailedAlbums,
    bool? loadMoreFailedArtists,
    bool? isSearching,
    String? searchKeyword,
    AudioSearchResult? searchResult,
  }) {
    return SynologyMusicState(
      isLoading: isLoading ?? this.isLoading,
      error: error ?? this.error,
      songs: songs ?? this.songs,
      albums: albums ?? this.albums,
      artists: artists ?? this.artists,
      playlists: playlists ?? this.playlists,
      recentAlbums: recentAlbums ?? this.recentAlbums,
      topArtists: topArtists ?? this.topArtists,
      genres: genres ?? this.genres,
      pins: pins ?? this.pins,
      isHomeLoaded: isHomeLoaded ?? this.isHomeLoaded,
      hasMoreSongs: hasMoreSongs ?? this.hasMoreSongs,
      isLoadingMoreSongs: isLoadingMoreSongs ?? this.isLoadingMoreSongs,
      hasMoreAlbums: hasMoreAlbums ?? this.hasMoreAlbums,
      isLoadingMoreAlbums: isLoadingMoreAlbums ?? this.isLoadingMoreAlbums,
      hasMoreArtists: hasMoreArtists ?? this.hasMoreArtists,
      isLoadingMoreArtists: isLoadingMoreArtists ?? this.isLoadingMoreArtists,
      loadMoreFailedSongs: loadMoreFailedSongs ?? this.loadMoreFailedSongs,
      loadMoreFailedAlbums: loadMoreFailedAlbums ?? this.loadMoreFailedAlbums,
      loadMoreFailedArtists:
          loadMoreFailedArtists ?? this.loadMoreFailedArtists,
      isSearching: isSearching ?? this.isSearching,
      searchKeyword: searchKeyword ?? this.searchKeyword,
      searchResult: searchResult ?? this.searchResult,
    );
  }
}

/// 单页大小（与 DSM 默认一致）
const int _pageSize = 200;

/// 分页拉全量的页数兜底：NAS 重复满页或 totalCount 异常时避免无限循环
const int _maxMusicPages = 20;

class SynologyMusicNotifier extends StateNotifier<SynologyMusicState> {

  SynologyMusicNotifier(this._ref) : super(const SynologyMusicState());
  final Ref _ref;
  final Map<SynologyMusicTab, bool> _loaded = {};

  /// 各分类在途请求：重复进入复用同一 future，避免并发触发重复网络请求。
  /// force 刷新不复用在途请求。
  final Map<SynologyMusicTab, Future<void>> _tabInFlight = {};

  /// 首页在途请求；force 刷新不复用。
  Future<void>? _homeInFlight;

  /// 数据代次：`reset()`（登出清空）时自增。
  /// 视图侧用它判断「Provider 已被清空但账号指纹没变」的情况——例如登出后
  /// 又登录同一群晖账号，指纹与上一轮相同，但内存数据已被 reset 清掉，
  /// 必须先重新初始化，否则音乐首页会一直是空白。
  int _generation = 0;

  /// 当前数据代次（只读，供视图判断是否需要重新初始化）。
  int get generation => _generation;

  SynologyAudioApi get _api =>
      _ref.read(synologyAuthProvider.notifier).api;

  bool get _isLoggedIn => _ref.read(synologyAuthProvider).isLoggedIn;

  /// 会话过期（105）时先用保存密码自动续期一次并重试；续期失败或非过期异常
  /// 原样上抛。供直抛异常的列表/分页路径复用，避免过期即卡死报错。
  /// 首页 `_loadHomeOnce` 内部按模块聚合吞错，不走此 helper（见其续期分支）。
  Future<T> _withRenewal<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on SynologySessionExpiredException {
      final renewed =
          await _ref.read(synologyAuthProvider.notifier).renewSession();
      if (!renewed) rethrow;
      return await action();
    }
  }

  /// 按需加载指定分类数据（已加载则跳过；下拉刷新时 force=true）。
  /// 在途请求复用同一 future，避免快速切 Tab / 重复触发并发拉取同一分类。
  Future<void> loadTab(SynologyMusicTab tab, {bool force = false}) async {
    if (!_isLoggedIn) return;
    if (!force) {
      final pending = _tabInFlight[tab];
      if (pending != null) return pending;
      if (_loaded[tab] == true) return;
    }
    final future = _loadTabOnce(tab);
    _tabInFlight[tab] = future;
    try {
      await future;
    } finally {
      _tabInFlight.remove(tab);
    }
  }

  Future<void> _loadTabOnce(SynologyMusicTab tab) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      switch (tab) {
        case SynologyMusicTab.home:
          // 首页复用其他 Tab 数据，无需单独加载
          state = state.copyWith(isLoading: false);
          break;
        case SynologyMusicTab.songs:
          final songs = await _withRenewal(
              () => _api.getSongs(offset: 0, limit: _pageSize));
          state = state.copyWith(
            isLoading: false,
            songs: songs,
            hasMoreSongs: songs.length >= _pageSize,
            isLoadingMoreSongs: false,
            loadMoreFailedSongs: false,
          );
        case SynologyMusicTab.albums:
          final albums = await _withRenewal(
              () => _api.getAlbums(offset: 0, limit: _pageSize));
          state = state.copyWith(
            isLoading: false,
            albums: albums,
            hasMoreAlbums: albums.length >= _pageSize,
            isLoadingMoreAlbums: false,
            loadMoreFailedAlbums: false,
          );
        case SynologyMusicTab.artists:
          final artists = await _withRenewal(
              () => _api.getArtists(offset: 0, limit: _pageSize));
          state = state.copyWith(
            isLoading: false,
            artists: artists,
            hasMoreArtists: artists.length >= _pageSize,
            isLoadingMoreArtists: false,
            loadMoreFailedArtists: false,
          );
        case SynologyMusicTab.playlists:
          // 歌单数量通常远小于歌曲，且无分页加载更多状态；
          // 一次性按 offset 循环拉全量，避免超过单页上限（200）时
          // 歌单列表静默截断（与歌曲/专辑/歌手的分页列表不同，歌单 Tab 无触底加载）。
          final allPlaylists = <AudioPlaylist>[];
          var playlistOffset = 0;
          for (var p = 0; p < _maxMusicPages; p++) {
            final page = await _withRenewal(
                () => _api.getPlaylists(
                    offset: playlistOffset, limit: _pageSize));
            if (page.isEmpty) break;
            allPlaylists.addAll(page);
            if (page.length < _pageSize) break;
            playlistOffset += _pageSize;
          }
          state = state.copyWith(isLoading: false, playlists: allPlaylists);
      }
      _loaded[tab] = true;
    } catch (e, st) {
      AppLogger.error('加载音乐库失败', data: {'tab': tab.name}, error: e, stackTrace: st);
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  /// 加载首页专用数据（PRD 模块）：最近添加专辑 + 艺术家 + 音乐流派
  ///
  /// 并发请求 4 个接口，单个失败不影响其他模块（batch97-F1：此前 Future.wait
  /// 任一失败即整体抛错、成功结果也被丢弃，导致首页全部模块空白）。
  /// 返回首个错误（无错误返回 null），供会话过期续期判断。
  /// 已加载则跳过（force 时强制刷新）。
  Future<Object?> _loadHomeOnce() async {
    List<AudioAlbum>? recentAlbums;
    List<AudioArtist>? topArtists;
    List<AudioGenre>? genres;
    List<AudioPin>? pins;
    Object? firstError;

    Future<void> guarded(
      Future<Object?> Function() load,
      void Function(Object? value) assign,
    ) async {
      try {
        assign(await load());
      } catch (e) {
        firstError ??= e;
      }
    }

    await Future.wait([
      guarded(
        // 最近添加：契约 Album list sort_by=time（入库时间）desc
        () => _api.getAlbums(sort: 'time', direction: 'desc', limit: 10),
        (v) => recentAlbums = v as List<AudioAlbum>?,
      ),
      guarded(
        // 艺术家：契约 Artist list sort_by 仅 name；song_count 为契约外枚举，
        // DSM 实测（2026-10-31 DS920+）会忽略该键并回退 name 排序（方向仍生效），
        // 且 Artist 响应无 song_count 字段——契约内无法实现"热门"，故不传排序参数，
        // 使用契约默认 name 序（与群晖 UI 艺术家视图一致）
        () => _api.getArtists(limit: 15),
        (v) => topArtists = v as List<AudioArtist>?,
      ),
      guarded(
        () => _api.getGenres(limit: 50),
        (v) => genres = v as List<AudioGenre>?,
      ),
      guarded(
        () => _api.getPins(),
        (v) => pins = v as List<AudioPin>?,
      ),
    ]);

    // 失败模块保留旧值（首次加载时为空），不覆盖其他成功模块
    state = state.copyWith(
      recentAlbums: recentAlbums ?? state.recentAlbums,
      topArtists: topArtists ?? state.topArtists,
      genres: genres ?? state.genres,
      pins: pins ?? state.pins,
      isHomeLoaded: true,
      error: firstError?.toString(),
    );
    return firstError;
  }

  Future<void> loadHomeData({bool force = false}) async {
    if (!_isLoggedIn) return;
    if (!force) {
      final pending = _homeInFlight;
      if (pending != null) return pending;
      if (state.isHomeLoaded) return;
    }
    final future = _loadHomeDataOnce();
    _homeInFlight = future;
    try {
      await future;
    } finally {
      _homeInFlight = null;
    }
  }

  Future<void> _loadHomeDataOnce() async {
    try {
      final error = await _loadHomeOnce();
      if (error == null) return;
      // 会话过期（105）：用保存的密码自动续期后重试一次
      if (error is SynologySessionExpiredException) {
        AppLogger.warn('群晖会话过期，尝试自动续期');
        final renewed =
            await _ref.read(synologyAuthProvider.notifier).renewSession();
        if (renewed) {
          await _loadHomeOnce();
          return;
        }
        // batchF6：续期失败（未保存密码/重登失败）落错误状态，引导用户重新登录，
        // 避免首页停留在加载中/旧数据且无任何提示。
        state = state.copyWith(
          isHomeLoaded: true,
          error: '会话已过期且无法自动续期，请重新登录',
        );
        return;
      }
    } catch (e, st) {
      AppLogger.error('加载首页数据失败', error: e, stackTrace: st);
      state = state.copyWith(isHomeLoaded: true, error: e.toString());
    }
  }

  /// 加载歌曲列表下一页（滚动到底部触发）
  Future<void> loadMoreSongs() async {
    if (!_isLoggedIn) return;
    if (state.isLoading || state.isLoadingMoreSongs || !state.hasMoreSongs) {
      return;
    }
    state = state.copyWith(
        isLoadingMoreSongs: true, error: null, loadMoreFailedSongs: false);
    try {
      final more = await _withRenewal(
        () => _api.getSongs(
          offset: state.songs.length,
          limit: _pageSize,
        ),
      );
      if (more.isEmpty) {
        state = state.copyWith(
            isLoadingMoreSongs: false,
            hasMoreSongs: false,
            loadMoreFailedSongs: false);
        return;
      }
      state = state.copyWith(
        isLoadingMoreSongs: false,
        songs: [...state.songs, ...more],
        hasMoreSongs: more.length >= _pageSize,
        loadMoreFailedSongs: false,
      );
    } catch (e, st) {
      AppLogger.error('加载更多歌曲失败', error: e, stackTrace: st);
      state = state.copyWith(
          isLoadingMoreSongs: false,
          error: e.toString(),
          loadMoreFailedSongs: true);
    }
  }

  /// 加载专辑下一页（滚动到底部触发）
  Future<void> loadMoreAlbums() async {
    if (!_isLoggedIn) return;
    if (state.isLoading || state.isLoadingMoreAlbums || !state.hasMoreAlbums) {
      return;
    }
    state = state.copyWith(
        isLoadingMoreAlbums: true,
        error: null,
        loadMoreFailedAlbums: false);
    try {
      final more = await _withRenewal(
        () => _api.getAlbums(
          offset: state.albums.length,
          limit: _pageSize,
        ),
      );
      if (more.isEmpty) {
        state = state.copyWith(
            isLoadingMoreAlbums: false,
            hasMoreAlbums: false,
            loadMoreFailedAlbums: false);
        return;
      }
      state = state.copyWith(
        isLoadingMoreAlbums: false,
        albums: [...state.albums, ...more],
        hasMoreAlbums: more.length >= _pageSize,
        loadMoreFailedAlbums: false,
      );
    } catch (e, st) {
      AppLogger.error('加载更多专辑失败', error: e, stackTrace: st);
      state = state.copyWith(
          isLoadingMoreAlbums: false,
          error: e.toString(),
          loadMoreFailedAlbums: true);
    }
  }

  /// 加载歌手下一页（滚动到底部触发）
  Future<void> loadMoreArtists() async {
    if (!_isLoggedIn) return;
    if (state.isLoading || state.isLoadingMoreArtists || !state.hasMoreArtists) {
      return;
    }
    state = state.copyWith(
        isLoadingMoreArtists: true,
        error: null,
        loadMoreFailedArtists: false);
    try {
      final more = await _withRenewal(
        () => _api.getArtists(
          offset: state.artists.length,
          limit: _pageSize,
        ),
      );
      if (more.isEmpty) {
        state = state.copyWith(
            isLoadingMoreArtists: false,
            hasMoreArtists: false,
            loadMoreFailedArtists: false);
        return;
      }
      state = state.copyWith(
        isLoadingMoreArtists: false,
        artists: [...state.artists, ...more],
        hasMoreArtists: more.length >= _pageSize,
        loadMoreFailedArtists: false,
      );
    } catch (e, st) {
      AppLogger.error('加载更多歌手失败', error: e, stackTrace: st);
      state = state.copyWith(
          isLoadingMoreArtists: false,
          error: e.toString(),
          loadMoreFailedArtists: true);
    }
  }

  /// 加载专辑内的歌曲
  ///
  /// getSongs 按专辑名过滤并默认单页 200；大专辑（>200 首，如古典全集/合辑）
  /// 若只取单页会静默截断，且「播放全部」只播已加载部分（与已修
  /// artistSongsProvider 同族），因此按 offset 循环拉全量。
  ///
  /// 加载失败时异常上抛，由调用方（弹层/导出）弹失败提示；不再吞成空列表，
  /// 否则网络失败会被误呈现为「专辑内暂无歌曲」。
  Future<List<AudioSong>> loadAlbumSongs(AudioAlbum album) async {
    if (!_isLoggedIn) return const [];
    try {
      final all = <AudioSong>[];
      var offset = 0;
      for (var p = 0; p < _maxMusicPages; p++) {
        final page = await _withRenewal(
            () => _api.getSongs(
            album: album.name, offset: offset, limit: _pageSize));
        if (page.isEmpty) break;
        all.addAll(page);
        if (page.length < _pageSize) break;
        offset += _pageSize;
      }
      return all;
    } catch (e, st) {
      AppLogger.error('加载专辑歌曲失败', data: {'album': album.name}, error: e, stackTrace: st);
      rethrow;
    }
  }

  /// 加载歌单内的歌曲
  ///
  /// 加载失败时异常上抛，由调用方（弹层/导出）弹失败提示；不再吞成空列表，
  /// 否则网络失败会被误呈现为「歌单内暂无歌曲」。
  Future<List<AudioSong>> loadPlaylistSongs(String playlistId) async {
    if (!_isLoggedIn) return const [];
    try {
      return await _withRenewal(() => _api.getPlaylistSongs(playlistId));
    } catch (e, st) {
      AppLogger.error('加载歌单歌曲失败', error: e, stackTrace: st);
      rethrow;
    }
  }

  /// 加载某流派下的全部歌曲（流派洗牌播放用）
  ///
  /// getSongs 按流派过滤默认单页；大流派（>单页上限）若只取单页会静默截断，
  /// 因此按 offset 循环拉全量，与专辑歌曲/歌单歌曲口径一致。
  /// 加载失败时异常上抛，由调用方弹失败提示。
  Future<List<AudioSong>> loadGenreSongs(String genreName) async {
    if (!_isLoggedIn) return const [];
    try {
      final all = <AudioSong>[];
      var offset = 0;
      for (var p = 0; p < _maxMusicPages; p++) {
        final page = await _withRenewal(
            () => _api.getSongs(
            genre: genreName, offset: offset, limit: _pageSize));
        if (page.isEmpty) break;
        all.addAll(page);
        if (page.length < _pageSize) break;
        offset += _pageSize;
      }
      return all;
    } catch (e, st) {
      AppLogger.error('加载流派歌曲失败',
          data: {'genre': genreName}, error: e, stackTrace: st);
      rethrow;
    }
  }

  /// 搜索请求序号：快速连续搜索时丢弃过期响应，避免乱序覆盖
  int _searchSeq = 0;

  /// 搜索（keyword 为空则退出搜索态）
  Future<void> search(String keyword) async {
    final kw = keyword.trim();
    if (!_isLoggedIn) return;
    if (kw.isEmpty) {
      // 退出搜索态：递增序号使在途搜索请求失效（过期响应不复活结果）
      _searchSeq++;
      state = state.copyWith(isSearching: false, searchKeyword: '', searchResult: null);
      return;
    }
    final seq = ++_searchSeq;
    state = state.copyWith(isSearching: true, searchKeyword: kw, isLoading: true, error: null);
    try {
      final result = await _withRenewal(() => _api.search(kw));
      // 期间用户又输入了新的关键词：本响应已过期，丢弃
      if (seq != _searchSeq) return;
      state = state.copyWith(isLoading: false, searchResult: result);
    } catch (e, st) {
      if (seq != _searchSeq) return;
      AppLogger.error('搜索音乐失败', data: {'keyword': kw}, error: e, stackTrace: st);
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  /// 退出搜索态（清空关键词与结果）
  void clearSearch() {
    state = state.copyWith(isSearching: false, searchKeyword: '', searchResult: null);
  }

  /// 清空错误
  void clearError() {
    if (state.error != null) {
      state = state.copyWith(error: null);
    }
  }

  /// 清空全部内存状态（全局登出 / 切换账号前调用）。
  ///
  /// 避免上一账号的歌曲/专辑/歌手/歌单/精选等列表残留被其他页面读到；
  /// 同时丢弃在途请求缓存与已加载标记，下次登录后按需重新加载。
  void reset() {
    // 代次自增：视图的初始化守卫据此感知「数据已被清空」，同账号再登录时
    // 会重新走一遍首屏加载（见 _SynologyMusicViewState.initState）。
    _generation++;
    _loaded.clear();
    _tabInFlight.clear();
    _homeInFlight = null;
    _searchSeq++;
    state = const SynologyMusicState();
  }
}

/// 音乐库 Provider
final synologyMusicProvider =
    StateNotifierProvider<SynologyMusicNotifier, SynologyMusicState>(
  (ref) => SynologyMusicNotifier(ref),
);
