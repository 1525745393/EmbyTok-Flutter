// 类型影片列表页：按 Emby Genres API 精确筛选同类型影片
// 与 Emby 服务器点击类型标签显示的结果一致

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../models/models.dart';
import '../providers/providers.dart';
import '../widgets/loading_state_card.dart';
import '../widgets/error_state_card.dart';
import '../widgets/empty_state_card.dart';
import '../widgets/video/video_grid_card.dart';
import '../utils/constants.dart';
import '../utils/responsive.dart';

class GenreItemsView extends ConsumerStatefulWidget {
  const GenreItemsView({super.key, required this.genreName});
  final String genreName;

  @override
  ConsumerState<GenreItemsView> createState() => _GenreItemsViewState();
}

class _GenreItemsViewState extends ConsumerState<GenreItemsView> {
  static const int _pageSize = 30;
  final List<MediaItem> _items = [];
  int _offset = 0;
  bool _isLoading = false;
  bool _hasMore = true;
  String? _error;
  final ScrollController _scrollController = ScrollController();

  /// 在途加载 future：下拉刷新时若上一次加载仍在进行，
  /// 先等在途请求完成再重置 offset，避免旧 offset 结果回填到
  /// 已重置的列表造成分页错位（batch137-F1）
  Future<void>? _pendingLoad;

  @override
  void initState() {
    super.initState();
    _loadMore();
    _scrollController.addListener(() {
      if (_scrollController.position.pixels >=
          _scrollController.position.maxScrollExtent - 200) {
        _loadMore();
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _loadMore() {
    if (_isLoading || !_hasMore) return _pendingLoad ?? Future<void>.value();
    final future = _doLoad();
    _pendingLoad = future;
    return future.whenComplete(() => _pendingLoad = null);
  }

  Future<void> _doLoad() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final auth = ref.read(authProvider);
      final repo = ref.read(cachedMediaRepositoryProvider);
      final result = await repo.getItemsByGenre(
        widget.genreName,
        limit: _pageSize,
        offset: _offset,
        serverUrl: auth.embyServerUrl ?? '',
        token: auth.token ?? '',
      );
      if (!mounted) return;
      setState(() {
        _items.addAll(result.items);
        _offset += result.items.length;
        _hasMore = result.items.length >= _pageSize;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  /// 重置并重新加载（下拉刷新入口）：先等在途加载完成再重置，
  /// 防止并发竞态
  Future<void> _refresh() async {
    if (_pendingLoad != null) {
      await _pendingLoad;
    }
    if (!mounted) return;
    setState(() {
      _items.clear();
      _offset = 0;
      _hasMore = true;
      _isLoading = false;
      _error = null;
    });
    await _loadMore();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.genreName),
      ),
      body: RefreshIndicator(
        onRefresh: _refresh,
        child: _buildBody(),
      ),
    );
  }

  Widget _buildBody() {
    if (_error != null && _items.isEmpty) {
      return ErrorStateCard(
        title: '加载失败',
        subtitle: _error,
        actionLabel: '重试',
        onAction: _loadMore,
      );
    }
    if (_items.isEmpty && _isLoading) {
      return LoadingStateCard.generic();
    }
    if (_items.isEmpty) {
      return EmptyStateCard(
        icon: Icons.movie_outlined,
        title: '暂无影片',
        subtitle: '下拉刷新或检查媒体库后重试',
        actionLabel: '刷新',
        onAction: _refresh,
      );
    }
    final crossAxisCount = responsiveGridColumns(
      MediaQuery.sizeOf(context).width,
      3,
    );
    return GridView.builder(
      controller: _scrollController,
      padding: const EdgeInsets.all(kSpacingSm),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        childAspectRatio: 0.65,
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
      ),
      itemCount: _items.length + (_hasMore ? 1 : 0),
      itemBuilder: (context, index) {
        if (index >= _items.length) {
          // 底部：加载中或加载失败
          if (_error != null) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.error_outline, size: 24),
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed: () {
                      setState(() => _error = null);
                      _loadMore();
                    },
                    child: const Text('加载失败，点击重试'),
                  ),
                ],
              ),
            );
          }
          return LoadingStateCard.generic();
        }
        final item = _items[index];
        return VideoGridCard(
          item: item,
          onTap: () {
            // 剧集本体无媒体流，进详情页选集
            if (item.isSeries) {
              context.push('/item/${item.id}', extra: item);
              return;
            }
            context.push('/play/${item.id}', extra: {
              'item': item,
              'items': _items,
              'source': 'genre',
            });
          },
        );
      },
    );
  }
}
