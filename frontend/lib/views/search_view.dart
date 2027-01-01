// 搜索页：关键词输入 + 搜索建议 + 分组搜索结果 + 搜索历史
// useScaffold=true: 独立路由模式；useScaffold=false: 覆盖层模式

import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:speech_to_text/speech_to_text.dart';

import '../models/models.dart';
import '../utils/constants.dart';
import '../utils/responsive.dart';
import '../providers/providers.dart';
import '../utils/formatters.dart';
import '../utils/image_cache_manager.dart';
import '../widgets/empty_state_card.dart';
import '../widgets/error_state_card.dart';
import '../widgets/person_avatar_image.dart';

/// 热门搜索词（本地推荐，后续可对接服务端热搜 API）
const List<String> _hotSearches = [
  '电影',
  '剧集',
  '科幻',
  '动作',
  '喜剧',
  '高分',
  '热门',
  '新片',
  '经典',
  '动画',
];

class SearchView extends ConsumerStatefulWidget {
  const SearchView({super.key, this.useScaffold = true, this.initialQuery});
  final bool useScaffold;
  final String? initialQuery;

  @override
  ConsumerState<SearchView> createState() => _SearchViewState();
}

class _SearchViewState extends ConsumerState<SearchView>
    with AutomaticKeepAliveClientMixin<SearchView> {
  late final TextEditingController _controller;
  Timer? _debounce;
  Timer? _hintDebounce;
  final FocusNode _focusNode = FocusNode();
  final ScrollController _scrollController = ScrollController();
  SearchCategory _selectedCategory = SearchCategory.all;

  // 语音搜索
  bool _isListening = false;
  final SpeechToText _speech = SpeechToText();

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialQuery ?? '');
    _focusNode.requestFocus();
    _scrollController.addListener(_onScroll);
    // 如果有初始搜索词，自动触发搜索
    if (widget.initialQuery != null && widget.initialQuery!.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ref.read(searchProvider.notifier).search(widget.initialQuery!);
      });
    }
  }

  @override
  void dispose() {
    _speech.stop();
    _controller.dispose();
    _debounce?.cancel();
    _hintDebounce?.cancel();
    _focusNode.dispose();
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  @override
  bool get wantKeepAlive => true;

  /// 切换语音搜索
  Future<void> _toggleVoiceSearch() async {
    if (_isListening) {
      await _speech.stop();
      if (!mounted) return;
      setState(() => _isListening = false);
      return;
    }
    final available = await _speech.initialize(
      onStatus: (status) {
        if (status == 'notListening' && mounted) {
          setState(() => _isListening = false);
        }
      },
    );
    if (!available || !mounted) return;
    setState(() => _isListening = true);
    await _speech.listen(
      listenOptions: SpeechListenOptions(
        localeId: 'zh_CN',
        listenFor: const Duration(seconds: 15),
      ),
      onResult: (result) {
        if (!mounted) return;
        if (result.finalResult) {
          // batch118-F2 语音 final 结果只走一次搜索：直接更新输入框并取消
          // 防抖（避免 _onQueryChanged 注册的 300ms timer 再触发一次相同搜索）
          _controller.text = result.recognizedWords;
          _debounce?.cancel();
          _doSearch(result.recognizedWords);
          setState(() => _isListening = false);
        }
      },
    );
  }

  /// 滚动到底部时自动加载更多
  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final maxScroll = _scrollController.position.maxScrollExtent;
    final currentScroll = _scrollController.position.pixels;
    if (maxScroll - currentScroll < 200) {
      final state = ref.read(searchProvider);
      if (state.hasMore && !state.isLoading && state.query.isNotEmpty) {
        ref.read(searchProvider.notifier).loadMore();
      }
    }
  }

  /// 输入变化：防抖触发搜索建议 + 搜索
  void _onQueryChanged(String value) {
    _debounce?.cancel();
    _hintDebounce?.cancel();

    if (value.isEmpty) {
      ref.read(searchProvider.notifier).search('');
      ref.read(searchHintsStateProvider.notifier).clear();
      return;
    }

    // 150ms 防抖获取搜索建议（比搜索更快，提供即时反馈）
    _hintDebounce = Timer(const Duration(milliseconds: 150), () {
      ref.read(searchHintsStateProvider.notifier).fetchHints(value);
    });

    // 300ms 防抖后执行搜索
    _debounce = Timer(const Duration(milliseconds: 300), () {
      _doSearch(value);
    });
  }

  void _doSearch(String value) {
    ref
        .read(searchProvider.notifier)
        .search(value, category: _selectedCategory);
    if (value.isNotEmpty) {
      ref.read(searchHistoryProvider.notifier).add(value);
    }
    ref.read(searchHintsStateProvider.notifier).clear();
  }

  /// 切换搜索分组
  void _onCategoryChanged(SearchCategory category) {
    setState(() {
      _selectedCategory = category;
    });
    if (_controller.text.isNotEmpty) {
      ref
          .read(searchProvider.notifier)
          .search(_controller.text, category: category);
    }
  }

  void _selectHint(SearchHint hint) {
    _controller.text = hint.name;
    _controller.selection = TextSelection.fromPosition(
      TextPosition(offset: hint.name.length),
    );
    _doSearch(hint.name);
  }

  void _clearHistory() {
    showDialog<void>(
      context: context,
      builder: (_) => _ConfirmDialog(
        title: '清空搜索历史',
        message: '确定要清空全部搜索历史记录吗？',
        onConfirm: () {
          ref.read(searchHistoryProvider.notifier).clear();
          Navigator.pop(context);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final scheme = Theme.of(context).colorScheme;
    final state = ref.watch(searchProvider);
    final hintsState = ref.watch(searchHintsStateProvider);
    final history = ref.watch(searchHistoryProvider);

    final content = Column(
      children: [
        if (!widget.useScaffold)
          Container(
            padding: const EdgeInsets.fromLTRB(kSpacingXs, kSpacingSm, kSpacingLg, kSpacingSm),
            color: scheme.surface,
            child: Row(
              children: [
                IconButton(
                  icon: Icon(Icons.arrow_back, color: scheme.onSurface),
                  onPressed: () {
                    ref.read(pageNavigationNotifierProvider).backToFeed();
                  },
                  tooltip: '返回',
                ),
                const SizedBox(width: 4),
                Icon(Icons.search, color: scheme.primary, size: 24),
                const SizedBox(width: 8),
                Text('搜索',
                    style: TextStyle(
                        color: scheme.onSurface,
                        fontSize: 18,
                        fontWeight: FontWeight.w600)),
              ],
            ),
          ),
        // 搜索框：用 ValueListenableBuilder 驱动 suffixIcon 更新
        Padding(
          padding: const EdgeInsets.fromLTRB(kSpacingLg, kSpacingSm, kSpacingLg, kSpacingMd),
          child: ValueListenableBuilder<TextEditingValue>(
            valueListenable: _controller,
            builder: (context, value, _) {
              return TextField(
                controller: _controller,
                focusNode: _focusNode,
                onChanged: _onQueryChanged,
                onSubmitted: _doSearch,
                textInputAction: TextInputAction.search,
                style: TextStyle(color: scheme.onSurface, fontSize: 16),
                decoration: InputDecoration(
                  hintText: '输入关键词搜索...',
                  hintStyle:
                      TextStyle(color: scheme.onSurface.withValues(alpha: 0.6)),
                  prefixIcon: Icon(Icons.search,
                      color: scheme.onSurface.withValues(alpha: 0.6)),
                  suffixIcon: value.text.isNotEmpty
                      ? IconButton(
                          icon: Icon(Icons.clear,
                              color: scheme.onSurface.withValues(alpha: 0.6)),
                          onPressed: () {
                            _controller.clear();
                            _onQueryChanged('');
                          },
                          tooltip: '清除搜索',
                        )
                      : IconButton(
                          icon: Icon(Icons.mic,
                              color: _isListening
                                  ? scheme.primary
                                  : scheme.onSurface.withValues(alpha: 0.6)),
                          onPressed: _toggleVoiceSearch,
                          tooltip: _isListening ? '停止语音搜索' : '语音搜索',
                        ),
                  filled: true,
                  fillColor: scheme.onSurface.withValues(alpha: 0.05),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(28),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: kSpacingLg, vertical: kSpacingMd),
                ),
              );
            },
          ),
        ),
        // 分组标签（搜索时显示）
        if (state.query.isNotEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: searchCategories.map((item) {
                  final category = item['category'] as SearchCategory;
                  final label = item['label'] as String;
                  final isSelected = _selectedCategory == category;
                  return Padding(
                    padding: const EdgeInsets.only(right: kSpacingSm),
                    child: ChoiceChip(
                      label: Text(label),
                      selected: isSelected,
                      onSelected: (_) => _onCategoryChanged(category),
                      selectedColor: scheme.primary,
                      labelStyle: TextStyle(
                        color: isSelected
                            ? scheme.onPrimary
                            : scheme.onSurface.withValues(alpha: 0.7),
                        fontSize: 13,
                      ),
                      backgroundColor: scheme.onSurface.withValues(alpha: 0.05),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 6),
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
        Expanded(
          child: _buildBody(state, hintsState, history),
        ),
      ],
    );

    if (widget.useScaffold) {
      return Scaffold(
        backgroundColor: scheme.surface,
        appBar: AppBar(
          backgroundColor: scheme.surface,
          foregroundColor: scheme.onSurface,
          title: const Text('搜索'),
        ),
        body: SafeArea(
          child: content,
        ),
      );
    } else {
      return Container(
        color: scheme.surface,
        child: SafeArea(
          child: content,
        ),
      );
    }
  }

  Widget _buildBody(
      SearchState state, SearchHintsState hintsState, List<String> history) {
    // 显示搜索建议（输入时、尚未提交搜索前显示）
    if (hintsState.query.isNotEmpty &&
        hintsState.hints.isNotEmpty &&
        state.query.isEmpty) {
      return _buildHints(hintsState);
    }
    // 空查询：显示历史
    if (state.query.isEmpty) {
      return _buildHistory(history);
    }
    // 加载中
    if ((state.isLoading || state.isLoadingPersons) &&
        state.results.isEmpty &&
        state.persons.isEmpty) {
      final scheme = Theme.of(context).colorScheme;
      return _Centered(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(color: scheme.primary),
            const SizedBox(height: 12),
            Text('搜索中...',
                style:
                    TextStyle(color: scheme.onSurface.withValues(alpha: 0.7))),
          ],
        ),
      );
    }
    // 错误
    final error = state.error;
    if (error != null && state.results.isEmpty && state.persons.isEmpty) {
      return _Centered(
        child: ErrorStateCard(
          title: error,
          actionLabel: '重试',
          onAction: () {
            ref
                .read(searchProvider.notifier)
                .search(state.query, category: state.category);
          },
        ),
      );
    }
    // 空结果
    if (state.results.isEmpty && state.persons.isEmpty) {
      return _Centered(
        child: EmptyStateCard.noSearchResults(),
      );
    }
    // 人物搜索结果
    if (state.category == SearchCategory.persons) {
      return _buildPersonResults(state);
    }
    // 媒体搜索结果（影片、视频、全部）
    return _buildMediaResults(state);
  }

  Widget _buildPersonResults(SearchState state) {
    final crossAxisCount = responsiveGridColumns(
      MediaQuery.sizeOf(context).width,
      3,
    );
    return GridView.builder(
      padding: const EdgeInsets.symmetric(horizontal: kSpacingLg, vertical: kSpacingSm),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        crossAxisSpacing: 12,
        mainAxisSpacing: 16,
        childAspectRatio: 0.8,
      ),
      itemCount: state.persons.length,
      itemBuilder: (context, index) {
        final person = state.persons[index];
        return _PersonCard(person: person);
      },
    );
  }

  Widget _buildMediaResults(SearchState state) {
    final scheme = Theme.of(context).colorScheme;
    return Column(
      children: [
        // 搜索结果计数
        Padding(
          padding: const EdgeInsets.fromLTRB(kSpacingLg, kSpacingXs, kSpacingLg, kSpacingSm),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text(
              '共找到 ${state.total} 条结果',
              style: TextStyle(
                color: scheme.onSurface.withValues(alpha: 0.6),
                fontSize: 13,
              ),
            ),
          ),
        ),
        Expanded(
          child: ListView.separated(
            controller: _scrollController,
            padding: const EdgeInsets.symmetric(horizontal: kSpacingLg),
            itemCount: state.results.length + (state.hasMore ? 1 : 0),
            separatorBuilder: (_, __) => Divider(
                color: scheme.onSurface.withValues(alpha: 0.1), height: 1),
            itemBuilder: (context, index) {
              // 底部加载更多指示器
              if (index == state.results.length) {
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: kSpacingLg),
                  child: Center(
                    child: SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: scheme.primary,
                      ),
                    ),
                  ),
                );
              }
              final item = state.results[index];
              return _SearchResultTile(
                  key: Key(item.id), item: item, results: state.results);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildHints(SearchHintsState hintsState) {
    final scheme = Theme.of(context).colorScheme;
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: kSpacingLg),
      itemCount: hintsState.hints.length,
      itemBuilder: (context, index) {
        final hint = hintsState.hints[index];
        return ListTile(
          onTap: () => _selectHint(hint),
          leading: const Icon(Icons.search, size: 18),
          title: Text(
            hint.name,
            style: TextStyle(color: scheme.onSurface, fontSize: 15),
          ),
          subtitle: () {
            final seriesName = hint.seriesName;
            if (seriesName != null && seriesName.isNotEmpty) {
              return Text(
                seriesName,
                style: TextStyle(
                    color: scheme.onSurface.withValues(alpha: 0.6),
                    fontSize: 12),
              );
            }
            return null;
          }(),
          trailing: hint.year != null
              ? Text(
                  hint.year.toString(),
                  style: TextStyle(
                      color: scheme.onSurface.withValues(alpha: 0.5),
                      fontSize: 12),
                )
              : null,
        );
      },
    );
  }

  Widget _buildHistory(List<String> history) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: kSpacingLg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 8),
          // 热门搜索
          Text('热门搜索',
              style: TextStyle(
                  color: scheme.onSurface.withValues(alpha: 0.7),
                  fontSize: 14)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _hotSearches
                .map((kw) => ActionChip(
                      label: Text(kw,
                          style:
                              TextStyle(color: scheme.onSurface, fontSize: 13)),
                      onPressed: () {
                        _controller.text = kw;
                        _doSearch(kw);
                      },
                    ))
                .toList(),
          ),
          const SizedBox(height: 20),
          // 搜索历史
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('搜索历史',
                  style: TextStyle(
                      color: scheme.onSurface.withValues(alpha: 0.7),
                      fontSize: 14)),
              if (history.isNotEmpty)
                TextButton(
                  onPressed: _clearHistory,
                  child: Text('清空', style: TextStyle(color: scheme.primary)),
                ),
            ],
          ),
          const SizedBox(height: 8),
          if (history.isEmpty)
            Expanded(
              child: _Centered(
                child: EmptyStateCard.noSearchHistory(),
              ),
            )
          else
            Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.start,
              children: history
                  .map((keyword) => _HistoryChip(
                        label: keyword,
                        onTap: () {
                          _controller.text = keyword;
                          _doSearch(keyword);
                        },
                        onRemove: () => ref
                            .read(searchHistoryProvider.notifier)
                            .remove(keyword),
                      ))
                  .toList(),
            ),
        ],
      ),
    );
  }
}

