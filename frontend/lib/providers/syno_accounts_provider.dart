// 群晖多账号管理（PRD #30）
//
// 同一台 NAS 可保存多个账号（username/password），快速切换。
// - 账号列表持久化到 SharedPreferences（元数据）
// - 密码 / sid 存安全存储（FlutterSecureStorage）
// - 切换账号：用新账号凭证 login 拿 sid → restoreSession → 重载音乐库

import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../utils/logger.dart';
import 'auth_provider.dart' show secureStorageProvider;
import 'server_registry_provider.dart' show matchesAccountIdentity;

/// 一个已保存的群晖账号
class SynoAccount {
  const SynoAccount({
    required this.accountId,
    required this.serverUrl,
    required this.username,
    this.lastUsedAtMs = 0,
  });

  factory SynoAccount.fromJson(Map<String, dynamic> j) => SynoAccount(
        accountId: j['accountId'] as String? ?? '',
        serverUrl: j['serverUrl'] as String? ?? '',
        username: j['username'] as String? ?? '',
        lastUsedAtMs: (j['lastUsedAtMs'] as num?)?.toInt() ?? 0,
      );

  final String accountId;
  final String serverUrl;
  final String username;
  final int lastUsedAtMs;

  Map<String, dynamic> toJson() => {
        'accountId': accountId,
        'serverUrl': serverUrl,
        'username': username,
        'lastUsedAtMs': lastUsedAtMs,
      };

  SynoAccount copyWith({int? lastUsedAtMs}) => SynoAccount(
        accountId: accountId,
        serverUrl: serverUrl,
        username: username,
        lastUsedAtMs: lastUsedAtMs ?? this.lastUsedAtMs,
      );
}

class SynoAccountsState {
  const SynoAccountsState({
    this.accounts = const [],
    this.currentAccountId,
  });
  final List<SynoAccount> accounts;
  final String? currentAccountId;

  SynoAccount? get current {
    for (final a in accounts) {
      if (a.accountId == currentAccountId) return a;
    }
    return null;
  }
}

const _kListKey = 'syno_accounts_v1';
const _kCurrentKey = 'syno_account_current_v1';

/// 把一个全局存储 key 按"当前账号"分桶，实现账号数据隔离。
/// 切换账号后，各业务读自己的数据时自动落到该账号的空间。
/// 无登录账号时统一用 'default'。
Future<String> accountScopedKey(String base) async {
  try {
    final prefs = await SharedPreferences.getInstance();
    final acct = prefs.getString(_kCurrentKey);
    return acct == null || acct.isEmpty ? '${base}__default' : '${base}__$acct';
  } catch (_) {
    return '${base}__default';
  }
}

class SynoAccountsNotifier extends StateNotifier<SynoAccountsState> {
  SynoAccountsNotifier(this._ref) : super(const SynoAccountsState()) {
    _secure = _ref.read(secureStorageProvider);
    _loadFuture = _load();
  }
  final Ref _ref;
  late final dynamic _secure;

  /// 构造期异步加载句柄；启动恢复链路可 await 落定后再读 current，
  /// 避免晚到的 _load 覆盖内存写入 / 读到空 state。
  late final Future<void> _loadFuture;

  /// 启动加载为异步 fire-and-forget：加载返回前若已有写入，晚到的 _load 不得再
  /// 用旧持久化值覆盖内存状态。任一写入方法置位，[reload] 显式重载时解除。
  bool _manualSet = false;

  /// 等待构造期凭据加载落定（未完成时阻塞，已完成时立即返回）。
  Future<void> ensureLoaded() => _loadFuture;

  /// 重新从本地存储加载（测试用；显式重载解除手动守卫，以存储值为准）。
  Future<void> reload() async {
    _manualSet = false;
    await _load();
  }

