// 视频列表 Notifier：响应媒体库切换和浏览模式变化自动加载视频
//
// 拆分说明：
// - 状态模型在 [video_list_state.dart] 中定义
// - 全局播放列表在 [playback_list_provider.dart] 中定义（完全独立）
// - 本文件专注于视频列表加载/分页/搜索等核心业务逻辑
//
// 内存管理：
// - [_searchDebounceTimer] 在 [dispose] 中显式 cancel，防止 StateNotifier 销毁后 Timer 继续运行
//   Timer 闭包持有 `_ref`（ProviderContainer 引用），若不 cancel 会导致整个依赖链无法释放

import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/models.dart';
import '../repositories/media_repository.dart';
import '../utils/app_preferences.dart' show FeedType, ViewMode;
import '../utils/logger.dart';
import 'app_preferences_providers.dart';
import 'auth_provider.dart';
import 'cache_providers.dart';
import 'library_provider.dart';
import 'video_list_state.dart';
import 'video_playback_controller.dart';

class _SWRLatestResult {
  const _SWRLatestResult({
    required this.cachedItems,
    required this.cachedTotal,
    required this.freshFuture,
  });
  final List<MediaItem>? cachedItems;
  final int cachedTotal;
  final Future<_SWRLatestFreshResult> freshFuture;
  bool get hasCache => cachedItems != null;
}
class _SWRLatestFreshResult {
  const _SWRLatestFreshResult({
    required this.items,
    required this.total,
    required this.allFailed,
    required this.failedResults,
  });
  final List<MediaItem> items;
  final int total;
  final bool allFailed;

  /// 本次并行加载中失败的媒体库结果（成功库为空列表）。
  /// 用于部分失败时把失败库/错误带到日志或非阻塞提示，避免落空态时看不到原因。
  final List<_LibLoadResult> failedResults;
}
class _LibLoadResult {
  const _LibLoadResult.success(this.libId, this.items, this.total)
      : error = null;
  const _LibLoadResult.failure(this.libId, this.error)
      : items = null,
        total = null;
  final String libId;
  final List<MediaItem>? items;
  final int? total;
  final Object? error;
  bool get isSuccess => error == null;
}
class _ParallelLoadResult {
  const _ParallelLoadResult({
    required this.items,
    required this.total,
    required this.allFailed,
    required this.perLibraryResults,
  });
  final List<MediaItem> items;
  final int total;
  final bool allFailed;
  final List<_LibLoadResult> perLibraryResults;
}
final videoListProvider =
    StateNotifierProvider<VideoListNotifier, VideoListState>((ref) {
  return VideoListNotifier(ref);
});


/// 网格视图搜索关键词 Provider
final gridSearchQueryProvider = StateProvider<String>((ref) {
  return '';
});

class VideoListNotifier extends StateNotifier<VideoListState> {
  VideoListNotifier(this._ref, {MediaRepository? repo})
      : _repo = repo ?? _ref.read(cachedMediaRepositoryProvider),
        super(const VideoListState()) {
    // 监听 selectedLibraryIdsProvider 变化：媒体库切换时自动刷新视频列表
    _libraryIdsSubscription = _ref.listen<List<String>>(
      selectedLibraryIdsProvider,
      (previous, next) {
        final prevStr = previous?.join(',') ?? '';
        final nextStr = next.join(',');
        if (next.isNotEmpty && nextStr != prevStr) {
          AppLogger.debug('媒体库变化：[$prevStr] -> [$nextStr]，刷新视频列表');
          // ★ 清除上一个媒体库的 playingItem（PR #61 修复）
          // 原因：换媒体库后旧视频不应再被 _ensurePlayingItemFirst 强制插入到新列表
          // 之前 _ensurePlayingItemFirst 读到旧 playbackStateProvider，
          // 在新 lib 数据中找不到就插入到 [0]，导致 feed 显示旧视频、grid 标"播放中"
          _ref.read(playbackStateProvider.notifier).clear();
          refresh();
        }
      },
    );
    // 监听 feedTypeProvider 变化：浏览模式切换时自动刷新
    _feedTypeSubscription = _ref.listen<FeedType>(
      feedTypeProvider,
      (previous, next) {
        if (next != previous) {
          AppLogger.debug(
              '浏览模式变化：${previous?.zhLabel} -> ${next.zhLabel}，刷新视频列表');
          refresh();
        }
      },
    );
    // 监听 feedExcludePlayedProvider 变化：排除已观看切换时自动刷新
    _excludePlayedSubscription = _ref.listen<bool>(
      feedExcludePlayedProvider,
      (previous, next) {
        if (next != previous) {
          AppLogger.debug('视频流排除已观看变化：$previous -> $next，强制刷新视频列表');
          // 修复：排除已观看变化时强制刷新，清除缓存
          // 否则显示的还是旧缓存数据，排除开关无作用
          refresh(forceRefresh: true);
        }
      },
    );
    // 监听顶栏媒体库临时筛选变化：切换顶栏标签时自动刷新
    _topBarFilterSubscription = _ref.listen<String?>(
      topBarLibraryFilterProvider,
      (previous, next) {
        if (next != previous) {
          AppLogger.debug('顶栏媒体库筛选变化：$previous -> $next，刷新视频列表');
          _ref.read(playbackStateProvider.notifier).clear();
          refresh(forceRefresh: true);
        }
      },
    );
    // 监听 gridSearchQueryProvider 变化：网格搜索只影响 gridItems，不影响 feed 的 items
    // 设计原则：feed 和 grid 数据隔离。搜索是 grid 的本地行为，feed 始终是未过滤的视频流。
    _searchQuerySubscription = _ref.listen<String>(
      gridSearchQueryProvider,
      (previous, next) {
        final viewMode = _ref.read(viewModeProvider);
        // 搜索适用于所有 feedType 的网格视图，不限 latest
        if (viewMode == ViewMode.grid && next != previous) {
          _searchDebounceTimer?.cancel();
          _searchDebounceTimer = Timer(const Duration(milliseconds: 300), () {
            final currentFeedType = _ref.read(feedTypeProvider);
            AppLogger.debug(
                '网格搜索变化："$previous" -> "$next"，feedType=$currentFeedType，只刷新网格');
            _refreshGridOnly(next);
          });
        }
      },
    );
    // 监听 viewModeProvider 变化：处理视图切换时的视频播放/暂停
    // 核心原则：视频流(feed)的 items 是主数据源，网格只是入口和定位目标
    // 切回 feed 时，feed 的 items 保持不变（不 refresh），无需重置
    _viewModeSubscription =
        _ref.listen<ViewMode>(viewModeProvider, (previous, next) {
      if (next == ViewMode.feed && previous == ViewMode.grid) {
        // 切回 feed：feed 的 items 不变，无需操作
        AppLogger.debug('切回 feed 模式：保留 feed 数据', data: {
          'itemsCount': state.items.length,
        });
      }
    });
  }
  final Ref _ref;
  final MediaRepository _repo;
  Timer? _searchDebounceTimer;

