// 多账号切换 Bottom Sheet（PRD #30）
//
// 列出已保存账号，支持：切换、添加账号、删除。
// 切换：停止播放 → 用账号密码重新 login → 重载音乐库。

import 'package:flutter/material.dart';
import '../utils/logger.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/syno_accounts_provider.dart';
import '../providers/synology_auth_provider.dart';
import '../providers/synology_playback_provider.dart';
import '../providers/server_registry_provider.dart'
    show
        activeServerIdProvider,
        serverRegistryProvider,
        ServerKind,
        ServerProfile;
import '../providers/service_mode_provider.dart'
    show AppServiceMode, serviceModeProvider;
import '../utils/constants.dart';
import '../utils/colors.dart';
import 'server_switch_helpers.dart';
import 'account_bridge.dart';

/// 弹出账号切换 sheet
Future<void> showAccountSwitchSheet(BuildContext context, WidgetRef ref) async {
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
    ),
    builder: (_) => const _AccountSheet(),
  );
}

class _AccountSheet extends ConsumerWidget {
  const _AccountSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(synoAccountsProvider);
    final scheme = Theme.of(context).colorScheme;
    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Padding(
            padding: EdgeInsets.all(kSpacingLg),
            child: Text('切换账号',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          ),
          if (state.accounts.isEmpty)
            Padding(
              padding: const EdgeInsets.all(kSpacingXl),
              child: Text('还没有保存的账号，点击下方添加',
                  style: TextStyle(color: scheme.onSurfaceVariant)),
            ),
          ...state.accounts.map((a) {
            final isCurrent = a.accountId == state.currentAccountId;
            return ListTile(
              leading: Icon(
                isCurrent ? Icons.check_circle : Icons.person_outline,
                color: isCurrent
                    ? successColor(scheme.brightness)
                    : scheme.onSurfaceVariant,
              ),
              title: Text(a.username),
              subtitle: Text(a.serverUrl,
                  maxLines: 1, overflow: TextOverflow.ellipsis),
              trailing: isCurrent
                  ? Text('当前',
                      style: TextStyle(
                          color: successColor(scheme.brightness), fontSize: 12))
                  : IconButton(
                      icon: const Icon(Icons.delete_outline, size: 20),
                      tooltip: '删除',
                      onPressed: () => _confirmDelete(context, ref, a),
                    ),
              onTap: isCurrent ? null : () => _switchTo(context, ref, a),
            );
          }),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.add),
            title: const Text('添加账号'),
            onTap: () => _showAddDialog(context, ref),
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }

  Future<void> _switchTo(
      BuildContext context, WidgetRef ref, SynoAccount a) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('切换账号'),
        content: Text('切换到 ${a.username} 将清空当前播放队列，确定？'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('取消')),
          TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('切换')),
        ],
      ),
    );
    if (ok != true) return;
    if (!context.mounted) return;

    // 停止播放
    try {
      ref.read(synologyPlaybackProvider.notifier).stop();
    } catch (e) {
      AppLogger.warn('停止播放器失败', data: {'error': e.toString()});
    }

    // 批次B-F6：读密码/登录/重载音乐库/历史等多跳网络可能耗时数秒，
    // 原实现确认后 UI 长时间无变化。弹不可关闭的加载对话框作即时反馈。
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => const PopScope(
        canPop: false,
        child: Center(
          child: Card(
            child: Padding(
              padding: EdgeInsets.all(kSpacingLg),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(width: 12),
                  Text('正在切换账号…'),
                ],
              ),
            ),
          ),
        ),
      ),
    );

    final synoNotifier = ref.read(synologyAuthProvider.notifier);
    // 已有在线会话：直接切槽，免一次密码重登 / OTP 流程；未在线再走凭据登录。
    final onlineKey = synoNotifier.findOnlineSession(
      serverUrl: a.serverUrl,
      account: a.username,
    );
    try {
      if (onlineKey == null) {
        final pwd = await ref
            .read(synoAccountsProvider.notifier)
            .readPassword(a.accountId);
        if (pwd == null || pwd.isEmpty) {
          if (context.mounted) {
            Navigator.pop(context); // 关闭加载对话框
            ScaffoldMessenger.of(context)
                .showSnackBar(const SnackBar(content: Text('该账号密码已丢失，请重新添加')));
          }
          return;
        }
        await loginSynoWithOtp(
          synoNotifier,
          serverUrl: a.serverUrl,
          account: a.username,
          password: pwd,
          requestOtp: () => showSynologyOtpDialog(context),
        );
        // 注册表条目已存在（双存储）：bridge 查重拿落定 id，把 url 临时槽
        // rekey 到 id 槽，并回写新 sid，避免遗留副本槽与过期 sid。
        final profile = await bridgeAccountToRegistry(
          ref,
          serverUrl: a.serverUrl,
          username: a.username,
          password: pwd,
        );
        final currentKey = synoNotifier.activeSessionId;
        if (profile == null) {
          // 注册表写失败：回滚刚登录的槽，避免「会话在线但注册表无条目」不一致态
          if (currentKey != null) await synoNotifier.logoutSession(currentKey);
          throw StateError('服务器配置保存失败，请重试或在服务器管理中手动添加');
        }
        if (currentKey != null) {
          await synoNotifier.rekeySession(currentKey, profile.id);
        }
        final sid = ref.read(synologyAuthProvider).sid;
        if (sid != null && sid.isNotEmpty) {
          await ref
              .read(serverRegistryProvider.notifier)
              .update(profile, synoSid: sid);
        }
        // 与注册表切换编排口径一致：同步激活指针，避免服务器管理页/切台清单
        // 当前台高亮与媒体库记忆按旧台定位。
        await ref.read(activeServerIdProvider.notifier).setActive(profile.id);
      } else {
        synoNotifier.switchTo(onlineKey);
        // 与注册表切换口径一致：在线直切也刷新最近使用时间，避免重启兜底
        // 按 lastUsed 选槽时选中旧台。
        final reg = ref.read(serverRegistryProvider.notifier);
        final matched = reg.findExisting(
            kind: ServerKind.synology,
            username: a.username,
            url: a.serverUrl,
            service: AppServiceMode.music);
        if (matched != null) {
          await reg.touch(matched.id);
          await ref.read(activeServerIdProvider.notifier).setActive(matched.id);
        }
        // 无匹配注册表条目（历史断链的在线槽）时不写激活指针：无可指向的
        // 合法条目，强行绑定不存在的 id 反而会让服务器管理页按旧台定位。
      }
      // 群晖账号归属音乐服务：切换成功后联动到音乐模式，与登录成功/切换编排口径对称。
      if (ref.read(serviceModeProvider) != AppServiceMode.music) {
        await ref
            .read(serviceModeProvider.notifier)
            .setMode(AppServiceMode.music);
      }
      await ref.read(synoAccountsProvider.notifier).setCurrent(a.accountId);
      // 按账号隔离：重载该账号的音乐首页/播放历史/统计数据/歌单
      await reloadSynoMusicBuckets(ref);
      if (context.mounted) {
        Navigator.pop(context); // 关闭加载对话框
        Navigator.pop(context); // 关闭切换 sheet
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('已切换到 ${a.username}')));
      }
    } catch (e) {
      if (context.mounted) {
        Navigator.pop(context); // 关闭加载对话框
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('切换失败：$e')));
      }
    }
  }

  Future<void> _confirmDelete(
      BuildContext context, WidgetRef ref, SynoAccount a) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('删除账号'),
        content: Text('删除 ${a.username} 将清除其保存的密码，确定？'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('取消')),
          TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('删除', style: TextStyle(color: Colors.red))),
        ],
      ),
    );
    if (ok == true) {
      final removed =
          await ref.read(synoAccountsProvider.notifier).remove(a.accountId);
      // 当前账号被守卫拒绝时不动会话与注册表。
      if (!removed) return;
      // 账号已删：先清其在线会话槽（内存 + 分桶），避免残留 sid 在重启后
      // 恢复已删账号；再联动删除注册表条目，与服务器管理页删除路径对齐。
      final synoNotifier = ref.read(synologyAuthProvider.notifier);
      final onlineKey = synoNotifier.findOnlineSession(
          serverUrl: a.serverUrl, account: a.username);
      if (onlineKey != null) {
        await synoNotifier.logoutSession(onlineKey);
      }
      await bridgeRemoveAccountToRegistry(ref, a);
      // 按账号隔离：先 reset 清被删账号残留的歌曲/专辑/歌单缓存，再重载当前剩余
      // 槽的音乐库/历史/统计/歌单；口径与服务器管理页删除链路一致（见
      // resetSynoMusicAndReload）。
      await resetSynoMusicAndReload(ref);
    }
  }

  Future<void> _showAddDialog(BuildContext context, WidgetRef ref) async {
    // P3 修复：输入值经 onChanged 收集、不创建 TextEditingController——
    // controller 若在 dialog 关闭后立即 dispose，退场动画期间 TextField 仍在
    // 引用它会崩溃；此方案无 controller，从根上消除泄漏与时机问题。
    // 服务器地址预填当前值，用户可直接点「登录并保存」复用
    var serverUrl = ref.read(synologyAuthProvider).serverUrl ?? '';
    var username = '';
    var password = '';
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('添加账号'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
                initialValue: serverUrl,
                onChanged: (v) => serverUrl = v,
                decoration: const InputDecoration(labelText: '服务器地址')),
            TextFormField(
                onChanged: (v) => username = v,
                decoration: const InputDecoration(labelText: '用户名')),
            TextFormField(
                onChanged: (v) => password = v,
                obscureText: true,
                decoration: const InputDecoration(labelText: '密码')),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('取消')),
          TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('登录并保存')),
        ],
      ),
    );
    if (ok != true) return;
    serverUrl = serverUrl.trim();
    username = username.trim();
    // 前置必填校验：地址/用户名/密码任一为空不发起登录，避免空 URL 请求靠
    // 网络报错兜底（口径同服务器管理页表单校验）。
    if (serverUrl.isEmpty || username.isEmpty || password.isEmpty) {
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('服务器地址、用户名与密码均为必填项')));
      }
      return;
    }
    // 地址基本格式校验：补全协议后必须能解析出主机名/IP，乱填纯端口/缺协议
    // 靠登录阶段报错兜底的口径与服务器管理页对称。
    if (!ServerProfile.isValidAddress(serverUrl)) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('服务器地址格式不正确，请填写主机名或 IP')));
      }
      return;
    }
    if (!context.mounted) return;
    try {
      await loginSynoWithOtp(
        ref.read(synologyAuthProvider.notifier),
        serverUrl: serverUrl,
        account: username,
        password: password,
        requestOtp: () => showSynologyOtpDialog(context),
      );
      final account = await ref.read(synoAccountsProvider.notifier).addAccount(
            serverUrl: serverUrl,
            username: username,
            password: password,
          );
      // 同步到服务器注册表，保持双存储一致；拿到落定条目 id 后把 url 临时槽
      // rekey 到条目 id，避免同一会话遗留 url 键副本。
      final profile = await bridgeAccountToRegistry(
        ref,
        serverUrl: serverUrl,
        username: username,
        password: password,
      );
      final synoNotifier = ref.read(synologyAuthProvider.notifier);
      final currentKey = synoNotifier.activeSessionId;
      if (profile == null) {
        // 注册表写失败：回滚刚登录的槽与已入列凭据，避免会话在线但注册表无条目
        if (currentKey != null) await synoNotifier.logoutSession(currentKey);
        await ref
            .read(synoAccountsProvider.notifier)
            .remove(account.accountId, bypassGuard: true);
        throw StateError('服务器配置保存失败，请重试或在服务器管理中手动添加');
      }
      if (currentKey != null) {
        await synoNotifier.rekeySession(currentKey, profile.id);
      }
      await ref.read(activeServerIdProvider.notifier).setActive(profile.id);
      // 群晖账号归属音乐服务：添加成功后联动到音乐模式，与切换口径对称。
      if (ref.read(serviceModeProvider) != AppServiceMode.music) {
        await ref
            .read(serviceModeProvider.notifier)
            .setMode(AppServiceMode.music);
      }
      await ref
          .read(synoAccountsProvider.notifier)
          .setCurrent(account.accountId);
      await reloadSynoMusicBuckets(ref);
      if (context.mounted) Navigator.pop(context);
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('登录失败：$e')));
      }
    }
  }
}
