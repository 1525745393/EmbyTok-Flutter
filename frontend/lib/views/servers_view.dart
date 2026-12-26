// 服务器管理页：多服务器统一控制台
//
// - 列出所有已添加服务器（类型 / 名称 / 地址 / 状态 / 默认角标）
// - 点击行：切换为激活服务器（用保存的凭据自动登录）
// - 添加 / 编辑：地址、内外网地址、网络模式、用户名、密码（可选记住）
// - 删除（确认弹窗）、设为默认
//
// 设计参考：Yamby / AudioDock —— 集中管理，列表 + 编辑表单。

import 'package:flutter/material.dart';
import '../utils/colors.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/auth_provider.dart';
import '../providers/server_registry_provider.dart';
import '../providers/service_mode_provider.dart';
import '../providers/synology_auth_provider.dart';
import '../utils/logger.dart';
import '../utils/constants.dart';
import 'server_switch_helpers.dart';
import 'account_bridge.dart';

class ServersView extends ConsumerStatefulWidget {
  const ServersView({super.key});

  @override
  ConsumerState<ServersView> createState() => _ServersViewState();
}

class _ServersViewState extends ConsumerState<ServersView> {
  /// P3 修复（审查报告未闭合候选）：服务器切换进行中标志——快速连点两行会
  /// 并发执行两套 logout/login，互相覆盖 sid/token 且提示错乱；切换期间列表行
  /// 禁用。所有早退出口经 finally 复位。
  bool _switching = false;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final servers = ref.watch(serverRegistryProvider);
    final activeId = ref.watch(activeServerIdProvider);
    final auth = ref.watch(authProvider);
    final synoAuth = ref.watch(synologyAuthProvider);
    final isVideoOnline = ref.read(authProvider.notifier).isSessionOnline;
    final isSynoOnline =
        ref.read(synologyAuthProvider.notifier).isSessionOnline;

    bool onlineOf(ServerProfile s) => isRegistryServerOnline(
        s, auth, isVideoOnline, synoAuth,
        isSynoSessionOnline: isSynoOnline);
    // 在线置顶：在线在前（最近使用倒序），未登录在后保持原序
    final sorted = sortServersByOnline(servers, onlineOf);