class _Centered extends StatelessWidget {
  const _Centered({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => Center(child: child);
}

class _SearchResultTile extends ConsumerWidget {
  const _SearchResultTile({super.key, required this.item, required this.results});
  final MediaItem item;
  final List<MediaItem> results;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final authState = ref.watch(authProvider);
    final thumbnailUrl = item.thumbnailUrlWithAuth(
      authState.embyServerUrl,
      authState.token,
    );
    final headers = item.authHeaders(authState.token);

    return ListTile(
      onTap: () {
        // 合集进专属详情；剧集进通用详情页选集；其余带上本次搜索结果列表，
        // 播放页可左右/上下切换，与其他列表入口口径一致
        if (item.isBoxSet) {
          context.push('/boxset/${item.id}', extra: item);
          return;
        }
        if (item.isSeries) {
          context.push('/item/${item.id}', extra: item);
          return;
        }
        context.push('/play/${item.id}', extra: {
          'item': item,
          'items': results,
        });
      },
      contentPadding: const EdgeInsets.symmetric(vertical: kSpacingSm),
      leading: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: thumbnailUrl != null && thumbnailUrl.isNotEmpty
            ? CachedNetworkImage(
                imageUrl: thumbnailUrl,
                cacheManager: AppImageCacheManager.thumbnail,
                width: 120,
                height: 72,
                fit: BoxFit.cover,
                httpHeaders: headers.isNotEmpty ? headers : null,
                memCacheWidth: 240,
                placeholder: (ctx, __) => _thumbPlaceholder(ctx),
                errorWidget: (ctx, ___, __) => _thumbPlaceholder(ctx),
              )
            : _thumbPlaceholder(context),
      ),
      title: Text(
        item.title,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
            color: scheme.onSurface, fontSize: 15, fontWeight: FontWeight.w600),
      ),
      subtitle: Padding(
        padding: const EdgeInsets.only(top: kSpacingXs),
        child: Row(children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: scheme.primary,
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              item.type,
              style: TextStyle(color: scheme.onPrimary, fontSize: 11),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            formatDuration(item.durationSeconds),
            style: TextStyle(
                color: scheme.onSurface.withValues(alpha: 0.6), fontSize: 12),
          ),
        ]),
      ),
      trailing: Icon(Icons.play_circle_fill, color: scheme.primary, size: 28),
    );
  }

  Widget _thumbPlaceholder(BuildContext context) => Container(
        width: 120,
        height: 72,
        color: Theme.of(context).colorScheme.surface.withValues(alpha: 0.3),
        child: Icon(Icons.movie_outlined,
            color:
                Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.5)),
      );
}

