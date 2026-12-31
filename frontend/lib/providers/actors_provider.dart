// 演员列表状态管理：加载、搜索、筛选、关注、分页
// - 从 Emby 服务器拉取全量演员，缓存仅用于本会话内的 MemoryCache 加速
// - 搜索防抖（Timer 模式）
// - 关注状态从 Emby FavoritePeople API 拉取
// - 三 Tab（全部/已关注/未关注）共享同一数据源，仅视图过滤

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/models.dart';
import '../services/embytok_service.dart';
import '../utils/logger.dart';
import 'auth_provider.dart';
import 'cache_providers.dart';
import 'embytok_service_provider.dart';
import 'local_mode_provider.dart';

// ============================================================
// 状态
// ============================================================

class ActorsState {

  const ActorsState({
    this.actors = const [],
    this.loading = false,
    this.isLoadingMore = false,
    this.error,
    this.favoritedIds = const {},
    this.selectedPersonType,
    this.searchQuery = '',
    this.searchResults = const [],
    this.isSearching = false,
    this.total = 0,
    this.hasLoaded = false,
  });
  final List<Person> actors;
  final bool loading;
  final bool isLoadingMore;
  final String? error;
  final Set<String> favoritedIds;
  final String? selectedPersonType;
  final String searchQuery;
  final List<Person> searchResults;
  final bool isSearching;
  final int total;
  final bool hasLoaded;

  ActorsState copyWith({
    List<Person>? actors,
    bool? loading,
    bool? isLoadingMore,
    String? error,
    Set<String>? favoritedIds,
    String? selectedPersonType,
    String? searchQuery,
    List<Person>? searchResults,
    bool? isSearching,
    int? total,
    bool? hasLoaded,
    bool clearError = false,
    bool clearSelectedType = false,
  }) {
    return ActorsState(
      actors: actors ?? this.actors,
      loading: loading ?? this.loading,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      error: clearError ? null : (error ?? this.error),
      favoritedIds: favoritedIds ?? this.favoritedIds,
      selectedPersonType: clearSelectedType
          ? null
          : (selectedPersonType ?? this.selectedPersonType),
      searchQuery: searchQuery ?? this.searchQuery,
      searchResults: searchResults ?? this.searchResults,
      isSearching: isSearching ?? this.isSearching,
      total: total ?? this.total,
      hasLoaded: hasLoaded ?? this.hasLoaded,
    );
  }
}

// ============================================================
// Notifier
// ============================================================

class ActorsNotifier extends StateNotifier<ActorsState> {

  ActorsNotifier(this._ref) : super(const ActorsState()) {
    _service = _ref.read(embytokServiceProvider);
  }
  final Ref _ref;
  late final EmbytokService _service;
  Timer? _debounceTimer;

  static const int _pageSize = 50;
  static const int _maxPeoplePages = 20;

  bool _isLoadingFavorites = false;

  /// batch36-F2 加载中收到强制重载（如切换类型筛选）时置位，
  /// 当前请求结束后在 finally 中自动补执行，避免被 loading 守卫吞掉。
  bool _pendingForceReload = false;

  // ---- 加载演员列表 ----

  /// 加载演员列表（始终从 Emby 服务器获取最新数据）
  Future<void> loadActors({bool forceRefresh = false}) async {
    if (state.loading) {
      // batch36-F2 加载中触发的强制重载不再被守卫吞掉：标记待重载，
      // 当前请求结束（成功或失败）后由 finally 自动补一次
      if (forceRefresh) _pendingForceReload = true;
      return;
    }
    if (state.hasLoaded && !forceRefresh) return;

    // 本地模式：不调 Emby API
    if (_ref.read(localModeProvider)) {
      state = state.copyWith(loading: false, hasLoaded: true, actors: const [], total: 0);
      return;
    }

    state = state.copyWith(loading: true, error: null);

    try {
      final auth = _ref.read(authProvider);
      final allActors = await _fetchAllFromServer(auth);

      state = state.copyWith(
        actors: allActors,
        total: allActors.length,
        loading: false,
        hasLoaded: true,
      );

      _loadFavoritesInBackground();
    } catch (e) {
      AppLogger.error('加载演员列表失败', error: e);
      state = state.copyWith(
        loading: false,
        error: state.hasLoaded ? null : '加载演员失败',
      );
    } finally {
      // batch36-F2 补跑待重载请求（放 finally 保证异常路径也执行）
      if (_pendingForceReload) {
        _pendingForceReload = false;
        loadActors(forceRefresh: true);
      }
    }
  }