  // 多库分页时，记录每个库已加载的 item 数量（即下一次请求的 offset）
  // refresh 时清空，loadMore 时各库独立递增，避免多库共用全局 offset 导致的分页错误
  final Map<String, int> _libraryLoadedCounts = <String, int>{};

  // 请求取消：refresh 前取消上一次未完成的 refresh 请求，防止旧数据覆盖新状态
  CancelToken? _refreshCancelToken;

  // refresh 代数计数器：即使 CancelToken 无法取消已在途中的请求（如网络已返回但
  // 尚未解析），也能通过代数对比在 setState 前放弃陈旧结果
  int _refreshGeneration = 0;

  ProviderSubscription<List<String>>? _libraryIdsSubscription;
  ProviderSubscription<FeedType>? _feedTypeSubscription;
  ProviderSubscription<bool>? _excludePlayedSubscription;
  ProviderSubscription<String?>? _topBarFilterSubscription;
  ProviderSubscription<String>? _searchQuerySubscription;
  ProviderSubscription<ViewMode>? _viewModeSubscription;

  // 读取认证信息
  AuthState get _auth => _ref.read(authProvider);

  // 仅刷新网格数据（搜索变化时调用）
  // 设计原则：feed 的 items 永远不依赖 gridSearchQueryProvider
  // - 搜索只影响网格的 gridItems
  // - 切回 feed 时不重置 feed 数据

  /// 多库并行加载 + 合并去重（内部辅助方法）
  ///
  /// 对 [libIds] 中的每个库调用 [loader] 发起请求，全部并行执行。
  /// 返回合并后的去重结果及各库独立的加载结果。
  /// 部分失败不影响整体（失败的库会被标记并跳过），全部失败时 allFailed = true。
  ///
  /// [onEachResult] 可选回调：每个库加载完成后调用（无论成功失败），
  /// 用于更新 _libraryLoadedCounts 等副作用，不参与合并逻辑。

  /// SWR 模式加载最新视频（FeedType.latest 多库混合）
  ///
  /// 先从缓存读取并立即展示（加速首屏），然后发起网络请求获取最新数据。
  /// 始终以网络返回的最新数据为准，缓存仅做加速。