class _PersonCard extends ConsumerWidget {
  const _PersonCard({required this.person});
  final SearchPerson person;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final authState = ref.watch(authProvider);
    final httpHeaders = authState.token != null && authState.token!.isNotEmpty
        ? embyAuthHeaders(authState.token!)
        : <String, String>{};

    // 批次C：GestureDetector 无按压反馈 → Material+InkWell 水波纹
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () {
          // batch118-F1 与 actors_view 的 extra 契约对齐：路由解析端只读
          // extra['item']（MediaItem），personId/personName 键会被丢弃导致
          // 详情页回退时标题为空；personType 缺省时详情页用 _personDetail.type 兜底。
          final mediaItem = MediaItem(
            id: person.id,
            title: person.name,
            type: 'Person',
            thumbnailUrl: person.imageUrl,
          );
          context.push('/person/${person.id}', extra: {'item': mediaItem});
        },
        child: Column(
          children: [
            Expanded(
              child: ClipOval(
                child: PersonAvatarImage(
                  imageUrl: person.imageUrl,
                  httpHeaders: httpHeaders.isNotEmpty ? httpHeaders : null,
                  size: 80,
                  memCacheWidth: 240,
                ),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              person.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                  color: scheme.onSurface,
                  fontSize: 13,
                  fontWeight: FontWeight.w500),
            ),
          ],
        ),
      ),
    );
  }
}

