// 个人中心页面（PRD：头像入口 → 个人中心）
//
// 展示：用户信息、NAS 连接状态、媒体库统计、最近播放、设置入口、退出登录

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../providers/recent_playbacks_provider.dart';
import '../providers/synology_auth_provider.dart';
import '../providers/synology_music_provider.dart';
import '../providers/synology_playback_provider.dart';
import 'account_switch_sheet.dart';
import '../utils/constants.dart';
import '../utils/colors.dart';
import '../utils/auth_actions.dart';
import '../utils/logger.dart';

class ProfileView extends ConsumerWidget {
  const ProfileView({super.key, this.showBackButton = true});

  /// P3 修复：Tab 页内（MainView）不显示返回箭头——`context.go('/')` 会重建
  /// MainView 使 `_currentIndex` 归 0，用户从「我的」Tab 被弹回首页 Tab；
  /// 作为独立路由页（/profile）时仍保留返回按钮
  final bool showBackButton;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(synologyAuthProvider);
    final music = ref.watch(synologyMusicProvider);
    final recentPlaybacks = ref.watch(recentPlaybacksProvider);
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('个人中心'),
        leading: showBackButton
            ? IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: () => context.go('/'),
                tooltip: '返回',
              )
            : null,
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(kSpacingLg),
          children: [
            // 用户信息卡片
            _buildUserCard(auth, scheme),
            const SizedBox(height: 16),
            // 媒体库统计
            _buildStatsCard(music, scheme),
            const SizedBox(height: 16),
            // 最近播放
            if (recentPlaybacks.isNotEmpty) ...[
              _buildSectionTitle('最近播放', scheme),
              const SizedBox(height: 8),
              ...recentPlaybacks.take(5).map((r) => ListTile(
                    leading: CircleAvatar(
                      backgroundColor: scheme.primaryContainer,
                      child: Icon(Icons.music_note,
                          size: 18, color: scheme.onPrimaryContainer),
                    ),
                    title: Text(r.title,
                        maxLines: 1, overflow: TextOverflow.ellipsis),
                    subtitle: Text(r.subtitle,
                        maxLines: 1, overflow: TextOverflow.ellipsis),
                    trailing: const Icon(Icons.play_arrow, size: 20),
                    onTap: () {
                      final songs = ref.read(synologyMusicProvider).songs;
                      final match =
                          songs.where((s) => s.id == r.mediaId).toList();
                      if (match.isNotEmpty) {
                        ref
                            .read(synologyPlaybackProvider.notifier)
                            .playQueue(match, 0);
                      }
                    },
                  )),
              const SizedBox(height: 16),
            ],
            // 设置入口（服务器管理已移至登录页「服务器与账户 → 服务器管理」统一管理，
            // 个人中心不再保留该入口；已登录界面的服务器管理以登录页形态为准）
            _buildMenuTile(
              icon: Icons.settings,
              title: '设置',
              subtitle: '服务模式、外观',
              onTap: () => context.go('/settings'),
            ),
            // 下载管理入口
            _buildMenuTile(
              icon: Icons.download_for_offline,
              title: '下载管理',
              subtitle: '离线下载、下载队列、已下载歌曲',
              onTap: () => context.push('/downloads'),
            ),
            // 切换账号入口：仅群晖已登录时渲染，避免未登录点开空群晖弹窗
            if (auth.isLoggedIn)
              _buildMenuTile(
                icon: Icons.switch_account,
                title: '切换账号',
                subtitle: '多账号快速切换、添加/删除账号',
                onTap: () => showAccountSwitchSheet(context, ref),
              ),
            // 我的歌单入口
            _buildMenuTile(
              icon: Icons.queue_music,
              title: '我的歌单',
              subtitle: '本地歌单管理、歌曲加入歌单',
              onTap: () => context.push('/playlists'),
            ),
            // 均衡器入口
            _buildMenuTile(
              icon: Icons.equalizer,
              title: '均衡器',
              subtitle: '10 段音效、8 种预设（Android）',
              onTap: () => context.push('/equalizer'),
            ),
            // 播放统计入口
            _buildMenuTile(
              icon: Icons.bar_chart,
              title: '播放统计',
              subtitle: '听歌时长、热门歌曲/艺术家/专辑',
              onTap: () => context.push('/play-stats'),
            ),
            // 数据备份入口
            _buildMenuTile(
              icon: Icons.backup_table,
              title: '备份与恢复',
              subtitle: '收藏 JSON、歌单 M3U 导入导出',
              onTap: () => context.push('/data-backup'),
            ),
            const SizedBox(height: 16),
            // 退出登录
            if (auth.isLoggedIn)
              OutlinedButton.icon(
                onPressed: () => _showLogoutConfirm(context, ref),
                icon: const Icon(Icons.logout),
                label: const Text('退出全部账号'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: scheme.error,
                  side: BorderSide(color: scheme.error.withValues(alpha: 0.5)),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildUserCard(SynologyAuthState auth, ColorScheme scheme) {
    final account = auth.account ?? '未登录';
    final initial = account.isNotEmpty ? account[0].toUpperCase() : '?';
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            scheme.primary.withValues(alpha: 0.15),
            scheme.secondary.withValues(alpha: 0.1),
          ],
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 32,
            backgroundColor: scheme.primary,
            child: Text(initial,
                style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w700,
                    color: scheme.onPrimary)),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(account,
                    style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: scheme.onSurface)),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color:
                            auth.isLoggedIn ? successColor(scheme.brightness) : scheme.onSurfaceVariant,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      auth.isLoggedIn ? 'NAS 已连接' : 'NAS 未连接',
                      style: TextStyle(
                          fontSize: 13, color: scheme.onSurfaceVariant),
                    ),
                  ],
                ),
                if (auth.serverUrl != null) ...[
                  const SizedBox(height: 2),
                  Text(auth.serverUrl!,
                      style: TextStyle(
                          fontSize: 12, color: scheme.onSurfaceVariant)),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsCard(SynologyMusicState music, ColorScheme scheme) {
    final stats = [
      _StatItem(icon: Icons.music_note, label: '歌曲', value: music.songs.length),
      _StatItem(icon: Icons.album, label: '专辑', value: music.albums.length),
      _StatItem(icon: Icons.person, label: '歌手', value: music.artists.length),
      _StatItem(
          icon: Icons.playlist_play,
          label: '歌单',
          value: music.playlists.length),
    ];
    return Container(
      padding: const EdgeInsets.symmetric(vertical: kSpacingLg),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: stats
            .map((s) => Column(
                  children: [
                    Icon(s.icon, size: 22, color: scheme.primary),
                    const SizedBox(height: 6),
                    Text('${s.value}',
                        style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: scheme.onSurface)),
                    Text(s.label,
                        style: TextStyle(
                            fontSize: 12, color: scheme.onSurfaceVariant)),
                  ],
                ))
            .toList(),
      ),
    );
  }

  Widget _buildSectionTitle(String title, ColorScheme scheme) {
    return Text(title,
        style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w700,
            color: scheme.onSurface));
  }

  Widget _buildMenuTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: kSpacingSm),
      child: ListTile(
        leading: Icon(icon),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }

  void _showLogoutConfirm(BuildContext context, WidgetRef ref) {
    showDialog<Widget>(context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('退出登录'),
        content: const Text('确定要退出全部账号吗？将同时退出群晖音乐与视频服务器账号。'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(ctx);
              // 退出全部账号（群晖 + Emby）：await 确保完成后守卫才跳转，
              // 失败给出反馈，与设置页退出口径一致。
              final messenger = ScaffoldMessenger.of(context);
              try {
                await logoutAllAccounts(ref);
                if (context.mounted) {
                  messenger.showSnackBar(const SnackBar(content: Text('已退出登录')));
                }
              } catch (e) {
                AppLogger.error('退出登录失败', error: e);
                if (context.mounted) {
                  messenger.showSnackBar(SnackBar(content: Text('退出失败：$e')));
                }
              }
            },
            child: Text('退出',
                style: TextStyle(color: Theme.of(context).colorScheme.error)),
          ),
        ],
      ),
    );
  }
}

class _StatItem {
  const _StatItem(
      {required this.icon, required this.label, required this.value});
  final IconData icon;
  final String label;
  final int value;
}