  // 根据当前 feedType 刷新视频列表
  // latest: 走 getLibraryItems 分页（支持多库混合）
  // random: 拉 80 条打乱，不分页（支持多库混合）
  // favorites: 拉 getFavoriteMovies 纯列表，不分页
  // resume: 拉 getResumeItems 续播列表，不分页
  //
  // [forceRefresh] 为 true 时，先清除相关缓存再请求，确保获取最新数据
  Future<void> refresh({bool forceRefresh = false}) async {
    // 取消上一次未完成的刷新请求，防止旧数据覆盖新状态
    _refreshCancelToken?.cancel();
    _refreshCancelToken = CancelToken();
    final gen = ++_refreshGeneration;

    final currentFeedType = _ref.read(feedTypeProvider);
    // 顶栏临时筛选优先，其次设置里的选中列表
    final topBarFilter = _ref.read(topBarLibraryFilterProvider);
    final selectedIds = topBarFilter != null && topBarFilter.isNotEmpty
        ? [topBarFilter]
        : _ref.read(selectedLibraryIdsProvider);

    state = VideoListState(
      items: const <MediaItem>[],
      gridItems: const <MediaItem>[],
      gridStartIndex: 0,
      isLoading: true,
      hasMore: true,
      error: null,
      offset: 0,
      limit: state.limit,
      totalCount: 0,
      feedType: currentFeedType,
      sortBy: state.sortBy,
      sortOrder: state.sortOrder,
      searchTerm: state.searchTerm,
    );

    final auth = _auth;
    final serverUrl = auth.embyServerUrl;
    final token = auth.token;
    final userId = auth.user?.id;
    if (!auth.isAuthenticated || serverUrl == null || token == null) {
      state = state.copyWith(
        isLoading: false,
        error: AppError.notAuthenticated(),
      );
      return;
    }

    try {
      AppLogger.info('刷新视频列表', data: {
        'feedType': currentFeedType.toStorageString(),
        'libraryIds': selectedIds.join(','),
        'forceRefresh': forceRefresh,
      });

      // 强制刷新：通过 CacheController 清除缓存，确保从服务器获取最新数据
      if (forceRefresh) {
        _ref.read(cacheControllerProvider).invalidateAll();
      }

      final List<MediaItem> loadedItems;
      final bool canPaginate;
      int loadedTotal = 0; // 媒体库总视频数（用于分页显示）
      // switch 结束后的最终落态会无条件重建 VideoListState（error 默认 null），
      // 各分支收集到的错误先记到这里，避免被末尾重置清掉。
      AppError? refreshError;

      switch (currentFeedType) {
        case FeedType.latest:
          final libIds = selectedIds;
          if (libIds.isEmpty) {
            state = state.copyWith(isLoading: false, hasMore: false);
            return;
          }
          _libraryLoadedCounts.clear();

          final swr = _loadLatestSWR(
            libIds: libIds,
            serverUrl: serverUrl,
            token: token,
            userId: userId,
            limit: state.limit,
            sortBy: state.sortBy,
            sortOrder: state.sortOrder,
            excludePlayed: _ref.read(feedExcludePlayedProvider),
            searchTerm: state.searchTerm.isEmpty ? null : state.searchTerm,
            cancelToken: _refreshCancelToken,
          );

          // 有缓存：立即展示缓存数据，仍显示 loading 指示
          if (swr.hasCache) {
            state = state.copyWith(
              items: swr.cachedItems!,
              gridItems: swr.cachedItems!,
              isLoading: true,
              hasMore: swr.cachedTotal > swr.cachedItems!.length,
              totalCount: swr.cachedTotal,
              error: null,
            );
          }

          // 等待最新数据
          try {
            final fresh = await swr.freshFuture;
            if (_refreshGeneration != gen) return; // 更新的 refresh 已启动，放弃本次结果
            if (fresh.allFailed) {
              if (swr.hasCache) {
                state = state.copyWith(isLoading: false);
                refreshError = null;
              } else {
                final err = AppError.network(
                    message: '所有媒体库均加载失败，请检查网络连接');
                state = state.copyWith(isLoading: false, error: err);
                refreshError = err;
              }
            } else {
              final partialError = _aggregateLibraryLoadError(fresh.failedResults);
              refreshError = partialError;
              if (fresh.items.isEmpty && partialError != null) {
                // 所选库均未成功返回内容：把失败原因带入错误态，避免直接落空态看不到原因
                state = state.copyWith(
                  items: const [],
                  gridItems: const [],
                  isLoading: false,
                  hasMore: false,
                  totalCount: 0,
                  error: partialError,
                );
              } else {
                state = state.copyWith(
                  items: fresh.items,
                  gridItems: fresh.items,
                  isLoading: false,
                  hasMore: fresh.total > fresh.items.length,
                  totalCount: fresh.total,
                  // 部分失败时保留聚合错误，供非阻塞 SnackBar 提示；全部成功则清除
                  error: partialError,
                );
              }
            }
          } catch (e) {
            if (swr.hasCache) {
              state = state.copyWith(isLoading: false);
            } else {
              state = state.copyWith(
                isLoading: false,
                error: AppError.network(message: e.toString()),
              );
            }
          }
          loadedItems = state.items;
          loadedTotal = state.totalCount;
          canPaginate = true;
          break;

        case FeedType.random:
          final libIds = selectedIds;
          if (libIds.isEmpty) {
            state = state.copyWith(isLoading: false, hasMore: false);
            return;
          }
          // 多库混合：并行加载，每库约 80/n 条，汇总后洗牌
          final perLibLimit = (80 / libIds.length).ceil();
          final randomResult = await _parallelLoadLibraries(
            libIds,
            (libId) => _repo.getLibraryItems(
              MediaQueryParams(
                libraryId: libId,
                limit: perLibLimit,
                offset: 0,
                excludePlayed: _ref.read(feedExcludePlayedProvider),
              ),
              serverUrl: serverUrl,
              token: token,
              userId: userId,
              cancelToken: _refreshCancelToken,
            ),
          );
          if (_refreshGeneration != gen) return;
          final shuffled = List<MediaItem>.from(randomResult.items);
          shuffled.shuffle();
          loadedItems = shuffled;
          loadedTotal = shuffled.length;
          canPaginate = false;

        case FeedType.favorites:
          if (_refreshGeneration != gen) return;
          final includeTypes = _ref.read(favoriteIncludeTypesProvider).toList();
          final excludePlayed = _ref.read(feedExcludePlayedProvider);

          // 收集所有视频
          final allItems = <MediaItem>[];
          final seenIds = <String>{};

          // 1. 处理影片和剧集：直接显示收藏的影片/剧集
          final directTypes = includeTypes
              .where((t) => t == 'Movie' || t == 'Episode')
              .toList();
          if (directTypes.isNotEmpty) {
            final directResult = await _repo.getFavoriteMovies(
              serverUrl: serverUrl,
              token: token,
              userId: userId,
              cancelToken: _refreshCancelToken,
              includeTypes: directTypes,
              excludePlayed: false, // 影片和剧集不过滤已观看
            );
            if (_refreshGeneration != gen) return;
            for (final item in directResult.items) {
              if (!seenIds.contains(item.id)) {
                seenIds.add(item.id);
                allItems.add(item);
              }
            }
          }

          // 2. 处理合集：显示所有收藏合集里的视频
          if (includeTypes.contains('BoxSet')) {
            final boxSetsResult = await _repo.getFavoriteMovies(
              serverUrl: serverUrl,
              token: token,
              userId: userId,
              cancelToken: _refreshCancelToken,
              includeTypes: ['BoxSet'],
              excludePlayed: false,
            );
            if (_refreshGeneration != gen) return;
            // 获取每个合集里的视频
            for (final boxSet in boxSetsResult.items.take(10)) {
              // 限制最多10个合集
              try {
                final boxSetItems = await _repo.getBoxSetItems(
                  boxSet.id,
                  limit: 50,
                  excludePlayed: excludePlayed,
                  serverUrl: serverUrl,
                  token: token,
                );
                if (_refreshGeneration != gen) return;
                for (final item in boxSetItems.items) {
                  if (!seenIds.contains(item.id)) {
                    seenIds.add(item.id);
                    allItems.add(item);
                  }
                }
              } catch (e) {
                // 忽略单个合集的错误
              }
            }
          }

          // 3. 处理演员：显示所有收藏演员的视频
          if (includeTypes.contains('Person')) {
            final peopleResult = await _repo.getFavoriteMovies(
              serverUrl: serverUrl,
              token: token,
              userId: userId,
              cancelToken: _refreshCancelToken,
              includeTypes: ['Person'],
              excludePlayed: false,
            );
            if (_refreshGeneration != gen) return;
            // 获取每个演员出演的视频
            for (final person in peopleResult.items.take(10)) {
              // 限制最多10个演员
              try {
                final personItems = await _repo.getPersonItems(
                  person.id,
                  limit: 50,
                  serverUrl: serverUrl,
                  token: token,
                );
                if (_refreshGeneration != gen) return;
                for (final item in personItems.items) {
                  if (!seenIds.contains(item.id)) {
                    seenIds.add(item.id);
                    allItems.add(item);
                  }
                }
              } catch (e) {
                // 忽略单个演员的错误
              }
            }
          }

          loadedItems = allItems;
          loadedTotal = allItems.length;
          canPaginate = false;

        case FeedType.resume:
          if (_refreshGeneration != gen) return;
          final resp = await _repo.getResumeItems(
            limit: 50,
            offset: 0,
            serverUrl: serverUrl,
            token: token,
            cancelToken: _refreshCancelToken,
          );
          if (_refreshGeneration != gen) return;
          loadedItems = resp.items;
          loadedTotal = resp.items.length;
          canPaginate = false;
        // 注：FeedType.recommend 已从枚举移除（PR #57）。
        // 推荐现在走独立路由 /recommend + 独立 recommend_provider。
        // 不再与 feed 共享 video_list_provider 数据，避免污染视频流。
      }

      // ★ 关键：保留当前在播视频到 loadedItems 首位
      // 解决"浏览模式切换"时与视频流的冲突：
      //   - 用户在 video-X 播到 30s → 切换浏览模式（latest/random/favorites/resume）→ loadedItems 被替换
      //   - video-X 不在 loadedItems 中 → PageView 仍在 index=N → 但 N 对应的视频变了
      // 解决：把 currentPlayingItem 插到 loadedItems[0]，保持"当前在播视频在列表首位"
      // 注：推荐模式已独立（PR #57），不再走这个路径
      _ensurePlayingItemFirst(loadedItems, source: 'refresh/$currentFeedType');

      if (_refreshGeneration != gen) return; // 更新的 refresh 已启动，放弃陈旧结果

      state = VideoListState(
        items: loadedItems,
        gridItems: loadedItems,
        gridStartIndex: 0,
        isLoading: false,
        hasMore: canPaginate,
        error: refreshError,
        offset: loadedItems.length,
        limit: state.limit,
        totalCount: loadedTotal,
        feedType: currentFeedType,
      );
      AppLogger.debug('视频列表刷新成功', data: {
        'count': loadedItems.length,
        'feedType': currentFeedType.toStorageString(),
      });
    } catch (e) {
      if (e is DioException && CancelToken.isCancel(e)) {
        return; // 请求被新版 refresh 取消，静默忽略
      }
      AppLogger.error('刷新视频列表失败', error: e);
      state = state.copyWith(
          isLoading: false,
          error: AppError.wrap(e, stackTrace: StackTrace.current));
    }
  }

