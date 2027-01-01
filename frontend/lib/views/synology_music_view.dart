// 群晖 Audio Station 音乐浏览页面（独立路由 /music）
//
// 功能：
// - 分类浏览：歌曲 / 专辑 / 歌手 / 歌单（按需加载）
// - 顶部搜索：SYNO.AudioStation.Search（歌曲 + 专辑 + 歌手）
// - 点击歌曲即播，底部 mini player 常驻控制
// - 专辑 / 歌单 / 歌手点击展开歌曲列表（底部弹层）
//
// 交互参考主流音乐 App：列表 + 底部播放条 + 分类 Tab。

import 'dart:async';
import '../utils/colors.dart';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../models/audio_models.dart';
import '../providers/providers.dart';
import '../providers/recent_playbacks_provider.dart';
import '../providers/play_events_provider.dart';
import '../providers/playlists_provider.dart';
import '../utils/image_cache_manager.dart';
import '../utils/logger.dart';
import 'music/equalizer_bars.dart';
import 'music/music_cover_widgets.dart';
import 'music/mini_player_bar.dart';
import 'music/add_to_playlist_sheet.dart';
import 'music/home_widgets.dart';
import '../widgets/loading_state_card.dart';
import 'music/horizontal_lists.dart';
import '../utils/constants.dart';
import '../utils/responsive.dart';
import 'server_switch_sheet.dart';
part 'synology_music/constants.dart';
part 'synology_music/home_tab.dart';
part 'synology_music/list_builders.dart';
part 'synology_music/sheets.dart';

class SynologyMusicView extends ConsumerStatefulWidget {
  /// [showBackButton]：独立路由（/music）进入时显示返回按钮；
  /// 作为音乐服务模式首页（/）时不显示返回。
  /// [initialTab]：初始显示的 Tab，默认首页。
  /// [showTabBar]：是否显示顶部分类 TabBar，MainView 首页 Tab 设为 false。
  /// [showMiniPlayer]：是否显示底部迷你播放条，MainView 统一显示时设为 false。
  const SynologyMusicView({
    super.key,
    this.showBackButton = true,
    this.initialTab = SynologyMusicTab.home,
    this.showTabBar = true,
    this.showMiniPlayer = true,
  });

  final bool showBackButton;
  final SynologyMusicTab initialTab;
  final bool showTabBar;
  final bool showMiniPlayer;

  @override
  ConsumerState<SynologyMusicView> createState() => _SynologyMusicViewState();
}