  /// 后台异步加载关注状态（不阻塞 UI，仅更新 favoritedIds）
  Future<void> _loadFavoritesInBackground() async {
    if (_isLoadingFavorites) return;
    _isLoadingFavorites = true;
    try {
      await _loadFavorites();
    } finally {
      _isLoadingFavorites = false;
    }
  }

  /// 加载关注列表（仅调用一次，结果存入 favoritedIds）
  ///
  /// 优先从本地缓存读取，立即显示上次关注状态；
  /// 然后后台从服务器更新，保证数据最新。
  /// toggleFavorite 后会失效缓存，保证数据一致性。
  Future<void> _loadFavorites() async {
    // 1. 先从本地缓存读取，立即显示上次关注状态
    try {
      final prefs = await SharedPreferences.getInstance();
      final cachedIds = prefs.getStringList('embytok_favorite_people_ids');
      if (cachedIds != null && cachedIds.isNotEmpty) {
        state = state.copyWith(favoritedIds: cachedIds.toSet());
        AppLogger.debug('从本地缓存加载关注列表', data: {'count': cachedIds.length});
      }
    } catch (_) {
      // 本地缓存读取失败不影响主流程
    }

    // 2. 后台从服务器更新关注列表（分页拉全量，避免超过单页 50 条截断）
    try {
      final auth = _ref.read(authProvider);
      final serverUrl = auth.embyServerUrl;
      final token = auth.token;
      final userId = auth.user?.id;
      if (serverUrl == null || token == null) return;
      final cachedRepo = _ref.read(cachedMediaRepositoryProvider);
      final allIds = <String>{};
      var offset = 0;
      // 页数兜底：服务端重复满页或 totalCount 异常时避免无限循环
      for (var page = 0; page < _maxPeoplePages; page++) {
        final result = await cachedRepo.getFavoritePeople(
          limit: 200,
          offset: offset,
          serverUrl: serverUrl,
          token: token,
          userId: userId,
        );
        allIds.addAll(
          result.items.map((e) => e.id).whereType<String>(),
        );
        if (result.items.length < 200) break;
        offset += 200;
      }
      // 无条件更新：服务器返回空集（用户已取消全部关注）同样是合法状态，
      // 此前的 isNotEmpty 守卫会让「全部取消」后本地缓存残留旧关注，
      // 重新进入页面时 UI 仍显示已关注。
      state = state.copyWith(favoritedIds: allIds);
      // 保存到本地缓存（空集也保存，保证与服务器一致）
      try {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setStringList(
            'embytok_favorite_people_ids', allIds.toList());
      } catch (_) {
        // 本地缓存保存失败不影响主流程
      }
    } catch (e) {
      AppLogger.error('加载关注列表失败', error: e);
    }
  }

  /// 一次性从服务器分页拉取全部演员
  Future<List<Person>> _fetchAllFromServer(AuthState authState) async {
    final serverUrl = authState.embyServerUrl;
    final token = authState.token;
    if (serverUrl == null || token == null) return [];
    final all = <Person>[];
    int startIndex = 0;
    // 页数兜底：服务端重复满页或 totalCount 异常时避免无限循环
    for (var page = 0; page < _maxPeoplePages; page++) {
      final resp = await _service.getPeople(
        limit: _pageSize,
        startIndex: startIndex,
        personTypes: _personTypesParam(),
        serverUrl: serverUrl,
        token: token,
      );
      all.addAll(resp.items);
      if (resp.items.length < _pageSize) break;
      startIndex += _pageSize;
    }
    return all;
  }