  Future<void> _load() async {
    if (_manualSet) return; // 期间已有写入，不覆盖
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_kListKey);
      final list = raw == null
          ? <SynoAccount>[]
          : (jsonDecode(raw) as List<dynamic>)
              .map((e) => SynoAccount.fromJson(e as Map<String, dynamic>))
              .toList();
      state = SynoAccountsState(
        accounts: list,
        currentAccountId: prefs.getString(_kCurrentKey),
      );
    } catch (_) {
      state = const SynoAccountsState();
    }
  }

  Future<void> _persist() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
        _kListKey, jsonEncode(state.accounts.map((e) => e.toJson()).toList()));
    if (state.currentAccountId == null) {
      await prefs.remove(_kCurrentKey);
    } else {
      await prefs.setString(_kCurrentKey, state.currentAccountId!);
    }
  }

  String _pwdKey(String accountId) => 'syno_pwd_$accountId';

  /// 保存一个新账号（login 成功后调用）；同服务器+用户名已存在则直接返回旧账号
  Future<SynoAccount> addAccount({
    required String serverUrl,
    required String username,
    required String password,
  }) async {
    _manualSet = true;
    final existing = state.accounts
        .where((a) =>
            matchesAccountIdentity(a.username, a.serverUrl, username, serverUrl))
        .toList();
    if (existing.isNotEmpty) {
      // 更新密码（可能改了密码），并切为当前；空密码表示未记住，不覆盖已存凭据
      if (password.isNotEmpty) {
        try {
          await _secure.write(
              key: _pwdKey(existing.first.accountId), value: password);
        } catch (e) {
          // 密码写入失败：账号仍可登录（密码将走重新输入），记录失败供排查
          AppLogger.warn('更新账号密码写入安全存储失败', data: {'error': e.toString()});
        }
      }
      await setCurrent(existing.first.accountId);
      return existing.first;
    }
    final id =
        '${serverUrl.hashCode}_${username.hashCode}_${DateTime.now().millisecondsSinceEpoch}';
    final account = SynoAccount(
      accountId: id,
      serverUrl: serverUrl,
      username: username,
      lastUsedAtMs: DateTime.now().millisecondsSinceEpoch,
    );
    // 密码存安全存储；空密码（未记住）不写空键
    if (password.isNotEmpty) {
      try {
        await _secure.write(key: _pwdKey(id), value: password);
      } catch (e) {
        // 密码写入失败：账号仍入列表，但后续自动登录会缺少凭据，记录失败供排查
        AppLogger.warn('新账号密码写入安全存储失败', data: {'error': e.toString()});
      }
    }
    state = SynoAccountsState(
      accounts: [...state.accounts, account],
      currentAccountId: state.currentAccountId ?? id,
    );
    await _persist();
    AppLogger.info('已保存账号', data: {'user': username});
    return account;
  }

  /// 读取账号密码（安全存储）
  Future<String?> readPassword(String accountId) async {
    try {
      return await _secure.read(key: _pwdKey(accountId));
    } catch (_) {
      return null;
    }
  }

  /// 标记当前账号（异步：等持久化完成再返回，确保后续 reload 读到新账号）
  Future<void> setCurrent(String accountId) async {
    _manualSet = true;
    final list = state.accounts
        .map((a) => a.accountId == accountId
            ? a.copyWith(lastUsedAtMs: DateTime.now().millisecondsSinceEpoch)
            : a)
        .toList();
    state = SynoAccountsState(accounts: list, currentAccountId: accountId);
    await _persist();
  }

  /// 登出时解除当前账号指针（保留已保存账号列表与密码，仅清空 current 绑定）。
  Future<void> clearCurrent() async {
    _manualSet = true;
    state = SynoAccountsState(accounts: state.accounts, currentAccountId: null);
    await _persist();
  }

  /// 删除账号；当前登录账号受守卫保护，拒绝删除并返回 false。
  ///
  /// UI 层虽已对当前账号隐藏删除入口，Provider 层仍做纵深防御：避免调用方
  /// 误删当前账号导致会话与保存凭据脱节。`bypassGuard` 仅供双存储桥接在
  /// 注册表侧条目被删、需对端跟随移除时使用（一致性同步，非用户主动删除）。
  Future<bool> remove(String accountId, {bool bypassGuard = false}) async {
    final removingCurrent = state.currentAccountId == accountId;
    if (!bypassGuard && removingCurrent) {
      AppLogger.warn('拒绝删除当前登录账号', data: {'accountId': accountId});
      return false;
    }
    _manualSet = true;
    try {
      await _secure.delete(key: _pwdKey(accountId));
    } catch (e) { AppLogger.warn('删除账号保存密码失败', data: {'error': e.toString()}); }
    await _removeScopedBuckets(accountId);
    state = SynoAccountsState(
      accounts: state.accounts.where((a) => a.accountId != accountId).toList(),
      currentAccountId: removingCurrent ? null : state.currentAccountId,
    );
    await _persist();
    return true;
  }

  /// 清理该账号在各业务 provider 按账号分桶的残留键（历史/事件/歌单/发现等）。
  /// 分桶键规则为 `{base}__{accountId}`，按后缀精确匹配删除；不碰 `__default` 桶。
  Future<void> _removeScopedBuckets(String accountId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final suffix = '__$accountId';
      for (final key in prefs.getKeys().toList()) {
        if (key.endsWith(suffix)) await prefs.remove(key);
      }
    } catch (e) {
      AppLogger.warn('清理账号分桶数据失败', data: {'error': e.toString()});
    }
  }
}

final synoAccountsProvider =
    StateNotifierProvider<SynoAccountsNotifier, SynoAccountsState>((ref) {
  return SynoAccountsNotifier(ref);
});
