// 「添加到歌单」Bottom Sheet
//
// 列出现有歌单，点选即加入；可新建歌单并加入。

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/audio_models.dart';
import '../../providers/playlists_provider.dart';
import '../../utils/constants.dart';

/// 弹出「添加到歌单」底部弹层。
///
/// 不需要外部 `ref`：弹层内部是 `ConsumerWidget`，自己通过 `ref.watch/read`
/// 取歌单数据（早先多传了一个没人用的 ref 参数）。
Future<void> showAddToPlaylistSheet(
    BuildContext context, AudioSong song) async {
  await showModalBottomSheet<void>(
    context: context,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
    ),
    builder: (_) => _AddSheet(song: song),
  );
}

class _AddSheet extends ConsumerWidget {
  const _AddSheet({required this.song});
  final AudioSong song;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final playlists = ref.watch(playlistsProvider);
    final scheme = Theme.of(context).colorScheme;
    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Padding(
            padding: EdgeInsets.all(kSpacingLg),
            child: Text('添加到歌单',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          ),
          ListTile(
            leading: const Icon(Icons.add),
            title: const Text('新建歌单'),
            onTap: () async {
              // P3 修复：歌单名经 onChanged 收集、不创建 TextEditingController——
              // controller 若在 dialog 关闭后立即 dispose，退场动画期间 TextField
              // 仍在引用它会崩溃；此方案无 controller，从根上消除泄漏与时机问题
              var name = '';
              final ok = await showDialog<bool>(
                context: context,
                builder: (_) => AlertDialog(
                  title: const Text('新建歌单'),
                  content: TextField(
                    onChanged: (v) => name = v,
                    autofocus: true,
                    decoration: const InputDecoration(labelText: '歌单名称'),
                  ),
                  actions: [
                    TextButton(
                        onPressed: () => Navigator.pop(context, false),
                        child: const Text('取消')),
                    TextButton(
                        onPressed: () => Navigator.pop(context, true),
                        child: const Text('创建')),
                  ],
                ),
              );
              if (ok == true && name.trim().isNotEmpty) {
                final pl = await ref
                    .read(playlistsProvider.notifier)
                    .create(name);
                await ref
                    .read(playlistsProvider.notifier)
                    .addSong(pl.id, song);
                if (context.mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('已加入「${pl.name}」')));
                }
              }
            },
          ),
          const Divider(),
          if (playlists.isEmpty)
            Padding(
              padding: const EdgeInsets.all(kSpacingXl),
              child: Text('还没有歌单，先新建一个',
                  style: TextStyle(color: scheme.onSurfaceVariant)),
            ),
          ...playlists.map((pl) {
            final already = pl.songs.any((s) => s.id == song.id);
            return ListTile(
              leading: const Icon(Icons.queue_music),
              title: Text(pl.name),
              subtitle: Text(already ? '已在歌单中' : '${pl.songs.length} 首'),
              trailing: already
                  ? const Icon(Icons.check, color: Colors.green)
                  : null,
              onTap: already
                  ? null
                  : () async {
                      await ref
                          .read(playlistsProvider.notifier)
                          .addSong(pl.id, song);
                      if (context.mounted) {
                        Navigator.pop(context);
                        ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('已加入「${pl.name}」')));
                      }
                    },
            );
          }),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}