  // 加载更多：仅在 latest 模式下生效，其它模式不分页
  // 多库模式下，对每个库从 offset/libIds.length 位置继续取 limit 条
  Future<void> loadMore() async {
    if (state.isLoading || !state.hasMore) return;

    // F1(batch144):在途 loadMore 与 refresh 竞态守卫。
    // loadMore 请求未挂到 _refreshCancelToken,refresh(媒体库/浏览模式/排除已观看
    // /顶栏筛选切换)启动后若 loadMore 后完成,旧库数据会拼到新库 items 造成混合污染。
    // 快照启动时的代数,完成时与 _refreshGeneration 比对,不一致则丢弃结果。
    final gen = _refreshGeneration;

    final currentFeedType = state.feedType;
    if (currentFeedType != FeedType.latest) {
      state = state.copyWith(hasMore: false);
      return;
    }

    final topBarFilter = _ref.read(topBarLibraryFilterProvider);
    final selectedIds = topBarFilter != null && topBarFilter.isNotEmpty
        ? [topBarFilter]
        : _ref.read(selectedLibraryIdsProvider);
    if (selectedIds.isEmpty) {
      state = state.copyWith(hasMore: false);
      return;
    }

    state = state.copyWith(isLoading: true, error: null);

    final auth = _auth;
    final serverUrl = auth.embyServerUrl;
    final token = auth.token;
    final userId = auth.user?.id;
    if (!auth.isAuthenticated || serverUrl == null || token == null) {
      state =
          state.copyWith(isLoading: false, error: AppError.notAuthenticated());
      return;
    }

    try {
      // 多库分页：每个库独立 offset（_libraryLoadedCounts），避免全局 offset 导致的分页错误
      AppLogger.debug('加载更多视频', data: {
        'offset': state.offset,
        'libraryCount': selectedIds.length,
        'perLibLoaded': _libraryLoadedCounts.toString(),
      });
      final perLibLimit = state.limit;
      // 多库并行加载：每个库独立 offset（_libraryLoadedCounts）
      final loadMoreResult = await _parallelLoadLibraries(
        selectedIds,
        (libId) {
          final libOffset = _libraryLoadedCounts[libId] ?? 0;
          return _repo.getLibraryItems(
            MediaQueryParams(
              libraryId: libId,
              limit: perLibLimit,
              offset: libOffset,
              sortBy: state.sortBy,
              sortOrder: state.sortOrder,
              searchTerm: state.searchTerm.isEmpty ? null : state.searchTerm,
              excludePlayed: _ref.read(feedExcludePlayedProvider),
            ),
            serverUrl: serverUrl,
            token: token,
            userId: userId,
          );
        },
        onEachResult: (r) {
          // loadMore 在原有 offset 基础上累加
          if (r.isSuccess) {
            final libOffset = _libraryLoadedCounts[r.libId] ?? 0;
            _libraryLoadedCounts[r.libId] = libOffset + r.items!.length;
          }
        },
      );
      final newItems = loadMoreResult.items;
      // F1:refresh 已启动(代数变化),放弃本次 loadMore 结果,避免旧库数据覆盖新列表
      if (_refreshGeneration != gen) return;
      // 所有库都返回空 → hasMore=false，避免无限空加载循环
      final allEmpty = loadMoreResult.perLibraryResults
          .every((r) => !r.isSuccess || r.items!.isEmpty);
      final totalAvailable = loadMoreResult.total;

      // 所有库都失败 → 视为加载失败
      if (loadMoreResult.allFailed) {
        state = state.copyWith(
          isLoading: false,
          error: AppError.network(message: '加载更多失败，请检查网络连接'),
        );
        return;
      }

      // 精确判断：当前已加载 + 本次新加载 < 总记录数则还有更多
      // 所有库都返回空 → hasMore=false，避免无限空加载循环
      final newTotal = state.items.length + newItems.length;
      // 加入 newItems.isNotEmpty 守卫：多库去重后若本轮未新增任何唯一条目，
      // 说明已无新内容，避免 totalAvailable（含重复项）导致的 loadMore 无限循环
      final hasMore = !allEmpty &&
          newItems.isNotEmpty &&
          totalAvailable > 0 &&
          newTotal < totalAvailable;

      state = state.copyWith(
        items: [...state.items, ...newItems],
        // 只有当网格还没有手动翻页（gridStartIndex == 0）时，才同步追加到 gridItems
        // 一旦用户翻了网格页，gridItems 就保持独立，不再跟随 feed 追加
        gridItems: state.gridStartIndex == 0
            ? [...state.gridItems, ...newItems]
            : state.gridItems,
        isLoading: false,
        hasMore: hasMore,
        error: null,
        offset: state.offset + newItems.length,
      );
      AppLogger.debug('加载更多成功', data: {'newCount': newItems.length});
    } catch (e) {
      // F1:refresh 已启动则丢弃,避免旧 loadMore 的错误覆盖新状态
      if (_refreshGeneration != gen) return;
      AppLogger.error('加载更多失败', error: e);
      state = state.copyWith(
          isLoading: false,
          error: AppError.wrap(e, stackTrace: StackTrace.current));
    }
  }

