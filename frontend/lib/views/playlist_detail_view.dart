// 歌单详情页（PRD #21）
//
// 展示歌单内歌曲，支持播放全部、删歌、清空。

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/playlists_provider.dart';
import '../providers/synology_playback_provider.dart';
import '../widgets/empty_state_card.dart';
import '../widgets/error_state_card.dart';
import '../utils/constants.dart';

class PlaylistDetailView extends ConsumerWidget {
  const PlaylistDetailView({required this.playlistId, super.key});
  final String playlistId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final list = ref.watch(playlistsProvider);
    final pl = list.where((p) => p.id == playlistId).firstOrNull;
    if (pl == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('歌单')),
        body: const ErrorStateCard(title: '歌单不存在或已删除'),
      );
    }
    return Scaffold(
      appBar: AppBar(
        title: Text(pl.name),
        actions: [
          if (pl.songs.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.delete_sweep),
              tooltip: '清空歌单',
              onPressed: () async {
                final ok = await showDialog<bool>(
                  context: context,
                  builder: (_) => AlertDialog(
                    title: const Text('清空歌单'),
                    content: const Text('确定清空歌单内全部歌曲？'),
                    actions: [
                      TextButton(
                          onPressed: () => Navigator.pop(context, false),
                          child: const Text('取消')),
                      TextButton(
                          onPressed: () => Navigator.pop(context, true),
                          child: const Text('清空')),
                    ],
                  ),
                );
                if (ok == true) {
                  await ref
                      .read(playlistsProvider.notifier)
                      .clearSongs(pl.id);
                }
              },
            ),
        ],
      ),
      floatingActionButton: pl.songs.isEmpty
          ? null
          : FloatingActionButton.extended(
              icon: const Icon(Icons.play_arrow),
              label: Text('播放全部 (${pl.songs.length})'),
              onPressed: () => ref
                  .read(synologyPlaybackProvider.notifier)
                  .playQueue(pl.songs, 0),
            ),
      body: pl.songs.isEmpty
          ? const EmptyStateCard(
              icon: Icons.queue_music,
              title: '歌单为空',
              subtitle: '去歌曲列表把歌曲加入歌单',
            )
          : ReorderableListView(
              padding: const EdgeInsets.symmetric(vertical: kSpacingSm),
              onReorderItem: (int oldIndex, int newIndex) => ref
                  .read(playlistsProvider.notifier)
                  .reorderSongs(pl.id, oldIndex, newIndex),
              children: [
                for (int i = 0; i < pl.songs.length; i++)
                  Column(
                    // 键只用「歌单 + 歌曲」稳定组合，不含下标：
                    // 带下标会让重排后每个条目都变成新 key，拖拽落位动画
                    // 与条目状态无法跟随移动。歌单内按 songId 去重，键必唯一。
                    key: ValueKey('${pl.id}_${pl.songs[i].id}'),
                    children: [
                      ListTile(
                        title: Text(pl.songs[i].title,
                            maxLines: 1, overflow: TextOverflow.ellipsis),
                        subtitle: Text(pl.songs[i].artistDisplay,
                            maxLines: 1, overflow: TextOverflow.ellipsis),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.remove_circle_outline),
                              tooltip: '移出歌单',
                              onPressed: () => ref
                                  .read(playlistsProvider.notifier)
                                  .removeSong(pl.id, pl.songs[i].id),
                            ),
                            Icon(Icons.drag_handle, color: scheme.onSurfaceVariant),
                          ],
                        ),
                        onTap: () => ref
                            .read(synologyPlaybackProvider.notifier)
                            .playQueue(pl.songs, i),
                      ),
                      const Divider(height: 1),
                    ],
                  ),
              ],
            ),
    );
  }
}
