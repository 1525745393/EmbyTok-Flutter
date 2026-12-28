// 跨台在线台切换 Bottom Sheet（阶段3 #171，口径①：单台展示 + 在线台快捷切换）
//
// 只列出注册表中处于在线状态的服务器条目（在线在前、按最近使用倒序），
// 点选复用编排层 [switchRegistryServer]：已在线直切槽，未在线回退凭据登录，
// 成功后更新激活态并联动视频/音乐模式。内容区仍只渲染目标台，不做跨台聚合。
//
// 入口并进两侧既有顶栏（视频 Feed 功能按钮行、音乐标题栏），仅在在线台 ≥2
// 时出现；未在线台的登录/添加仍走服务器管理页与登录页。

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/auth_provider.dart';
import '../providers/server_registry_provider.dart';
import '../providers/service_mode_provider.dart';
import '../providers/synology_auth_provider.dart';
import '../utils/logger.dart';
import 'server_switch_helpers.dart';

/// 切台清单条目：注册表配置 + 是否为当前激活台。
class SwitchableServer {
  const SwitchableServer({required this.server, required this.isActive});

  final ServerProfile server;
  final bool isActive;
}

/// 在线可切换清单：watch 注册表 + 双认证态，复用 helper 的在线判定与排序口径。
final switchableServersProvider = Provider<List<SwitchableServer>>((ref) {
  final servers = ref.watch(serverRegistryProvider);
  final activeId = ref.watch(activeServerIdProvider);
  final auth = ref.watch(authProvider);
  final synoAuth = ref.watch(synologyAuthProvider);
  final videoOnline = ref.read(authProvider.notifier).isSessionOnline;
  final synoOnline = ref.read(synologyAuthProvider.notifier).isSessionOnline;

  bool onlineOf(ServerProfile s) => isRegistryServerOnline(
        s,
        auth,
        videoOnline,
        synoAuth,
        isSynoSessionOnline: synoOnline,
      );

  // 按当前服务模式过滤归属：视频视图只列视频归属在线台，音乐视图只列音乐归属在线台，
  // 避免跨模式误切（归属与类型正交，归属决定进入的首页模式）。
  final mode = ref.watch(serviceModeProvider);
  final online = servers.where((s) => s.service == mode && onlineOf(s)).toList()
    ..sort((a, b) => b.lastUsed.compareTo(a.lastUsed));

  return [
    for (final s in online)
      SwitchableServer(server: s, isActive: s.id == activeId),
  ];
});

IconData _kindIcon(ServerKind kind) => kind == ServerKind.synology
    ? Icons.library_music_outlined
    : Icons.movie_outlined;

/// 弹出跨台在线台切换 sheet。
Future<void> showServerSwitchSheet(
  BuildContext context,
  WidgetRef ref,
) async {
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
    ),
    builder: (_) => const _ServerSwitchSheet(),
  );
}

class _ServerSwitchSheet extends ConsumerStatefulWidget {
  const _ServerSwitchSheet();

  @override
  ConsumerState<_ServerSwitchSheet> createState() => _ServerSwitchSheetState();
}

class _ServerSwitchSheetState extends ConsumerState<_ServerSwitchSheet> {
  bool _switching = false;

  Future<void> _onTap(ServerProfile server) async {
    if (_switching) return;
    setState(() => _switching = true);
    final messenger = ScaffoldMessenger.of(context);
    final storage = ref.read(secureStorageProvider);
    try {
      final outcome = await switchRegistryServer(
        ref,
        server,
        storage,
        requestOtp: () => showSynologyOtpDialog(context),
      );
      messenger.clearSnackBars();
      if (outcome == ServerSwitchOutcome.missingPassword) {
        messenger.showSnackBar(
          const SnackBar(content: Text('未保存该服务器的密码，请编辑后重试')),
        );
        return;
      }
      if (mounted) Navigator.pop(context);
      messenger.showSnackBar(SnackBar(content: Text('已切换到「${server.name}」')));
    } catch (e, st) {
      AppLogger.error('切换服务器失败', error: e, stackTrace: st);
      if (mounted) {
        messenger.clearSnackBars();
        messenger.showSnackBar(SnackBar(content: Text('切换失败：$e')));
      }
    } finally {
      if (mounted) setState(() => _switching = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final items = ref.watch(switchableServersProvider);
    final scheme = Theme.of(context).colorScheme;

    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text('切换服务器',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          ),
          if (items.isEmpty)
            Padding(
              padding: const EdgeInsets.all(24),
              child: Text('当前没有可切换的在线台',
                  style: TextStyle(color: scheme.onSurfaceVariant)),
            )
          else
            ...items.map((item) {
              final server = item.server;
              return ListTile(
                leading: Icon(_kindIcon(server.kind), color: scheme.primary),
                title: Text(
                  server.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                subtitle: Text(
                  '${server.kind.label} · ${server.resolveUrl()}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                trailing: item.isActive
                    ? const Text('当前',
                        style: TextStyle(color: Colors.green, fontSize: 12))
                    : null,
                enabled: !item.isActive && !_switching,
                onTap: item.isActive ? null : () => _onTap(server),
              );
            }),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}