  // 换一批：使用 SortBy=Random 服务端随机排序获取全量数据，本地再洗牌以保证随机性均匀
  //
  // 关键设计（避免破坏 feed/grid 跨视图定位）：
  // 1. **同步更新 items 和 gridItems**：shuffleRandom 是 grid 模式下的"换一批"按钮，
  //    grid 选 video 跳 feed 时（context.go('/?initialId=$id')）通过 _waitForInitialItemToLoad
  //    在 items 中查找目标。如果只改 gridItems 不改 items，新一批的 video 在 feed 中找不到
  //    会触发 loadMore 循环载入旧/新库视频 → 超时跳到 index 0 → 播放错视频（PR #60 修复）。
  // 2. **保留当前在播视频到列表首位**：保证 PosterGridView 的
  //    _scrollToPlayingId 能找到目标，"播放中"卡片能高亮
  Future<void> shuffleRandom() async {
    final selectedIds = _ref.read(selectedLibraryIdsProvider);
    final auth = _auth;
    final serverUrl = auth.embyServerUrl;
    final token = auth.token;
    final userId = auth.user?.id;

    if (!auth.isAuthenticated || serverUrl == null || token == null) {
      state = state.copyWith(
        isLoading: false,
        error: AppError.notAuthenticated(),
      );
      return;
    }

    state = state.copyWith(
      isLoading: true,
      hasMore: false, // 随机模式不支持分页
      error: null,
    );

    try {
      AppLogger.info('换一批：随机获取视频', data: {
        'libraryIds': selectedIds.join(','),
      });

      // 多库场景下使用 Map 按 id 去重，避免同视频在多个库中重复
      final seenIds = <String, MediaItem>{};
      for (final libId in selectedIds) {
        try {
          final resp = await _repo.getLibraryItems(
            MediaQueryParams(
              libraryId: libId,
              limit: kGridPageSize, // 限制单次拉取量，避免大库全量加载导致的内存/性能问题
              offset: 0,
              sortBy: 'Random',
              sortOrder: 'Ascending',
              excludePlayed: _ref.read(feedExcludePlayedProvider),
            ),
            serverUrl: serverUrl,
            token: token,
            userId: userId,
          );
          for (final item in resp.items) {
            if (!seenIds.containsKey(item.id)) {
              seenIds[item.id] = item;
            }
          }
        } catch (e) {
          AppLogger.error('加载库 $libId 失败，跳过', error: e);
        }
      }
      final merged = seenIds.values.toList();

      // 本地再洗牌一次，保证随机性均匀（服务端 SortBy=Random 可能有偏向性）
      if (merged.isNotEmpty) {
        final firstItem = merged.first;
        final rest = merged.skip(1).toList();
        rest.shuffle();
        merged.clear();
        merged.add(firstItem);
        merged.addAll(rest);
      }

      // ★ 关键：保留当前在播视频到 gridItems 首位
      // 服务端返回的全量视频中可能不包含 playbackStateProvider 指示的当前在播视频（如已被删除），
      // 这会导致 PosterGridView 的 _scrollToPlayingId 找不到目标（indexWhere 返回 -1），
      // 切回 grid 时"播放中"定位 + 高亮失效。
      // 解决：调 _ensurePlayingItemFirst 把当前在播视频插到首位（保证能找到）。
      _ensurePlayingItemFirst(merged, source: 'shuffleRandom');

      // ★ 同时更新 items + gridItems（PR #60 修复）
      // - 仅改 gridItems 会导致 grid 选 video 跳 feed 时
      //   _waitForInitialItemToLoad 在 items 中找不到目标，loadMore 循环超时
      // - items 和 gridItems 内容一致：用户从 grid 选 video 跳 feed 后能正确定位
      // - 不修改 feedType/sortBy/sortOrder
      state = state.copyWith(
        items: merged,
        gridItems: merged,
        gridStartIndex: 0,
        isLoading: false,
        hasMore: false,
        error: null,
        offset: merged.length,
      );
      AppLogger.debug('换一批成功', data: {'count': merged.length});
    } catch (e) {
      AppLogger.error('换一批失败', error: e);
      state = state.copyWith(
          isLoading: false,
          error: AppError.wrap(e, stackTrace: StackTrace.current));
    }
  }

