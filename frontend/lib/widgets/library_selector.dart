import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/models.dart';
import '../providers/providers.dart';
import '../providers/file_sources_provider.dart';
import '../providers/local_video_provider.dart';
import '../utils/app_preferences.dart' show FeedType;
import 'loading_state_card.dart';
import 'tv_focusable.dart';
import '../utils/constants.dart';
part 'library_selector_dialogs.dart';

/// 媒体库选择器作用域（PR #66）
///
/// 视频流和推荐可分别设置媒体库。
enum LibraryScope {
  /// 视频流：用于 feed（视频流页面）
  feed,

  /// 推荐：用于 recommend（推荐页面）
  recommend,
}

extension on LibraryScope {
  String get title {
    switch (this) {
      case LibraryScope.feed:
        return '视频流';
      case LibraryScope.recommend:
        return '推荐';
    }
  }
}

/// 媒体库选择器：居中弹窗，2列网格布局，多选模式
///
/// 参考 EmbyX 实现：
/// - 居中 Dialog 弹窗
/// - 2 列网格卡片布局
/// - 收藏夹入口（特殊卡片，仅视频流）
/// - 媒体库分组
/// - 多选模式：点击切换选中状态，确认后关闭弹窗
///
/// PR #66：通过 [scope] 区分视频流/推荐的媒体库
/// - scope=feed：操作 selectedLibraryIdsProvider，标记 feedLibraryConfigured
/// - scope=recommend：操作 recommendLibraryIdsProvider，标记 recommendLibraryConfigured
class LibrarySelector extends ConsumerStatefulWidget {
  const LibrarySelector({super.key, this.scope = LibraryScope.feed});

  /// 当前作用域（视频流 / 推荐）
  final LibraryScope scope;

  /// 显示媒体库选择器（居中弹窗）
  ///
  /// [scope] 决定操作哪个媒体库 provider
  static Future<void> show(
    BuildContext context, {
    LibraryScope scope = LibraryScope.feed,
  }) {
    return showDialog<Widget>(context: context,
      barrierColor: Colors.black.withValues(alpha: 0.6),
      builder: (_) => LibrarySelector(scope: scope),
    );
  }

  @override
  ConsumerState<LibrarySelector> createState() => _LibrarySelectorState();
}

class _LibrarySelectorState extends ConsumerState<LibrarySelector> {
  // 本地选中状态（确认前临时使用）
  Set<String> _localSelectedIds = {};
  // 是否选中收藏夹（确认前临时使用）
  bool _localIsFavorites = false;
  // 本地源临时选中（确认前临时使用）：null=未选本地源；''=全部本地；
  // 非空=仅该文件夹源 id。与收藏夹/服务器库互斥，确认按钮统一落库。
  String? _localSelectedSourceId;
  // P3 修复：本地选中只初始化一次——收藏夹模式切换会清空 _localSelectedIds，
  // 切回媒体库模式若再命中补选分支会把原选中静默替换为第一个库
  bool _localInitialized = false;