class _HistoryChip extends StatelessWidget {
  const _HistoryChip(
      {required this.label, required this.onTap, required this.onRemove});
  final String label;
  final VoidCallback onTap;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: scheme.onSurface.withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: scheme.onSurface.withValues(alpha: 0.15)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(label,
                style: TextStyle(
                    color: scheme.onSurface.withValues(alpha: 0.8),
                    fontSize: 13)),
            const SizedBox(width: 6),
            GestureDetector(
              onTap: onRemove,
              child: Icon(Icons.close,
                  size: 14, color: scheme.onSurface.withValues(alpha: 0.5)),
            ),
          ],
        ),
      ),
    );
  }
}

class _ConfirmDialog extends StatelessWidget {
  const _ConfirmDialog(
      {required this.title, required this.message, required this.onConfirm});
  final String title;
  final String message;
  final VoidCallback onConfirm;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return AlertDialog(
      backgroundColor: scheme.surface,
      title: Text(title, style: TextStyle(color: scheme.onSurface)),
      content: Text(message,
          style: TextStyle(color: scheme.onSurface.withValues(alpha: 0.7))),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text('取消',
              style: TextStyle(color: scheme.onSurface.withValues(alpha: 0.7))),
        ),
        ElevatedButton(
          onPressed: onConfirm,
          style: ElevatedButton.styleFrom(backgroundColor: scheme.primary),
          child: Text('确定', style: TextStyle(color: scheme.onPrimary)),
        ),
      ],
    );
  }
}