  // 保留当前在播视频到列表首位
  //
  // 作用：解决"feed/grid 跨视图 + 浏览模式切换"场景下当前在播视频丢失的问题
  // 场景：
  //   1. shuffleRandom: 服务端随机 150 条不包含当前在播视频 → grid 定位失效
  //   2. refresh: 切到"推荐"/"收藏"/"最新"等模式时 items 被替换 → 视频流 PageView
  //      仍在 index=N，但 N 对应的视频变了（"播放中"位置错位）
  // 实现：
  //   - 读 playbackStateProvider
  //   - 如果当前在播视频不在 [items] 中，插入到首位
  //   - 已在 [items] 中则不动
  //   - 当前没有在播视频则不动

  // PR #73：grid 跳 feed 时把 gridItems 同步到 items
  // 场景：用户在 grid 视图选 video 跳到 feed（context.go('/?initialId=$id')），
  //       FeedView 接收 initialId 后调 _waitForInitialItemToLoad 在 items 中查找。
  //       但 grid 的 gridItems（已是新数据）跟 feed 的 items（可能未及时刷新）不一致，
  //       就会找不到目标 → loadMore 循环载入旧/新库视频 → 超时跳到 index 0 → 播放错视频。
  // 解决：在 onTap 中先调本方法，让 items 反映 gridItems，再 setMode(feed) + go，
  //       _waitForInitialItemToLoad 必定能在 items 中找到用户点的视频。
  void setItemsFromGrid() {
    if (identical(state.items, state.gridItems)) return; // 已经一致，无需更新
    state = state.copyWith(items: state.gridItems);
    AppLogger.debug('grid 跳 feed：items 同步为 gridItems', data: {
      'itemsCount': state.items.length,
    });
  }

  // PR #76：grid 跳 feed 时同步跳到用户点的视频（解决换库后跳错 bug）
  // 场景：
  //   - 有正在播放：PageController 仍在旧 X1 位置
  //   - 换库：state.items 变为 lib2 data，但 PageController 不会自动 reset
  //   - grid 点 X2：setMode(feed) 后 PageView 渲染到 PageController 当前 page（= X1 位置）
  //                 即 lib2[X1 位置]，不是 X2
  //   - 之前 _waitForInitialItemToLoad 依赖 widget.initialItemId 变化触发，
  //     但若 setMode(feed) 触发的 build 中 widget.initialItemId 还没更新（context.go 时序），
  //     _processedInitialItemId == initialId 不会重新触发
  // 解决：setItemsFromGrid(focusItemId) 同步触发 feedViewPageJumpRequestProvider，
  //      FeedView.initState 中 listen 这个 provider，强制 _jumpToPageWhenReady(idx)
  //      保证 PageController 跳到 X2 位置，不依赖 widget.initialItemId
  void setItemsFromGridAndJumpTo(String focusItemId) {
    setItemsFromGrid();
    final idx = state.gridItems.indexWhere((item) => item.id == focusItemId);
    if (idx < 0) {
      AppLogger.warn('grid 跳 feed：focusItemId 不在 gridItems 中', data: {
        'itemId': focusItemId,
        'gridItemsCount': state.gridItems.length,
      });
      return;
    }
    AppLogger.debug('grid 跳 feed：请求跳页', data: {
      'itemId': focusItemId,
      'targetIndex': idx,
    });
    _ref.read(feedViewPageJumpRequestProvider.notifier).state = idx;
  }

  // 清除当前错误状态（SnackBar 弹出后重置，避免重复弹出）
  void clearError() {
    state = state.copyWith(error: null);
  }

  // 分页常量：与 EmbyX 保持一致，每页 150 条
  static const int kGridPageSize = 150;

  // 计算当前页码（从 1 开始）
  int get currentPage {
    return (state.gridStartIndex ~/ kGridPageSize) + 1;
  }

  // 计算总页数
  int get totalPages {
    if (state.totalCount <= 0) return 1;
    return (state.totalCount / kGridPageSize).ceil();
  }

  // 是否有上一页
  bool get hasPrevPage => currentPage > 1;