  @override
  void initState() {
    super.initState();
    // 本地源选择同步回显：StateNotifierProvider 状态可同步读取，避免首帧 build
    // 读到 null 被误判为服务器库模式而默认补选第一个服务器库。
    if (widget.scope == LibraryScope.feed) {
      _localSelectedSourceId = ref.read(localFeedSourceIdProvider);
    }
    // PR #67：打开弹窗时强制重载 libraryListProvider
    // 背景：libraryListProvider 之前某次加载失败（网络/401 等）会留下 error 状态
    //       且 Riverpod 不会自动重试 FutureProvider，导致 LibrarySelector
    //       永远显示「加载失败」。这里 invalidate 强制重跑，error 时给「重试」按钮
    // 修复：ref.invalidate 内部会访问 ProviderScope 容器（dependOnInheritedWidgetOfExactType），
    // 不能在 initState 中直接调用，否则触发断言。延迟到首帧后执行。
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref.invalidate(libraryListProvider);

      // 初始化收藏夹选中状态
      if (widget.scope == LibraryScope.feed) {
        final currentFeedType = ref.read(feedTypeProvider);
        setState(() {
          _localIsFavorites = currentFeedType == FeedType.favorites;
        });
      }

      // 监听选中 ID 变化，确保异步加载完成后更新本地状态
      // 修复：之前直接 ref.read 可能读到空 state（异步加载未完成）
      if (widget.scope == LibraryScope.feed) {
        ref.listenManual(selectedLibraryIdsProvider, (prev, next) {
          if (!mounted) return;
          if (next.isNotEmpty) {
            setState(() {
              _localSelectedIds = Set.from(next);
            });
          }
        });
        // 立即读取当前值（可能已经加载完成）
        final current = ref.read(selectedLibraryIdsProvider);
        if (current.isNotEmpty) {
          setState(() {
            _localSelectedIds = Set.from(current);
          });
        }
      } else {
        ref.listenManual(recommendLibraryIdsProvider, (prev, next) {
          if (!mounted) return;
          if (next.isNotEmpty) {
            setState(() {
              _localSelectedIds = Set.from(next);
            });
          }
        });
        // 立即读取当前值
        final current = ref.read(recommendLibraryIdsProvider);
        if (current.isNotEmpty) {
          setState(() {
            _localSelectedIds = Set.from(current);
          });
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final librariesAsync = ref.watch(libraryListProvider);
    final visibleLibraries = ref.watch(visibleLibraryListProvider);

    // 仅在首次 build 初始化本地选中状态，默认选中第一个库（仅非收藏夹模式）。
    // P3 修复：此后不再补选——收藏夹 onTap 会 clear _localSelectedIds，
    // 切回媒体库模式时原选中保持，不被静默替换为第一个库。
    if (!_localInitialized) {
      _localInitialized = true;
      // 未选本地源、非收藏夹时默认选中第一个服务器库；本地流模式下不补选
      if (!_localIsFavorites &&
          _localSelectedSourceId == null &&
          visibleLibraries.isNotEmpty) {
        _localSelectedIds.add(visibleLibraries.first.id);
      }
    }

    // 判断是否全选
    final allSelected = visibleLibraries.isNotEmpty &&
        _localSelectedIds.length >= visibleLibraries.length;

    return Dialog(
      backgroundColor: scheme.surface.withValues(alpha: 0.95),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 48),
      child: Container(
        constraints: BoxConstraints(
          maxWidth: 520,
          maxHeight: MediaQuery.of(context).size.height * 0.75,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // 标题栏
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 12, 8),
              child: Row(
                children: [
                  Icon(Icons.video_library, color: scheme.primary, size: 22),
                  const SizedBox(width: 10),
                  // 修复：标题在窄屏（竖屏手机）上会溢出 Row，用 Expanded 约束宽度并截断
                  Expanded(
                    child: Text(
                      _buildTitleText(),
                      style: TextStyle(
                        color: scheme.onSurface,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  // 全选/取消全选按钮；无可见服务器库时禁用（空转只会清空本地选择）
                  TextButton(
                    onPressed: visibleLibraries.isEmpty
                        ? null
                        : () {
                            setState(() {
                              if (allSelected) {
                                // 取消全选，只保留第一个
                                _localSelectedIds = visibleLibraries.isNotEmpty
                                    ? {visibleLibraries.first.id}
                                    : {};
                              } else {
                                // 全选
                                _localSelectedIds =
                                    visibleLibraries.map((lib) => lib.id).toSet();
                              }
                            });
                          },
                    child: Text(
                      allSelected ? '取消全选' : '全选',
                      style: TextStyle(
                        color: scheme.primary,
                        fontSize: 14,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: Icon(Icons.close,
                        color: scheme.onSurface.withValues(alpha: 0.6)),
                    tooltip: '关闭',
                  ),
                ],
              ),
            ),
            const Divider(height: 1, thickness: 1),
            // 内容区域
            Expanded(
              child: librariesAsync.when(
                loading: () => const Center(
                  child: LoadingStateCard(title: '加载中...'),
                ),
                // PR #67：error 分支增强——显示具体错误 + 重试按钮
                // 解决：libraryListProvider 之前失败后缓存 error 状态，
                //       旧实现只显示「加载失败」让用户无解
                error: (err, _) => Center(
                  child: Padding(
                    padding: const EdgeInsets.all(kSpacingXl),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.error_outline,
                          color: scheme.onSurface.withValues(alpha: 0.5),
                          size: 48,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          '加载失败',
                          style: TextStyle(
                            color: scheme.onSurface,
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          err.toString(),
                          textAlign: TextAlign.center,
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: scheme.onSurface.withValues(alpha: 0.6),
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(height: 16),
                        FilledButton.icon(
                          icon: const Icon(Icons.refresh, size: 18),
                          label: const Text('重试'),
                          style: FilledButton.styleFrom(
                            backgroundColor: scheme.primary,
                          ),
                          // 重试 = 重新 invalidate，强制重跑 FutureProvider
                          onPressed: () => ref.invalidate(libraryListProvider),
                        ),
                      ],
                    ),
                  ),
                ),
                data: (_) => _buildGridContent(
                  scheme,
                  visibleLibraries,
                  _localSelectedIds.toList(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // 构建标题文本
  String _buildTitleText() {
    final baseTitle = '选择媒体库 - ${widget.scope.title}';
    // 修复：优先判断收藏夹模式
    if (_localIsFavorites) {
      return '$baseTitle (收藏夹模式)';
    }
    // 媒体库模式
    if (_localSelectedIds.isEmpty) {
      return baseTitle;
    } else {
      return '$baseTitle (已选 ${_localSelectedIds.length} 个)';
    }
  }

  Widget _buildGridContent(
    ColorScheme scheme,
    List<Library> libraries,
    List<String> selectedIds,
  ) {
    // 注意：libraries 为空（本地模式或未连服务器）时不能 early return，
    // 否则会跳过下面的"本地媒体库"分区。改为始终渲染滚动内容。
    return SingleChildScrollView(
      padding: const EdgeInsets.all(kSpacingLg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          // 收藏夹模式（特殊卡片，仅视频流显示）
          if (widget.scope == LibraryScope.feed) ...[
            _buildSectionTitle(scheme, '收藏夹模式'),
            const SizedBox(height: 4),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: kSpacingXs),
              child: Text(
                '显示您收藏的影片、剧集和人物',
                style: TextStyle(
                  color: scheme.onSurface.withValues(alpha: 0.5),
                  fontSize: 12,
                ),
              ),
            ),
            const SizedBox(height: 12),
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1.2,
              children: [
                _buildLibraryCard(
                  scheme: scheme,
                  icon: Icons.favorite,
                  name: '收藏夹',
                  count: null,
                  isSelected: _localIsFavorites,
                  onTap: () {
                    setState(() {
                      _localIsFavorites = !_localIsFavorites;
                      // 互斥：选中收藏夹时清空媒体库选中与本地源选中
                      if (_localIsFavorites) {
                        _localSelectedIds.clear();
                        _localSelectedSourceId = null;
                      }
                    });
                  },
                  gradientColors: [
                    scheme.primary.withValues(alpha: 0.6),
                    scheme.primary.withValues(alpha: 0.2),
                  ],
                ),
                // 收藏类型筛选卡片
                _buildLibraryCard(
                  scheme: scheme,
                  icon: Icons.filter_list,
                  name: '类型筛选',
                  count: null,
                  isSelected: false,
                  onTap: () => _showFavoriteTypeFilter(context, scheme),
                  gradientColors: [
                    scheme.tertiary.withValues(alpha: 0.6),
                    scheme.tertiary.withValues(alpha: 0.2),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 20),
            // 分隔线
            Divider(
              height: 1,
              color: scheme.onSurface.withValues(alpha: 0.1),
            ),
            const SizedBox(height: 20),
          ],
          // 本地媒体库入口（特殊卡片）：仅视频流作用域展示
          //
          // 本地源选择只服务 feed（本地 PageView 按 sourceId 过滤）；推荐链路
          // 只读 recommendLibraryIdsProvider，不消费 localFeedSourceIdProvider。
          // 在推荐弹层展示本地分区等于写一个推荐不读的 provider（死选项），故隐藏。
          if (widget.scope == LibraryScope.feed) ...[
            _buildSectionTitle(scheme, '本地媒体库'),
            const SizedBox(height: 4),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: kSpacingXs),
              child: Text(
                '使用手机本地刮削后的视频，无需 Emby 服务器',
                style: TextStyle(
                  color: scheme.onSurface.withValues(alpha: 0.5),
                  fontSize: 12,
                ),
              ),
            ),
            const SizedBox(height: 12),
            Builder(builder: (_) {
              final localSources = ref.watch(fileSourcesProvider);
              final localVideos = ref.watch(localVideoProvider);
              // 回显临时选中的本地源（null=未选，''=全部本地，非空=文件夹源）
              final selectedLocal = _localSelectedSourceId;
              // 一次性按 sourceId 分组计数，避免每个源 O(n) 遍历
              // 计数口径与主 feed 本地流一致：已刮削条目 + 短视频（短视频不刮削，
              // 首帧兜底进主流）；其余未刮削不进主 feed，避免数量与流内内容对不上。
              final feedItems = localVideos.items
                  .where((it) =>
                      it.mediaType == 'short' ||
                      localVideos.scrapedMap.containsKey(it.pathHash))
                  .toList();
              final countBySource = <String, int>{};
              for (final it in feedItems) {
                countBySource[it.sourceId] = (countBySource[it.sourceId] ?? 0) + 1;
              }
              final cards = <Widget>[
                _buildLibraryCard(
                  scheme: scheme,
                  icon: Icons.smartphone,
                  name: '全部本地视频',
                  count: feedItems.length,
                  isSelected: selectedLocal == '',
                  onTap: () {
                    // 仅更新临时选中，与收藏夹/服务器库互斥；确认按钮统一落库
                    setState(() {
                      _localSelectedSourceId = '';
                      _localIsFavorites = false;
                      _localSelectedIds.clear();
                    });
                  },
                  gradientColors: [
                    Colors.teal.withValues(alpha: 0.6),
                    Colors.teal.withValues(alpha: 0.2),
                  ],
                ),
              ];
              for (final src in localSources) {
                final srcCount = countBySource[src.id] ?? 0;
                // 禁用源灰显且不可点：切到未启用的源只会进入空目录
                final disabled = !src.enabled;
                cards.add(_buildLibraryCard(
                  scheme: scheme,
                  icon: disabled ? Icons.folder_off : Icons.folder,
                  name: src.name,
                  count: srcCount,
                  isSelected: selectedLocal == src.id,
                  onTap: disabled
                      ? null
                      : () {
                          setState(() {
                            _localSelectedSourceId = src.id;
                            _localIsFavorites = false;
                            _localSelectedIds.clear();
                          });
                        },
                  gradientColors: disabled
                      ? [
                          Colors.grey.withValues(alpha: 0.3),
                          Colors.grey.withValues(alpha: 0.1),
                        ]
                      : [
                          Colors.green.withValues(alpha: 0.5),
                          Colors.green.withValues(alpha: 0.15),
                        ],
                ));
              }
              return GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 1.2,
                children: cards,
              );
            }),
            const SizedBox(height: 20),
            Divider(height: 1, color: scheme.onSurface.withValues(alpha: 0.1)),
            const SizedBox(height: 20),
          ],
          // 媒体库模式
          _buildSectionTitle(scheme, '服务器媒体库'),
          const SizedBox(height: 4),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: kSpacingXs),
            child: Text(
              '从服务器媒体库中选择内容',
              style: TextStyle(
                color: scheme.onSurface.withValues(alpha: 0.5),
                fontSize: 12,
              ),
            ),
          ),
          const SizedBox(height: 12),
          if (libraries.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: kSpacingMd),
              child: Text(
                '（未连接 Emby 服务器，无服务器媒体库）',
                style: TextStyle(color: scheme.onSurface.withValues(alpha: 0.4), fontSize: 12),
              ),
            )
          else
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 1.2,
            children: libraries.map((lib) {
              final isSelected =
                  !_localIsFavorites && _localSelectedIds.contains(lib.id);
              return _buildLibraryCard(
                scheme: scheme,
                icon: _getLibraryIcon(lib.type),
                name: lib.name,
                count: lib.itemCount,
                isSelected: isSelected,
                onTap: () {
                  // 多选模式：切换该库的选中状态，不关闭弹窗
                  setState(() {
                    // 互斥：点击媒体库时取消收藏夹选中
                    if (!_localIsFavorites &&
                        _localSelectedIds.contains(lib.id)) {
                      _localSelectedIds.remove(lib.id);
                      // 确保至少保留一个
                      if (_localSelectedIds.isEmpty) {
                        _localSelectedIds.add(lib.id);
                      }
                    } else {
                      // 点击媒体库时取消收藏夹选中与本地源选中
                      _localIsFavorites = false;
                      _localSelectedSourceId = null;
                      _localSelectedIds.add(lib.id);
                    }
                  });
                },
              );
            }).toList(),
          ),
          const SizedBox(height: 16),
          // 确认/取消按钮
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text(
                  '取消',
                  style:
                      TextStyle(color: scheme.onSurface.withValues(alpha: 0.6)),
                ),
              ),
              const SizedBox(width: 12),
              FilledButton(
                onPressed: (_localSelectedIds.isEmpty &&
                        !_localIsFavorites &&
                        _localSelectedSourceId == null)
                    ? null
                    : () {
                        // PR #66：根据 scope 写到对应 provider
                        if (widget.scope == LibraryScope.feed) {
                          if (_localSelectedSourceId != null) {
                            // 选本地源：清服务器库/收藏夹选择，写入本地源 id
                            // （''=全部本地，非空=文件夹源）
                            ref
                                .read(feedTypeProvider.notifier)
                                .setType(FeedType.latest);
                            ref
                                .read(selectedLibraryIdsProvider.notifier)
                                .setLibraries([]);
                            ref
                                .read(localFeedSourceIdProvider.notifier)
                                .set(_localSelectedSourceId);
                          } else if (_localIsFavorites) {
                            // 选中收藏夹：清掉本地源选择，设置 feedType 为 favorites
                            ref
                                .read(localFeedSourceIdProvider.notifier)
                                .set(null);
                            ref
                                .read(feedTypeProvider.notifier)
                                .setType(FeedType.favorites);
                          } else {
                            // 选中服务器库：清掉本地源选择，避免主 feed 仍被本地流拦截
                            ref
                                .read(localFeedSourceIdProvider.notifier)
                                .set(null);
                            // 修复：先切换 feedType，再设置媒体库
                            // 避免 selectedLibraryIds 变化时 feedType 还是 favorites 导致状态不一致
                            final currentFeedType = ref.read(feedTypeProvider);
                            if (currentFeedType == FeedType.favorites) {
                              ref
                                  .read(feedTypeProvider.notifier)
                                  .setType(FeedType.latest);
                            }
                            // 选中媒体库：设置选中的媒体库 ID
                            // selectedLibraryIds 变化会自动触发 refresh()
                            ref
                                .read(selectedLibraryIdsProvider.notifier)
                                .setLibraries(_localSelectedIds.toList());
                          }
                          ref
                              .read(feedLibraryConfiguredProvider.notifier)
                              .set(true);
                        } else {
                          ref
                              .read(recommendLibraryIdsProvider.notifier)
                              .setLibraries(_localSelectedIds.toList());
                          ref
                              .read(recommendLibraryConfiguredProvider.notifier)
                              .set(true);
                        }
                        Navigator.of(context).pop();
                      },
                child: const Text('确认'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // 分组标题
  Widget _buildSectionTitle(ColorScheme scheme, String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: kSpacingXs),
      child: Text(
        title,
        style: TextStyle(
          color: scheme.onSurface.withValues(alpha: 0.5),
          fontSize: 12,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.5,
        ),
      ),
    );
  }

  // 单个媒体库卡片
  Widget _buildLibraryCard({
    required ColorScheme scheme,
    required IconData icon,
    required String name,
    required int? count,
    required bool isSelected,
    VoidCallback? onTap,
    List<Color>? gradientColors,
  }) {
    final bgGradient = gradientColors ??
        [
          scheme.primary.withValues(alpha: isSelected ? 0.25 : 0.15),
          scheme.primary.withValues(alpha: isSelected ? 0.1 : 0.05),
        ];

    return TvFocusable(
      onTap: onTap,
      borderRadius: 12,
      borderWidth: isSelected ? 2 : 1,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: bgGradient,
          ),
          border: isSelected
              ? Border.all(color: scheme.primary, width: 2)
              : Border.all(
                  color: scheme.onSurface.withValues(alpha: 0.1), width: 1),
        ),
        padding: const EdgeInsets.all(14),
        child: Stack(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // 图标
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: isSelected
                        ? scheme.primary
                        : scheme.onSurface.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    icon,
                    color: isSelected
                        ? scheme.onPrimary
                        : scheme.onSurface.withValues(alpha: 0.7),
                    size: 20,
                  ),
                ),
                // 名称 + 数量
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: isSelected ? scheme.primary : scheme.onSurface,
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    if (count != null)
                      Text(
                        '$count 个视频',
                        style: TextStyle(
                          color: scheme.onSurface.withValues(alpha: 0.5),
                          fontSize: 11,
                        ),
                      ),
                  ],
                ),
              ],
            ),
            // 右上角勾选标记
            if (isSelected)
              Positioned(
                right: 0,
                top: 0,
                child: Container(
                  width: 22,
                  height: 22,
                  decoration: BoxDecoration(
                    color: scheme.primary,
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: const Icon(
                    Icons.check,
                    color: Colors.white,
                    size: 14,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  // 根据媒体库类型获取图标
  IconData _getLibraryIcon(String type) {
    switch (type.toLowerCase()) {
      case 'movies':
      case 'movie':
        return Icons.movie;
      case 'tvshows':
        return Icons.tv;
      case 'music':
        return Icons.music_note;
      case 'musicvideos':
        return Icons.music_video;
      case 'boxsets':
        return Icons.collections;
      case 'playlists':
        return Icons.playlist_play;
      default:
        return Icons.folder;
    }
  }

  // 显示收藏类型筛选弹窗
  void _showFavoriteTypeFilter(BuildContext context, ColorScheme scheme) {
    showDialog<Widget>(context: context,
      builder: (context) => Consumer(
        builder: (context, ref, _) {
          return _FavoriteTypeFilterDialog(scheme: scheme);
        },
      ),
    );
  }
}

// 收藏类型筛选弹窗（带数量显示）