  List<String>? _personTypesParam() {
    final t = state.selectedPersonType;
    return (t != null && t.isNotEmpty) ? [t] : null;
  }

  // ---- 搜索 ----

  /// 搜索演员（300ms 防抖）
  ///
  /// 通过缓存仓库获取搜索结果（30s TTL），
  /// 相同搜索词短时间内不重复请求。
  void searchActors(String query) {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 300), () async {
      final q = query.trim();
      if (q.isEmpty) {
        state = state.copyWith(
          searchQuery: '',
          searchResults: [],
          isSearching: false,
        );
        return;
      }
      state = state.copyWith(searchQuery: q, isSearching: true);
      try {
        final auth = _ref.read(authProvider);
        final serverUrl = auth.embyServerUrl;
        final token = auth.token;
        if (serverUrl == null || token == null) {
          state = state.copyWith(isSearching: false);
          return;
        }
        final cachedRepo = _ref.read(cachedMediaRepositoryProvider);
        final resp = await cachedRepo.getPeople(
          limit: 50,
          startIndex: 0,
          personTypes: _personTypesParam(),
          searchTerm: q,
          serverUrl: serverUrl,
          token: token,
        );
        // batch36-F1 搜索竞态：响应只属于本次搜索词 q，用户已输入新词时
        // 丢弃过期结果，避免旧词响应晚到覆盖新词搜索结果
        if (state.searchQuery != q) return;
        state = state.copyWith(searchResults: resp.items, isSearching: false);
      } catch (e) {
        // batch36-F1 过期请求的失败也不应重置新请求的搜索状态
        if (state.searchQuery != q) return;
        AppLogger.error('搜索演员失败', error: e);
        state = state.copyWith(isSearching: false);
      }
    });
  }

  void clearSearch() {
    _debounceTimer?.cancel();
    state = state.copyWith(
      searchQuery: '',
      searchResults: [],
      isSearching: false,
    );
  }

  // ---- 筛选 ----

  void setSelectedType(String? type) {
    state = state.copyWith(
      selectedPersonType: type,
      hasLoaded: false, // 触发重新加载
    );
    loadActors(forceRefresh: true);
  }

  // ---- 关注/取消关注 ----

  Future<void> toggleFavorite(Person actor) async {
    final actorId = actor.id;
    if (actorId == null) return; // 无 ID 的演员无法操作关注状态
    final isFav = state.favoritedIds.contains(actorId);
    final oldIds = Set<String>.from(state.favoritedIds);
    final newIds = Set<String>.from(oldIds);
    if (isFav) {
      newIds.remove(actorId);
    } else {
      newIds.add(actorId);
    }
    // 乐观更新
    state = state.copyWith(favoritedIds: newIds);

    try {
      final auth = _ref.read(authProvider);
      final serverUrl = auth.embyServerUrl;
      final token = auth.token;
      final userId = auth.user?.id;
      if (serverUrl == null || token == null) {
        state = state.copyWith(favoritedIds: oldIds);
        return;
      }
      await _service.toggleFavorite(
        itemId: actorId,
        isFavorite: !isFav,
        serverUrl: serverUrl,
        token: token,
        userId: userId,
      );
      // 失效收藏缓存：invalidateFavorites 现在统一失效影片+合集+人物三类，
      // 确保下次进入收藏页/演员页时拉取最新数据
      try {
        final cacheController = _ref.read(cacheControllerProvider);
        cacheController.invalidateFavorites(serverUrl, token, userId);
      } catch (_) {
    // 存储操作失败不影响主流程，静默处理
  }
    } catch (e) {
      AppLogger.error('切换关注状态失败', error: e);
      // 失败回滚：恢复乐观更新前的状态
      state = state.copyWith(favoritedIds: oldIds);
    }
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    super.dispose();
  }
}

// ============================================================
// Provider
// ============================================================

final actorsProvider =
    StateNotifierProvider<ActorsNotifier, ActorsState>((ref) {
  return ActorsNotifier(ref);
});