  // 是否有下一页
  bool get hasNextPage => currentPage < totalPages;

  // 跳转到指定页
  Future<void> goToPage(int page) async {
    if (page < 1 || page > totalPages) return;
    final newOffset = (page - 1) * kGridPageSize;
    await _loadPageAt(newOffset);
  }

  // 下一页
  Future<void> nextPage() async {
    if (!hasNextPage) return;
    await goToPage(currentPage + 1);
  }

  // 上一页
  Future<void> prevPage() async {
    if (!hasPrevPage) return;
    await goToPage(currentPage - 1);
  }

  // 内部方法：加载指定 offset 的页面（仅更新网格数据，不影响 feed 的 items）

  // 从当前列表移除指定条目（resume 模式播放完毕、删除视频等场景）
  // 同时从 items 和 gridItems 中移除，保持两个列表一致
  void removeItem(String itemId) {
    var items = state.items;
    var gridItems = state.gridItems;
    final idx = items.indexWhere((item) => item.id == itemId);
    if (idx >= 0) {
      items = List<MediaItem>.from(items)..removeAt(idx);
    }
    final gridIdx = gridItems.indexWhere((item) => item.id == itemId);
    if (gridIdx >= 0) {
      gridItems = List<MediaItem>.from(gridItems)..removeAt(gridIdx);
    }
    if (idx < 0 && gridIdx < 0) return;
    state = state.copyWith(items: items, gridItems: gridItems);
    AppLogger.debug('已从列表移除条目', data: {'itemId': itemId});
  }

  // 兼容旧方法名，委托给 removeItem
  void removePlayedItem(String itemId) => removeItem(itemId);

  /// 释放资源：cancel 未完成的防抖 Timer
  ///
  /// Riverpod 的 StateNotifier 在 Provider 被销毁时（如应用退出、登录切换）
  /// 会调用此方法。若不 cancel Timer，Timer 闭包持有 `_ref` 引用，
  /// 间接持有整个 ProviderContainer 依赖链，导致大量对象无法释放。
  @override
  void dispose() {
    _refreshCancelToken?.cancel();
    _searchDebounceTimer?.cancel();
    _libraryIdsSubscription?.close();
    _feedTypeSubscription?.close();
    _excludePlayedSubscription?.close();
    _topBarFilterSubscription?.close();
    _searchQuerySubscription?.close();
    _viewModeSubscription?.close();
    super.dispose();
  }

  // === 合并自 video_list_support.dart ===
void _ensurePlayingItemFirst(List<MediaItem> items,
      {required String source}) {
    final playingState = _ref.read(playbackStateProvider);
    final playingId = playingState.id;
    if (playingId == null || playingId.isEmpty) return;
    if (items.any((item) => item.id == playingId)) return; // 已在列表中
    final playingItem = playingState.item;
    if (playingItem == null) return; // 没有完整 item 引用，跳过
    items.insert(0, playingItem);
    AppLogger.debug('保留当前在播视频到列表首位', data: {
      'source': source,
      'itemId': playingId,
      'listSize': items.length,
    });
  }

  Future<void> _loadPageAt(int offset) async {
    final selectedIds = _ref.read(selectedLibraryIdsProvider);
    final auth = _auth;
    final serverUrl = auth.embyServerUrl;
    final token = auth.token;
    final userId = auth.user?.id;

    if (!auth.isAuthenticated || serverUrl == null || token == null) {
      state = state.copyWith(
        isLoading: false,
        error: AppError.notAuthenticated(),
      );
      return;
    }

    state = state.copyWith(
      isLoading: true,
      error: null,
    );

    try {
      AppLogger.debug(
          '加载网格第 ${(offset / VideoListNotifier.kGridPageSize).floor() + 1} 页',
          data: {
            'offset': offset,
            'libraryCount': selectedIds.length,
          });

      final merged = <MediaItem>[];
      for (final libId in selectedIds) {
        try {
          final resp = await _repo.getLibraryItems(
            MediaQueryParams(
              libraryId: libId,
              limit: VideoListNotifier.kGridPageSize,
              offset: offset,
              sortBy: state.sortBy,
              sortOrder: state.sortOrder,
              searchTerm: state.searchTerm.isEmpty ? null : state.searchTerm,
              excludePlayed: _ref.read(feedExcludePlayedProvider),
            ),
            serverUrl: serverUrl,
            token: token,
            userId: userId,
          );
          merged.addAll(resp.items);
        } catch (e) {
          AppLogger.error('加载库 $libId 失败，跳过', error: e);
        }
      }

      // 网格分页：只更新 gridItems 和 gridStartIndex，不修改 feed 的 items
      // feed 的 items 保持独立的无限滚动状态，不受网格翻页影响
      state = state.copyWith(
        gridItems: merged,
        gridStartIndex: offset,
        isLoading: false,
        error: null,
      );
      AppLogger.debug('网格分页加载成功',
          data: {'newCount': merged.length, 'currentPage': currentPage});
    } catch (e) {
      AppLogger.error('网格分页加载失败', error: e);
      state = state.copyWith(
          isLoading: false,
          error: AppError.wrap(e, stackTrace: StackTrace.current));
    }
  }