class _SynologyMusicViewState extends ConsumerState<SynologyMusicView>
    with SingleTickerProviderStateMixin {
  /// 全局初始化标志：MainView 中有两个 SynologyMusicView 实例（首页+音乐库），
  /// 仅第一个实例执行全局初始化（loadTab/loadHomeData/restorePlayback），
  /// 避免双倍网络请求和恢复逻辑竞态。两个实例共享同一 Provider，数据互通。
  ///
  /// P3 修复（审查报告未闭合候选）：记录执行初始化的账号指纹（serverUrl|account）。
  /// 登出后登录另一个群晖账号时指纹变化会重新初始化——否则 static 一次性标志
  /// 会让音乐页残留上一账号的专辑/歌曲（Provider 数据不会被登出清空）。
  ///
  /// 第十二轮补充：只有指纹还不够。登出会 `reset()` 清空 Provider，但同一账号
  /// 再登录时指纹与上一轮完全一样，于是「static 守卫 + initState 只跑一次」
  /// 双重跳过首屏加载，音乐首页停留空白（需手动下拉刷新才恢复）。
  /// 因此把 Provider 的数据代次（`generation`，reset 时自增）一并纳入守卫。
  static String? _globalInitKey;
  static int _globalInitGeneration = -1;

  late final TabController _tabController;
  final ScrollController _artistScrollController = ScrollController();
  final _searchController = TextEditingController();
  final _homeScrollController = ScrollController();
  final _genreKey = GlobalKey(); // 音乐流派模块 GlobalKey，用于精确滚动
  Timer? _searchDebounce;

  /// 精选专辑缓存：首次计算后缓存，避免每次 build 重新 shuffle 导致内容跳变
  /// 下拉刷新时清除，重新抽样
  List<AudioAlbum>? _cachedFeaturedAlbums;
  int? _cachedAlbumsLength; // 记录缓存时的专辑数量，用于检测数据变化

  /// 上一帧是否存在分页失败，用于 SnackBar 上升沿去重（同一轮失败只弹一次）
  bool _lastLoadMoreFailed = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(
      length: 5,
      vsync: this,
      initialIndex: widget.initialTab.index,
    );
    _tabController.addListener(_onTabChanged);
    // 全局初始化按账号指纹执行（MainView 中两个实例共享 Provider，数据互通）
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final auth = ref.read(synologyAuthProvider);
      // 未登录（登出后重建视图）不加载，避免向已失效会话发请求
      if (!auth.isLoggedIn) return;
      final initKey = '${auth.serverUrl}|${auth.account}';
      final notifier = ref.read(synologyMusicProvider.notifier);
      // 指纹与数据代次都相同才算「已初始化」：reset() 后代次变化，即使账号
      // 指纹未变也要重新加载（登出→同账号再登录的场景）。
      if (_globalInitKey == initKey &&
          _globalInitGeneration == notifier.generation) {
        return;
      }
      _globalInitKey = initKey;
      _globalInitGeneration = notifier.generation;
      // 首屏仅预拉首页聚合依赖的专辑（精选）、歌单（我的歌单）与首页专用数据；
      // 歌曲/歌手全量列表不在首页展示，懒加载到对应 Tab，减少首屏并发请求。
      final initTabs = {SynologyMusicTab.albums, SynologyMusicTab.playlists};
      if (widget.initialTab != SynologyMusicTab.home) {
        initTabs.add(widget.initialTab);
      }
      for (final tab in initTabs) {
        notifier.loadTab(tab);
      }
      notifier.loadHomeData();
      // 恢复上次播放状态（PRD：退出 App 后续听，不自动播放）
      ref.read(synologyPlaybackProvider.notifier).restorePlayback();
    });
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _tabController.removeListener(_onTabChanged);
    _tabController.dispose();
    _searchController.dispose();
    _artistScrollController.dispose();
    // 首页 Tab 的 ListView 绑定此控制器（见 home_tab.dart），与 _artistScrollController
    // 一并释放，避免 ScrollController 泄漏。
    _homeScrollController.dispose();
    super.dispose();
  }

  void _onTabChanged() {
    if (!_tabController.indexIsChanging) return;
    final tab = SynologyMusicTab.values[_tabController.index];
    final notifier = ref.read(synologyMusicProvider.notifier);
    if (tab == SynologyMusicTab.home) {
      // 首页聚合依赖专辑/歌单与首页专用数据；歌曲/歌手全量不在首页展示，
      // 切回首页不重复预拉，由对应 Tab 切换时按需加载。
      notifier.loadTab(SynologyMusicTab.albums);
      notifier.loadTab(SynologyMusicTab.playlists);
      notifier.loadHomeData();
    } else {
      notifier.loadTab(tab);
    }
  }

  /// 搜索输入（300ms 防抖，与项目搜索页一致）
  void _onSearchChanged(String value) {
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 300), () {
      if (mounted) {
        ref.read(synologyMusicProvider.notifier).search(value);
      }
    });
  }

  /// 当前 Tab 的强制刷新（下拉刷新 / 错误重试 / 空态「刷新音乐库」共用同一逻辑）。
  ///
  /// 首页复用其他 Tab 数据，另有首页专用接口（loadHomeData）；provider 中
  /// `loadTab(home)` 为空操作（仅复位 isLoading），故首页需单独刷新首页数据
  /// （最近添加/艺术家/流派/锁定）并清除精选专辑缓存重新抽样。
  Future<void> _refreshCurrentTab() async {
    final tab = SynologyMusicTab.values[_tabController.index];
    final notifier = ref.read(synologyMusicProvider.notifier);
    if (tab == SynologyMusicTab.home) {
      // 首页还展示「我的歌单」与「精选专辑」两个来自 albums/playlists 的模块，
      // 只刷首页专用数据会让这两个模块停在旧快照（NAS 上新加的歌单/专辑
      // 下拉后依然不出现）。三个来源一并刷新，任一失败不影响其他模块。
      await Future.wait([
        notifier.loadHomeData(force: true),
        notifier.loadTab(SynologyMusicTab.albums, force: true),
        notifier.loadTab(SynologyMusicTab.playlists, force: true),
      ].map((f) => f.catchError((Object _) {})));
      // 下拉刷新时清除精选专辑缓存，重新随机抽样
      _cachedFeaturedAlbums = null;
    } else {
      await notifier.loadTab(tab, force: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final auth = ref.watch(synologyAuthProvider);

    return Scaffold(
      backgroundColor: scheme.surface,
      body: !auth.isLoggedIn
          ? _buildNotLoggedIn(scheme)
          : SafeArea(
              top: false,
              child: Column(
                children: [
                  // 渐变头部：顶栏 + 搜索框 + 分类 Tab（QQ音乐/酷狗风格）
                  _buildGradientHeader(scheme),
                  Expanded(
                    child: RefreshIndicator(
                      onRefresh: _refreshCurrentTab,
                      child: _buildTabContent(scheme),
                    ),
                  ),
                  // 底部迷你播放条（MainView 统一显示时隐藏）
                  if (widget.showMiniPlayer) const MiniPlayerBar(),
                ],
              ),
            ),
    );
  }

  // ============================
  // 渐变头部（品牌色 + 搜索 + Tab）
  // ============================

  Widget _buildGradientHeader(ColorScheme scheme) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final gradient = LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: isDark
          ? const [Color(0xFF16324F), Color(0xFF1E6FB8)]
          : const [accentBlue, Color(0xFF63B3F8)],
    );
    // 渐变上文字统一白色（深色模式同样适用）
    const onGradient = Colors.white;
    final switchable = ref.watch(switchableServersProvider);

    return Container(
      decoration: BoxDecoration(
        gradient: gradient,
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(24)),
      ),
      child: Column(
        children: [
          // 顶栏：返回 + 标题 + 退出
          // 沉浸式渐变头部：背景铺满状态栏，内容下移避让状态栏（刘海屏）
          Padding(
            padding: EdgeInsets.only(top: MediaQuery.paddingOf(context).top),
            child: SizedBox(
              height: kToolbarHeight,
              child: Row(
                children: [
                  // 返回按钮：独立路由可 pop；栈底时回首页
                  if (widget.showBackButton)
                    IconButton(
                      icon: const Icon(Icons.arrow_back, color: onGradient),
                      tooltip: '返回',
                      onPressed: () {
                        if (context.canPop()) {
                          context.pop();
                        } else {
                          context.go('/');
                        }
                      },
                    )
                  else
                    const SizedBox(width: _kSearchBarWidth),
                  const Expanded(
                    child: Row(
                      children: [
                        const Icon(Icons.library_music,
                            color: onGradient, size: 22),
                        SizedBox(width: kSpacingSm),
                        const Text(
                          '群晖音乐',
                          style: const TextStyle(
                            color: onGradient,
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (switchable.length >= 2)
                    IconButton(
                      icon: const Icon(Icons.swap_horiz, color: onGradient),
                      tooltip: '切换服务器',
                      onPressed: () => showServerSwitchSheet(context, ref),
                    ),
                  IconButton(
                    icon: const Icon(Icons.logout, color: onGradient),
                    tooltip: '退出群晖账号',
                    onPressed: () => _confirmLogout(scheme),
                  ),
                ],
              ),
            ),
          ),
          _buildSearchBar(scheme, onGradient),
          if (widget.showTabBar) _buildTabBar(scheme, onGradient),
        ],
      ),
    );
  }

  // ============================
  // 未登录态
  // ============================

  Widget _buildNotLoggedIn(ColorScheme scheme) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.library_music_outlined,
              size: 64, color: scheme.onSurfaceVariant),
          const SizedBox(height: kSpacingLg),
          Text(
            '尚未连接群晖 Audio Station',
            style:
                TextStyle(fontSize: _kFontSizeLarge, color: scheme.onSurface),
          ),
          const SizedBox(height: kSpacingSm),
          Text(
            '登录后可浏览和播放 NAS 上的音乐',
            style: TextStyle(
                fontSize: _kFontSizeBody, color: scheme.onSurfaceVariant),
          ),
          const SizedBox(height: kSpacingXl),
          ElevatedButton.icon(
            onPressed: () => context.go('/login'),
            icon: const Icon(Icons.login, size: 18),
            label: const Text('去登录'),
          ),
        ],
      ),
    );
  }

  // ============================
  // 搜索 / Tab
  // ============================

  Widget _buildSearchBar(ColorScheme scheme, Color onGradient) {
    final state = ref.watch(synologyMusicProvider);
    final auth = ref.watch(synologyAuthProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    // 渐变上的搜索框：浅色模式白底、深色模式深底
    final fieldColor =
        isDark ? const Color(0xFF1E2F45) : Colors.white.withValues(alpha: 0.95);
    final textColor = isDark ? Colors.white : const Color(0xFF1F2937);
    final hintColor =
        isDark ? Colors.white.withValues(alpha: 0.5) : const Color(0xFF7A8BA0);

    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 2, 8, 6),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _searchController,
              onChanged: _onSearchChanged,
              style: TextStyle(fontSize: _kFontSizeMedium, color: textColor),
              decoration: InputDecoration(
                hintText: '搜索歌曲 / 专辑 / 歌手',
                hintStyle:
                    TextStyle(fontSize: _kFontSizeMedium, color: hintColor),
                prefixIcon: Icon(Icons.search, size: 20, color: hintColor),
                suffixIcon: state.isSearching
                    ? IconButton(
                        icon: Icon(Icons.clear, size: 18, color: hintColor),
                        tooltip: '清空',
                        onPressed: () {
                          _searchController.clear();
                          ref
                              .read(synologyMusicProvider.notifier)
                              .clearSearch();
                        },
                      )
                    : null,
                filled: true,
                fillColor: fieldColor,
                isDense: true,
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(22),
                  borderSide: BorderSide.none,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(22),
                  borderSide: BorderSide.none,
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(22),
                  borderSide:
                      BorderSide(color: onGradient.withValues(alpha: 0.8)),
                ),
              ),
            ),
          ),
          // NAS 连接状态指示器（绿色=在线，灰色=离线）
          _buildConnectionIndicator(auth),
          // 头像入口（点击进入设置/个人中心）
          _buildAvatarEntry(onGradient),
        ],
      ),
    );
  }

  /// NAS 连接状态指示器
  Widget _buildConnectionIndicator(SynologyAuthState auth) {
    final scheme = Theme.of(context).colorScheme;
    final isOnline = auth.isLoggedIn;
    return Tooltip(
      message: isOnline ? 'NAS 已连接：${auth.account ?? ''}' : 'NAS 未连接',
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: kSpacingXs),
        child: Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: isOnline ? successColor(scheme.brightness) : scheme.onSurfaceVariant,
            shape: BoxShape.circle,
            boxShadow: isOnline
                ? [
                    BoxShadow(
                        color: successColor(scheme.brightness).withValues(alpha: 0.5),
                        blurRadius: 4)
                  ]
                : null,
          ),
        ),
      ),
    );
  }

  /// 头像入口（点击进入设置页，个人中心后续独立页面）
  Widget _buildAvatarEntry(Color onGradient) {
    return IconButton(
      icon: CircleAvatar(
        radius: 14,
        backgroundColor: onGradient.withValues(alpha: 0.2),
        child: Icon(Icons.person, size: 18, color: onGradient),
      ),
      tooltip: '个人中心',
      onPressed: () => context.go('/profile'),
    );
  }

  Widget _buildTabBar(ColorScheme scheme, Color onGradient) {
    return Container(
      height: 42,
      margin: const EdgeInsets.only(bottom: 2),
      child: TabBar(
        controller: _tabController,
        indicatorColor: onGradient,
        indicatorSize: TabBarIndicatorSize.label,
        indicatorWeight: 3,
        labelColor: onGradient,
        unselectedLabelColor: onGradient.withValues(alpha: 0.65),
        labelStyle: const TextStyle(
            fontSize: _kFontSizeMedium, fontWeight: FontWeight.w700),
        unselectedLabelStyle: const TextStyle(
            fontSize: _kFontSizeMedium, fontWeight: FontWeight.w500),
        tabs: [
          for (final tab in SynologyMusicTab.values) Tab(text: tab.label),
        ],
      ),
    );
  }

  // ============================
  // Tab 内容
  // ============================

  Widget _buildTabContent(ColorScheme scheme) {
    final state = ref.watch(synologyMusicProvider);

    // 搜索态优先展示搜索结果
    if (state.isSearching) {
      return _buildSearchResult(state, scheme);
    }

    if (state.isLoading && _isEmptyForTab(state)) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(),
            const SizedBox(height: 16),
            Text(
              '正在加载音乐库...',
              style: TextStyle(color: scheme.onSurfaceVariant),
            ),
          ],
        ),
      );
    }
    if (state.error != null && _isEmptyForTab(state)) {
      return _buildError(state.error!, scheme);
    }

    _notifyLoadMoreFailed(state);

    switch (SynologyMusicTab.values[_tabController.index]) {
      case SynologyMusicTab.home:
        return _buildHomeTab(state, scheme);
      case SynologyMusicTab.songs:
        return _buildSongList(state.songs, scheme);
      case SynologyMusicTab.albums:
        return _buildAlbumGrid(state.albums, scheme);
      case SynologyMusicTab.artists:
        return _buildArtistList(state.artists, scheme);
      case SynologyMusicTab.playlists:
        return _buildPlaylistList(state.playlists, scheme);
    }
  }

  /// 分页失败边沿检测：由正常态变为失败态时弹一次 SnackBar；
  /// 重试成功复位后再次失败可再次提示。与底部重试槽位配套。
  void _notifyLoadMoreFailed(SynologyMusicState state) {
    final failed = state.loadMoreFailedSongs ||
        state.loadMoreFailedAlbums ||
        state.loadMoreFailedArtists;
    if (failed && !_lastLoadMoreFailed) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('加载更多失败，可点击底部重试')),
        );
      });
    }
    _lastLoadMoreFailed = failed;
  }

  bool _isEmptyForTab(SynologyMusicState state) {
    switch (SynologyMusicTab.values[_tabController.index]) {
      case SynologyMusicTab.home:
        // batch123-F1 首页是否空与 home_tab 全空占位同条件（历史"永不为空"
        // 硬编码会让加载失败错误永不展示）；首次全空时显示 loading，
        // 全空失败时显示错误卡，已有部分数据时不误闪 loading
        return state.recentAlbums.isEmpty &&
            state.topArtists.isEmpty &&
            state.genres.isEmpty &&
            state.playlists.isEmpty &&
            state.albums.isEmpty &&
            state.songs.isEmpty &&
            state.pins.isEmpty;
      case SynologyMusicTab.songs:
        return state.songs.isEmpty;
      case SynologyMusicTab.albums:
        return state.albums.isEmpty;
      case SynologyMusicTab.artists:
        return state.artists.isEmpty;
      case SynologyMusicTab.playlists:
        return state.playlists.isEmpty;
    }
  }

  // ============================
  // 首页 Tab（QQ音乐/酷狗风格：快捷入口 + 横向滚动推荐）
  // ============================

  /// 首页模块标题行：标题 + 可选「更多」入口。
  Widget _buildHomeSectionHeader(
      String title, SynologyMusicTab? targetTab, ColorScheme scheme) {
    return Padding(
      padding:
          const EdgeInsets.symmetric(horizontal: _kListItemHorizontalPadding),
      child: Row(
        children: [
          Text(title,
              style: TextStyle(
                  fontSize: _kSectionTitleFontSize,
                  fontWeight: _kSectionTitleFontWeight,
                  color: scheme.onSurface)),
          const Spacer(),
          // targetTab 为 null 时隐藏"更多"按钮（如我的锁定/音乐流派，无对应完整列表页）
          if (targetTab != null)
            TextButton(
              onPressed: () => _switchTab(targetTab),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                Text('更多',
                    style: TextStyle(
                        color: scheme.onSurfaceVariant,
                        fontSize: _kMoreButtonFontSize)),
                Icon(Icons.chevron_right,
                    size: _kMoreButtonIconSize, color: scheme.onSurfaceVariant),
              ]),
            ),
        ],
      ),
    );
  }

  /// 切换分类 Tab（首页各模块「更多」入口与快捷入口共用）。
  void _switchTab(SynologyMusicTab tab) {
    _tabController.animateTo(tab.index);
  }

  /// Random100：从已加载歌曲中随机抽取 100 首播放（PRD 系统内置随机歌单）
  ///
  /// 歌曲列表为分页加载（单页 200，滚动触底追加），随机池 = 当前已加载歌曲；
  /// 滚动加载更多后随机范围随之扩大；已加载歌曲少于 100 首时全部播放。
  /// 全库（≈1.7 万首）一次性拉全再随机需数十次串行请求、开销过大，故采用
  /// 已加载样本语义。
  ///
  /// 首页冷启动不预拉歌曲（首屏懒加载），首次点 Random100 时歌曲池为空，
  /// 原实现直接提示「暂无可播放的歌曲」——库里有上万首却播不了。
  /// 这里在池子为空时先补拉歌曲首屏，再抽样。
  Future<void> _shufflePlay() async {
    final notifier = ref.read(synologyMusicProvider.notifier);
    var songs = ref.read(synologyMusicProvider).songs;
    if (songs.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('正在加载歌曲…')),
      );
      try {
        await notifier.loadTab(SynologyMusicTab.songs);
      } finally {
        // 加载提示是过程反馈，成功/失败都不应继续排队占位
        if (mounted) {
          ScaffoldMessenger.of(context).hideCurrentSnackBar();
        }
      }
      if (!mounted) return;
      songs = ref.read(synologyMusicProvider).songs;
    }
    if (songs.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('暂无可播放的歌曲')),
      );
      return;
    }
    final shuffled = [...songs]..shuffle();
    final random100 = shuffled.take(100).toList();
    ref.read(synologyPlaybackProvider.notifier).playQueue(random100, 0);
  }

  // ============================
  // 弹层：专辑 / 歌手 / 歌单 歌曲
  // ============================

  String? _albumCoverUrl(AudioAlbum album) {
    // 与 API 层预计算/AlbumCover 一致：取 album_artist（见 AudioAlbum.coverArtistName），
    // 保证同一专辑封面 URL 全局唯一，避免缓存分裂/404。
    return ref.read(synologyAuthProvider.notifier).api.getAlbumCoverUrl(
          albumName: album.name,
          albumArtistName: album.coverArtistName,
        );
  }

  // ============================
  // 退出登录
  // ============================
}
