// 稍后观看（Watchlist）Provider
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/media_item.dart';
import 'providers.dart';

/// 稍后观看列表
final watchlistProvider =
    FutureProvider.autoDispose.family<List<MediaItem>, int>((ref, limit) async {
  final auth = ref.watch(authProvider);
  if (!auth.isAuthenticated) return <MediaItem>[];
  final svr = auth.embyServerUrl;
  final tkn = auth.token;
  if (svr == null || tkn == null) return <MediaItem>[];
  final service = ref.watch(embytokServiceProvider);
  // 循环分页拉全量：Emby getWatchlist 单页上限由 limit 控制，
  // 稍后观看超过单页条数时若只取一页会导致列表截断（列表页固定传 100）；
  // 显式页数/条数兜底，避免服务端重复满页或 totalCount 异常导致死循环
  const maxPages = 20; // 每页 100，兜底最多 2000 条
  final all = <MediaItem>[];
  var offset = 0;
  for (var page = 0; page < maxPages; page++) {
    final result = await service.getWatchlist(
      limit: limit,
      offset: offset,
      serverUrl: svr,
      token: tkn,
    );
    all.addAll(result.items);
    if (result.items.isEmpty) break;
    // 拉够服务端总数即停；totalCount 缺失/异常时由 maxPages 兜底
    if (result.totalCount > 0 && all.length >= result.totalCount) break;
    if (result.items.length < limit) break;
    offset += result.items.length;
  }
  return all;
});

/// 稍后观看操作 Notifier
///
/// 维护本次会话内用户对 watchlist 状态的本地覆盖：
/// - 按钮初始状态以服务端 UserData.IsWatchlisted 为准
/// - 用户点击后，本地记录新状态，避免服务端返回旧值导致按钮闪烁
/// - 成功后失效 watchlistProvider 让列表页刷新
class WatchlistNotifier extends StateNotifier<Map<String, bool>> {
  WatchlistNotifier(this._ref) : super(<String, bool>{});
  final Ref _ref;

  /// 本地是否覆盖了该 item 的 watchlist 状态
  bool? localOverride(String itemId) => state[itemId];

  Future<void> toggle(MediaItem item, bool currentlyWatchlisted) async {
    final auth = _ref.read(authProvider);
    final svr = auth.embyServerUrl;
    final tkn = auth.token;
    if (svr == null || tkn == null) return;
    final newState = !currentlyWatchlisted;
    // 乐观更新：立即反映 UI
    state = {...state, item.id: newState};
    try {
      final service = _ref.read(embytokServiceProvider);
      await service.toggleWatchlist(
        itemId: item.id,
        isWatchlisted: newState,
        serverUrl: svr,
        token: tkn,
      );
      // 失效列表缓存
      _ref.invalidate(watchlistProvider);
    } catch (e) {
      // 失败回滚
      state = {...state, item.id: currentlyWatchlisted};
      // 重新抛出，让 UI 层显示错误提示
      rethrow;
    }
  }
}

final watchlistNotifierProvider =
    StateNotifierProvider<WatchlistNotifier, Map<String, bool>>(
  (ref) => WatchlistNotifier(ref),
);