  // === 合并自 video_list_refresh.dart ===
Future<void> _refreshGridOnly(String searchTerm) async {
    final selectedIds = _ref.read(selectedLibraryIdsProvider);
    final auth = _auth;
    final serverUrl = auth.embyServerUrl;
    final token = auth.token;
    final userId = auth.user?.id;

    if (!auth.isAuthenticated || serverUrl == null || token == null) {
      return;
    }

    state = state.copyWith(
      gridItems: const <MediaItem>[],
      gridStartIndex: 0,
      isLoading: true,
      error: null,
    );

    try {
      final merged = <MediaItem>[];
      int totalAvailable = 0;
      for (final libId in selectedIds) {
        try {
          final resp = await _repo.getLibraryItems(
            MediaQueryParams(
              libraryId: libId,
              limit: VideoListNotifier.kGridPageSize,
              offset: 0,
              sortBy: state.sortBy,
              sortOrder: state.sortOrder,
              searchTerm: searchTerm.isEmpty ? null : searchTerm,
              excludePlayed: _ref.read(feedExcludePlayedProvider),
            ),
            serverUrl: serverUrl,
            token: token,
            userId: userId,
          );
          merged.addAll(resp.items);
          totalAvailable += resp.total;
        } catch (e) {
          AppLogger.error('刷新网格库 $libId 失败，跳过', error: e);
        }
      }
      state = state.copyWith(
        gridItems: merged,
        totalCount: totalAvailable,
        isLoading: false,
      );
    } catch (e) {
      AppLogger.error('刷新网格失败', error: e);
      state = state.copyWith(
          isLoading: false,
          error: AppError.wrap(e, stackTrace: StackTrace.current));
    }
  }

  /// 聚合并行加载中失败的媒体库为一个错误。
  /// 全部成功返回 null；失败时 message 给用户可读的数量提示，debugMessage 记录逐条库与原因。
  AppError? _aggregateLibraryLoadError(List<_LibLoadResult> failed) {
    if (failed.isEmpty) return null;
    final debug = failed.map((f) => '${f.libId}: ${f.error}').join('; ');
    AppLogger.error('部分媒体库加载失败', error: debug);
    return AppError.network(
      message: '有 ${failed.length} 个媒体库加载失败，部分内容可能未显示',
      debugMessage: debug,
    );
  }

  Future<_ParallelLoadResult> _parallelLoadLibraries(
    List<String> libIds,
    Future<PaginatedResponse<MediaItem>> Function(String libId) loader, {
    void Function(_LibLoadResult result)? onEachResult,
  }) async {
    final results = await Future.wait<_LibLoadResult>(
      libIds.map((libId) async {
        try {
          final resp = await loader(libId);
          return _LibLoadResult.success(libId, resp.items, resp.total);
        } catch (e) {
          AppLogger.error('加载库 $libId 失败', error: e);
          return _LibLoadResult.failure(libId, e);
        }
      }),
      eagerError: false,
    );

    final seenIds = <String, MediaItem>{};
    int total = 0;
    int failedCount = 0;

    for (final result in results) {
      onEachResult?.call(result);
      if (result.isSuccess) {
        for (final item in result.items!) {
          if (!seenIds.containsKey(item.id)) {
            seenIds[item.id] = item;
          }
        }
        total += result.total!;
      } else {
        failedCount++;
      }
    }

    return _ParallelLoadResult(
      items: seenIds.values.toList(),
      total: total,
      allFailed: failedCount == libIds.length,
      perLibraryResults: results,
    );
  }

  _SWRLatestResult _loadLatestSWR({
    required List<String> libIds,
    required String serverUrl,
    required String token,
    required String? userId,
    required int limit,
    required String sortBy,
    required String sortOrder,
    required bool excludePlayed,
    String? searchTerm,
    CancelToken? cancelToken,
  }) {
    final seenIds = <String, MediaItem>{};
    int totalItems = 0;
    bool hasCache = false;

    // 第一步：同步读取所有库的缓存，合并去重
    for (final libId in libIds) {
      final cachedResult = _repo.peekLibraryItems(
        MediaQueryParams(
          libraryId: libId,
          limit: limit,
          offset: 0,
          sortBy: sortBy,
          sortOrder: sortOrder,
          searchTerm: searchTerm?.isEmpty == true ? null : searchTerm,
          excludePlayed: excludePlayed,
        ),
        serverUrl: serverUrl,
        token: token,
        // userId 进入缓存 key（与 fresh 路径一致），否则 SWR 预热读不到 fresh 写入的缓存
        userId: userId,
      );
      if (cachedResult != null) {
        hasCache = true;
        for (final item in cachedResult.items) {
          if (!seenIds.containsKey(item.id)) {
            seenIds[item.id] = item;
          }
        }
        totalItems += cachedResult.total;
        _libraryLoadedCounts[libId] = cachedResult.items.length;
      }
    }

    // 第二步：并行加载所有媒体库，合并去重
    // 使用 Future.wait 并行执行，总耗时 = 最慢的单个库，而非各库之和
    final freshFuture = () async {
      final result = await _parallelLoadLibraries(
        libIds,
        (libId) => _repo.getLibraryItems(
          MediaQueryParams(
            libraryId: libId,
            limit: limit,
            offset: 0,
            sortBy: sortBy,
            sortOrder: sortOrder,
            searchTerm: searchTerm?.isEmpty == true ? null : searchTerm,
            excludePlayed: excludePlayed,
          ),
          serverUrl: serverUrl,
          token: token,
          userId: userId,
          cancelToken: cancelToken,
        ),
        onEachResult: (r) {
          // refresh 从 offset=0 开始，计数直接等于本次返回数量
          _libraryLoadedCounts[r.libId] = r.isSuccess ? r.items!.length : 0;
        },
      );
      return _SWRLatestFreshResult(
        items: result.items,
        total: result.total,
        allFailed: result.allFailed,
        failedResults: result.perLibraryResults.where((r) => !r.isSuccess).toList(),
      );
    }();

    return _SWRLatestResult(
      cachedItems: hasCache ? seenIds.values.toList() : null,
      cachedTotal: totalItems,
      freshFuture: freshFuture,
    );
  }
}

/// SWR 模式首屏加载结果（FeedType.latest 多库混合场景）