    return Scaffold(
      backgroundColor: scheme.surface,
      appBar: AppBar(
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
        title: const Text('服务器管理'),
      ),
      body: servers.isEmpty
          ? _buildEmpty(scheme)
          : ListView(
              padding: EdgeInsets.fromLTRB(kSpacingLg, kSpacingSm, kSpacingLg, kSpacingXl + MediaQuery.paddingOf(context).bottom),
              children: [
                for (final server in sorted)
                  _ServerCard(
                    server: server,
                    active: server.id == activeId,
                    isLoggedIn: onlineOf(server),
                    onTap: _switching
                        ? null
                        : () => _switchServer(context, ref, server),
                    onToggleOnline: _switching
                        ? null
                        : (value) => _toggleOnline(context, ref, server, value),
                    onEdit: _switching
                        ? null
                        : () => _showEditSheet(context, ref, server: server),
                    onDelete: _switching
                        ? null
                        : () => _confirmDelete(context, ref, server),
                    onSetDefault: _switching
                        ? null
                        : () =>
                            ref.read(serverRegistryProvider.notifier).setDefault(server.id),
                  ),
              ],
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showEditSheet(context, ref),
        icon: const Icon(Icons.add),
        label: const Text('添加服务器'),
      ),
    );
  }

  /// 在线开关：取消勾选 = 登出该台会话（仅清会话 token/sid，保留保存的密码/sid）；
  /// 勾选保持在线——已在线无操作，未登录不自动登录（点行切换凭据登录）。
  Future<void> _toggleOnline(
    BuildContext context,
    WidgetRef ref,
    ServerProfile server,
    bool? value,
  ) async {
    if (value == true) return;
    final messenger = ScaffoldMessenger.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('登出服务器'),
        content: Text(
            '确定登出「${server.name}」吗？\n将清除当前会话，保存的密码保留，下次可重新登录。'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('取消'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('登出'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await logoutRegistrySession(ref, server);
    if (context.mounted) {
      messenger.clearSnackBars();
      messenger.showSnackBar(SnackBar(content: Text('已登出「${server.name}」')));
    }
  }

  /// 切换激活服务器：用保存的凭据自动登录
  Future<void> _switchServer(
    BuildContext context,
    WidgetRef ref,
    ServerProfile server,
  ) async {
    // P3 修复（审查报告未闭合候选）：防重入——切换进行中再次点行直接忽略
    if (_switching) return;
    _switching = true;
    try {
      await _doSwitchServer(context, ref, server);
    } finally {
      _switching = false;
    }
  }

  /// 实际的切换登录流程（由 [_switchServer] 加锁后调用）
  Future<void> _doSwitchServer(
    BuildContext context,
    WidgetRef ref,
    ServerProfile server,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    final secureStorage = ref.read(secureStorageProvider);

    try {
      // 编排收敛到 server_switch_helpers.switchRegistryServer：
      // 先登录目标成功，再更新激活态与服务模式联动；对端会话保留，目标失败时不动。
      final outcome = await switchRegistryServer(
        ref,
        server,
        secureStorage,
        requestOtp: () => showSynologyOtpDialog(context),
      );
      if (outcome == ServerSwitchOutcome.missingPassword) {
        messenger.clearSnackBars();
        messenger.showSnackBar(const SnackBar(
            content: Text('未保存该服务器的密码，请编辑后重试')));
        return;
      }
      messenger.clearSnackBars();
      messenger.showSnackBar(
        SnackBar(content: Text('已切换到「${server.name}」')));
    } catch (e, st) {
      AppLogger.error('切换服务器失败', error: e, stackTrace: st);
      if (context.mounted) {
        messenger.clearSnackBars();
        messenger.showSnackBar(SnackBar(content: Text('切换失败：$e')));
      }
    }
  }

  Widget _buildEmpty(ColorScheme scheme) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.dns_outlined, size: 64, color: scheme.onSurfaceVariant),
          const SizedBox(height: 16),
          Text(
            '还没有配置服务器',
            style: TextStyle(fontSize: 16, color: scheme.onSurface),
          ),
          const SizedBox(height: 8),
          Text(
            '点击右下角「添加服务器」，配置 Emby / 群晖音乐等数据源',
            style: TextStyle(fontSize: 13, color: scheme.onSurfaceVariant),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  /// 添加 / 编辑服务器表单（底部弹层）
  Future<void> _showEditSheet(
    BuildContext context,
    WidgetRef ref, {
    ServerProfile? server,
  }) async {
    final scheme = Theme.of(context).colorScheme;
    final isEdit = server != null;
    // 输入值经 onChanged 收集到局部变量，不创建 TextEditingController——
    // bottom sheet 在 pop 时即完成 Future，退场动画期间 TextField 仍引用
    // controller，此时 dispose 会崩溃；无 controller 从根上消除泄漏与时机问题
    // （口径同账号切换 sheet / OTP 对话框）。
    var name = server?.name ?? '';
    var url = server?.url ?? '';
    var internal = server?.internalUrl ?? '';
    var external = server?.externalUrl ?? '';
    var username = server?.username ?? '';
    var password = '';
    var kind = server?.kind ?? ServerKind.emby;
    // 服务归属与类型正交、可独立修改；新增时默认跟随类型，编辑保留原值。
    var service = server?.service ?? defaultServiceForKind(kind);
    var networkMode = server?.networkMode ?? NetworkMode.auto;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: scheme.surface,
      builder: (sheetContext) => StatefulBuilder(
        builder: (sheetContext, setSheetState) {
          return Padding(
            padding: EdgeInsets.only(
              left: 20,
              right: 20,
              top: 16,
              bottom: MediaQuery.of(sheetContext).viewInsets.bottom + 24,
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isEdit ? '编辑服务器' : '添加服务器',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: scheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: 16),
                  // 类型选择（编辑时不可改类型）
                  if (!isEdit)
                    SegmentedButton<ServerKind>(
                      segments: [
                        for (final k in ServerKind.values)
                          ButtonSegment(
                            value: k,
                            label: Text(k.label),
                            icon: Icon(
                              k == ServerKind.synology
                                  ? Icons.library_music_outlined
                                  : Icons.movie_outlined,
                              size: 15,
                            ),
                          ),
                      ],
                      selected: {kind},
                      showSelectedIcon: false,
                      onSelectionChanged: (s) => setSheetState(() {
                        kind = s.first;
                        // 类型切换后归属默认跟随类型；用户仍可在下方独立改回。
                        service = defaultServiceForKind(kind);
                      }),
                    ),
                  if (!isEdit) const SizedBox(height: 14),
                  // 服务归属（视频服务 / 音乐服务），与类型正交、可独立修改
                  Text(
                    '服务归属',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 6),
                  SegmentedButton<AppServiceMode>(
                    segments: [
                      for (final m in AppServiceMode.values)
                        ButtonSegment(
                          value: m,
                          label: Text(m.label),
                          icon: Icon(m.icon, size: 15),
                        ),
                    ],
                    selected: {service},
                    showSelectedIcon: false,
                    onSelectionChanged: (s) =>
                        setSheetState(() => service = s.first),
                  ),
                  const SizedBox(height: 14),
                  _field(scheme, '名称（如：家里的 Emby）', Icons.label_outline,
                      initialValue: name, onChanged: (v) => name = v),
                  const SizedBox(height: 10),
                  _field(scheme, '服务器地址（必填）', Icons.dns_outlined,
                      initialValue: url, onChanged: (v) => url = v),
                  const SizedBox(height: 10),
                  _field(scheme, '用户名（必填）', Icons.person_outline,
                      initialValue: username, onChanged: (v) => username = v),
                  const SizedBox(height: 10),
                  _field(
                    scheme,
                    isEdit ? '密码（留空则不修改）' : '密码（可选，用于快速切换）',
                    Icons.lock_outline,
                    initialValue: password,
                    obscure: true,
                    onChanged: (v) => password = v,
                  ),
                  const SizedBox(height: 14),
                  // 内外网地址与网络模式（智能切换）
                  Text(
                    '网络模式（智能切换）',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 6),
                  SegmentedButton<NetworkMode>(
                    segments: [
                      for (final m in NetworkMode.values)
                        ButtonSegment(
                          value: m,
                          label: Text(m.label),
                          icon: Icon(
                            switch (m) {
                              NetworkMode.auto => Icons.wifi_find,
                              NetworkMode.internal => Icons.home_outlined,
                              NetworkMode.external => Icons.public,
                            },
                            size: 15,
                          ),
                        ),
                    ],
                    selected: {networkMode},
                    showSelectedIcon: false,
                    onSelectionChanged: (s) =>
                        setSheetState(() => networkMode = s.first),
                  ),
                  const SizedBox(height: 10),
                  _field(scheme, '内网地址（可选，auto 优先）', Icons.home_outlined,
                      initialValue: internal, onChanged: (v) => internal = v),
                  const SizedBox(height: 10),
                  _field(scheme, '外网地址（可选）', Icons.public,
                      initialValue: external, onChanged: (v) => external = v),
                  const SizedBox(height: 18),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: () async {
                        final savedUrl = url.trim();
                        final savedName = name.trim();
                        final savedUser = username.trim();
                        // 注册表条目均为远端服务（Emby/Jellyfin/Plex/群晖），
                        // 用户名用于快速切换/续期登录，纳入必填校验。
                        if (savedUrl.isEmpty ||
                            savedName.isEmpty ||
                            savedUser.isEmpty) {
                          ScaffoldMessenger.of(sheetContext).showSnackBar(
                              const SnackBar(
                                  content: Text(
                                      '名称、服务器地址与用户名为必填项')));
                          return;
                        }
                        // 基本格式校验：补全协议后必须能解析出主机名/IP，
                        // 拦截空协议、纯端口、乱填等非法地址，避免落到连接阶段才报错。
                        if (!ServerProfile.isValidAddress(savedUrl)) {
                          ScaffoldMessenger.of(sheetContext).showSnackBar(
                              const SnackBar(
                                  content: Text('服务器地址格式不正确，请填写主机名或 IP')));
                          return;
                        }
                        // 可选的内外网地址：填写了同样做格式校验，与主地址口径对称。
                        if ((internal.trim().isNotEmpty &&
                                !ServerProfile.isValidAddress(internal.trim())) ||
                            (external.trim().isNotEmpty &&
                                !ServerProfile.isValidAddress(external.trim()))) {
                          ScaffoldMessenger.of(sheetContext).showSnackBar(
                              const SnackBar(
                                  content: Text('内网/外网地址格式不正确，请填写主机名或 IP')));
                          return;
                        }
                        final registry =
                            ref.read(serverRegistryProvider.notifier);
                        final savedPassword = password;
                        // 地址规范化统一走 ServerProfile.ensureScheme（trim + 补
                        // http:// 协议，端口由 API 层补默认值），与登录页/桥接同一口径。
                        final matched = registry.findExisting(
                          kind: kind,
                          username: savedUser,
                          url: ServerProfile.ensureScheme(savedUrl),
                          service: service,
                        );
                        // 编辑场景命中自身条目不算重复；其余命中视为查重复用。
                        final existing = (matched != null &&
                                (!isEdit || matched.id != server.id))
                            ? matched
                            : null;
                        final profile = ServerProfile(
                          id: server?.id ??
                              existing?.id ??
                              'srv_${DateTime.now().microsecondsSinceEpoch}',
                          kind: kind,
                          name: savedName,
                          url: ServerProfile.ensureScheme(savedUrl),
                          internalUrl: ServerProfile.ensureScheme(internal).isEmpty
                              ? null
                              : ServerProfile.ensureScheme(internal),
                          externalUrl: ServerProfile.ensureScheme(external).isEmpty
                              ? null
                              : ServerProfile.ensureScheme(external),
                          username: savedUser,
                          networkMode: networkMode,
                          isDefault: server?.isDefault ??
                              existing?.isDefault ??
                              false,
                          lastUsed:
                              server?.lastUsed ?? existing?.lastUsed ?? DateTime.now(),
                          // P3 修复（登录界面复审）：update 按 id 整体替换，
                          // 编辑/查重命中保存必须带上原有 libraryIds，否则媒体库记忆被清空
                          libraryIds: server?.libraryIds ??
                              existing?.libraryIds ??
                              const <String>[],
                          service: service,
                        );
                        // 编辑且用户名/端点变化：旧 sid 属于旧身份/旧台，先清掉
                        // 残留会话凭据，避免下次切换拿失效 sid 走一次无效恢复校验。
                        final metaChanged = isEdit &&
                            (server.username != savedUser ||
                                !sameEndpoint(server.url, ServerProfile.ensureScheme(savedUrl)));
                        // 编辑且用户名/端点变化：旧身份/旧台在线会话槽先清掉，
                        // 避免改名改地址后残留指向旧台的孤儿会话槽。
                        if (metaChanged) {
                          await logoutMatchingSession(ref, server);
                        }
                        if (isEdit || existing != null) {
                          await registry.update(
                            profile,
                            password: savedPassword.isEmpty ? null : savedPassword,
                            // 身份（用户名/端点）变更且未填新密码时，清除旧身份
                            // 残留的密码，避免下次快速切换用旧密码登新账号；
                            // 填了新密码则由 password 覆盖旧值。
                            clearPassword: metaChanged && savedPassword.isEmpty,
                            clearSynoSid: metaChanged,
                          );
                        } else {
                          await registry.add(
                            profile,
                            password: savedPassword.isEmpty ? null : savedPassword,
                          );
                        }
                        // 群晖条目同步到账号列表，保持双存储一致
                        if (profile.kind == ServerKind.synology) {
                          // 编辑且用户名/端点变化：再移除旧凭据，避免改名改
                          // 地址后账号列表残留指向旧台的孤儿凭据。
                          if (metaChanged) {
                            await bridgeRemoveRegistryToAccounts(ref, server);
                          }
                          await bridgeRegistryToAccounts(
                              ref, profile, savedPassword.isEmpty ? null : savedPassword);
                        }
                        // 更新的是当前激活台：归属若与当前首页模式不一致，联动到
                        // 归属对应模式，避免激活台归属与首页模式割裂（与登录成功、
                        // 切换编排的模式联动口径对称）。
                        if (profile.id == ref.read(activeServerIdProvider) &&
                            profile.service != ref.read(serviceModeProvider)) {
                          await ref
                              .read(serviceModeProvider.notifier)
                              .setMode(profile.service);
                        }
                        if (sheetContext.mounted) Navigator.pop(sheetContext);
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                              content: Text(
                                  isEdit ? '已保存「$savedName」' : '已添加「$savedName」')));
                        }
                      },
                      child: Text(isEdit ? '保存' : '添加'),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _field(
    ColorScheme scheme,
    String label,
    IconData icon, {
    String? initialValue,
    bool obscure = false,
    void Function(String)? onChanged,
  }) {
    return TextFormField(
      initialValue: initialValue,
      obscureText: obscure,
      onChanged: onChanged,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, size: 18),
        isDense: true,
        filled: true,
        fillColor: scheme.surfaceContainerLow,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }

  /// 删除确认
  Future<void> _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    ServerProfile server,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('删除服务器'),
        content: Text('确定删除「${server.name}」吗？\n已保存的密码与登录状态将一并清除。'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('取消'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('删除'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    // 删除前若该服务器正是当前活会话，先登出清理 token/sid，
    // 避免残留凭据在启动恢复路径把已删服务器重新恢复为登录态。
    await logoutMatchingSession(ref, server);
    // 群晖条目同步删除账号列表，保持双存储一致
    await bridgeRemoveRegistryToAccounts(ref, server);
    await ref.read(serverRegistryProvider.notifier).remove(server.id);
    // 删除群晖条目后清空音乐库内存并按当前有效会话重载；底层音乐视图实例
    // 保留、账号指纹不变，不会自动重载，需显式 reset + 重载历史/事件/歌单。
    // 口径与账号 sheet 删除链路一致（见 resetSynoMusicAndReload）。
    if (server.kind == ServerKind.synology) {
      await resetSynoMusicAndReload(ref);
    }
    if (context.mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('已删除「${server.name}」')));
    }
  }

  /// 读取保存的密码
}

/// 服务器卡片
class _ServerCard extends StatelessWidget {

  const _ServerCard({
    required this.server,
    required this.active,
    required this.isLoggedIn,
    required this.onTap,
    required this.onToggleOnline,
    this.onEdit,
    this.onDelete,
    this.onSetDefault,
  });
  final ServerProfile server;
  final bool active;
  final bool isLoggedIn;
  /// 可空：服务器切换进行中时为 null，行禁用（防并发登录）
  final VoidCallback? onTap;
  /// 在线开关回调：取消勾选触发登出确认；勾选保持在线；null 时禁用
  final ValueChanged<bool?>? onToggleOnline;
  /// 可空：切换进行中为 null，对应入口禁用
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;
  final VoidCallback? onSetDefault;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      elevation: 0,
      color: active ? scheme.primaryContainer.withValues(alpha: 0.4) : scheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: active ? scheme.primary : scheme.outlineVariant.withValues(alpha: 0.4),
          width: active ? 1.4 : 1,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 12, 8, 12),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: (server.kind == ServerKind.synology
                          ? accentBlue
                          : Colors.deepPurple)
                      .withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  server.kind == ServerKind.synology
                      ? Icons.library_music_outlined
                      : Icons.movie_outlined,
                  color: server.kind == ServerKind.synology
                      ? accentBlue
                      : Colors.deepPurple,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            server.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: scheme.onSurface,
                            ),
                          ),
                        ),
                        if (active) ...[
                          const SizedBox(width: 6),
                          Icon(Icons.bolt, size: 14, color: scheme.primary),
                        ],
                        if (server.isDefault) ...[
                          const SizedBox(width: 6),
                          const Icon(Icons.star, size: 14, color: Colors.amber),
                        ],
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${server.kind.label} · ${server.resolveUrl()}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                          fontSize: 12, color: scheme.onSurfaceVariant),
                    ),
                    const SizedBox(height: 3),
                    Row(
                      children: [
                        Icon(
                          isLoggedIn ? Icons.check_circle : Icons.circle_outlined,
                          size: 12,
                          color: isLoggedIn ? Colors.green : scheme.outline,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          isLoggedIn ? '已登录' : '未登录',
                          style: TextStyle(
                            fontSize: 11,
                            color: isLoggedIn ? Colors.green : scheme.outline,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          '网络：${server.networkMode.label}',
                          style: TextStyle(
                              fontSize: 11, color: scheme.onSurfaceVariant),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          '服务：${server.service.label}',
                          style: TextStyle(
                              fontSize: 11, color: scheme.onSurfaceVariant),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Checkbox(
                value: isLoggedIn,
                onChanged: onToggleOnline,
              ),
              IconButton(
                icon: const Icon(Icons.edit_outlined, size: 20),
                tooltip: '编辑',
                onPressed: onEdit,
              ),
              AbsorbPointer(
                absorbing: onEdit == null,
                child: Opacity(
                  opacity: onEdit == null ? 0.4 : 1,
                  child: PopupMenuButton<String>(
                    tooltip: '更多',
                    onSelected: (value) {
                      switch (value) {
                        case 'default':
                          onSetDefault?.call();
                        case 'delete':
                          onDelete?.call();
                      }
                    },
                    itemBuilder: (context) => const [
                      PopupMenuItem(value: 'default', child: Text('设为默认')),
                      PopupMenuItem(value: 'delete', child: Text('删除')),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
