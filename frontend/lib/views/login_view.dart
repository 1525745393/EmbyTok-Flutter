// 登录页面：深色 TikTok 风格，粉紫色主题
// 优化：服务器历史（友好名称 + 类型图标 + 删除确认）、连接测试、键盘交互、内联错误提示
// 安全：密码按服务器 id 分桶加密存储于注册表/账号列表，防重复提交锁

import 'dart:convert';
import '../utils/colors.dart';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/models.dart';
import '../providers/local_mode_provider.dart';
import '../providers/providers.dart';
import '../providers/server_registry_provider.dart';
import '../providers/service_mode_provider.dart';
import '../providers/syno_accounts_provider.dart';
import '../services/services.dart';
import '../utils/constants.dart';
import '../utils/logger.dart';
import 'server_switch_helpers.dart';
import 'account_bridge.dart';
import 'settings/settings_components.dart';

/// 服务器历史最大保留条数
const _kMaxServerHistory = 5;

/// 服务器类型
enum ServerType {
  emby,
  jellyfin,
  plex,
  synology,
  local, // 本地媒体库模式（P0）
}

/// 服务器历史记录条目
class _ServerHistoryEntry {
  _ServerHistoryEntry({
    required this.url,
    this.serverType = ServerType.emby,
    String? displayName,
    DateTime? lastUsed,
  })  : displayName = displayName ?? _extractHostPort(url),
        lastUsed = lastUsed ?? DateTime.now();

  factory _ServerHistoryEntry.fromJson(Map<String, dynamic> json) {
    return _ServerHistoryEntry(
      url: json['url'] as String? ?? '',
      serverType: ServerType.values.firstWhere(
        (e) => e.name == (json['t'] as String?),
        orElse: () => ServerType.emby,
      ),
      displayName: json['n'] as String?,
      lastUsed:
          json['d'] != null ? DateTime.tryParse(json['d'] as String) : null,
    );
  }
  final String url;
  final ServerType serverType;
  final String displayName;
  final DateTime lastUsed;

  /// 从 URL 提取 host:port 作为显示名称
  static String _extractHostPort(String url) {
    try {
      final uri = Uri.parse(url);
      final host = uri.host;
      final port = uri.hasPort ? ':${uri.port}' : '';
      return '$host$port';
    } catch (_) {
      return url;
    }
  }

  Map<String, dynamic> toJson() => {
        'url': url,
        't': serverType.name,
        'n': displayName,
        'd': lastUsed.toIso8601String(),
      };
}

/// 单个服务器类型的展示元信息（标题 / 副标题 / 图标 / 历史条目图标色）。
///
/// 登录页类型卡片、折叠行、历史条目图标三处共用同一份映射，避免新增或调整
/// 一类服务器时文案/图标/颜色在多处 switch 各自维护、出现不同步。
class _ServerTypeMeta {
  const _ServerTypeMeta({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
  });
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
}

/// 服务器类型 → 展示元信息单一来源。
const Map<ServerType, _ServerTypeMeta> _serverTypeMeta = {
  ServerType.emby: _ServerTypeMeta(
    title: 'Emby 视频',
    subtitle: 'Emby 视频流',
    icon: Icons.movie_outlined,
    color: Color(0xFF52B54B),
  ),
  ServerType.jellyfin: _ServerTypeMeta(
    title: 'Jellyfin 视频',
    subtitle: 'Jellyfin 影视流',
    icon: Icons.video_library_outlined,
    color: Color(0xFFAA5CC3),
  ),
  ServerType.plex: _ServerTypeMeta(
    title: 'Plex 影视',
    subtitle: 'Plex 影视流',
    icon: Icons.video_library_outlined,
    color: Color(0xFFE5A00D),
  ),
  ServerType.synology: _ServerTypeMeta(
    title: '群晖音乐',
    subtitle: 'Audio Station 音乐库',
    icon: Icons.library_music_outlined,
    color: accentBlue,
  ),
  ServerType.local: _ServerTypeMeta(
    title: '本地媒体库',
    subtitle: '直接管理手机视频，无需服务器',
    icon: Icons.smartphone_outlined,
    color: Color(0xFF9C27B0),
  ),
};

class LoginView extends ConsumerStatefulWidget {
  const LoginView({super.key});

  @override
  ConsumerState<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends ConsumerState<LoginView> {
  final _embyController = TextEditingController();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  final _otpController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  final _serverFocusNode = FocusNode();
  final _usernameFocusNode = FocusNode();
  final _passwordFocusNode = FocusNode();
  bool _passwordVisible = false;
  bool _rememberMe = false;
  List<_ServerHistoryEntry> _serverHistory = [];

  // 当前选择的服务器类型（Emby / 群晖 Audio Station）
  ServerType _serverType = ServerType.emby;
  // 类型卡片折叠态：已有激活服务器时折叠为单行（当前类型），点击展开完整卡片
  bool _typeSelectorExpanded = false;

  // 群晖两步验证：是否显示 OTP 输入框
  bool _otpRequired = false;

  // 连接测试状态：null=未测试, true=成功, false=失败
  bool? _connectionStatus;
  bool _isTestingConnection = false;
  // 连接测试请求序号：防止快速切换服务器类型时在途请求乱序覆盖结果
  int _testConnSeq = 0;

  // 防重复提交锁 & 内联错误提示
  bool _isSubmitting = false;
  String? _errorMessage;

  // P3 修复（登录界面审查 F5）：服务器快速切换防重入——切换弹窗关闭后
  // 登录仍在进行时，再次打开弹窗点另一台服务器会并发两套 login 互相覆盖
  // token/sid；所有早退出口经 finally 复位。
  bool _switchingQuick = false;

  @override
  void initState() {
    super.initState();
    _loadSavedData();
    // 服务器地址失焦时自动测试连接
    _serverFocusNode.addListener(_onServerFocusChanged);
  }

  /// 服务器输入框焦点变化回调：失焦且地址非空时自动测试连接
  @override
  void dispose() {
    _serverFocusNode.removeListener(_onServerFocusChanged);
    _embyController.dispose();
    _usernameController.dispose();
    _passwordController.dispose();
    _otpController.dispose();
    _serverFocusNode.dispose();
    _usernameFocusNode.dispose();
    _passwordFocusNode.dispose();
    super.dispose();
  }

  /// 登录成功后写入服务器注册表（已存在则按端点命中更新），并设为激活
  /// 返回写入的注册表条目；写入失败返回 null（调用方应提示用户）
  Future<ServerProfile?> _saveToRegistry({
    required String server,
    required String username,
    String? password,
    String? synoSid,
    bool clearPassword = false,
    bool clearSynoSid = false,
  }) async {
    try {
      final kind = switch (_serverType) {
        ServerType.emby => ServerKind.emby,
        ServerType.jellyfin => ServerKind.jellyfin,
        ServerType.plex => ServerKind.plex,
        ServerType.synology => ServerKind.synology,
        // 本地模式走 _enterLocalMode，不写注册表；此分支不可达，仅为枚举穷尽兜底。
        ServerType.local => ServerKind.emby,
      };
      final registry = ref.read(serverRegistryProvider.notifier);
      // 查重复用注册表单一口径（host+端口端点 + 用户名 + 类型）；登录落库沿用
      // existing 的归属，新增时按类型兜底，故此处不额外限定归属维度。
      final existing = registry.findExisting(
        kind: kind,
        username: username,
        url: server,
      );
      final profile = ServerProfile(
        id: existing?.id ?? 'srv_${DateTime.now().microsecondsSinceEpoch}',
        kind: kind,
        name: existing?.name ?? _extractHostPortName(server),
        // 总是用本次登录的 URL 覆盖旧值：同 host+port 仅协议变化
        // （http→https）时，保留 existing.url 会让注册表继续指向旧协议
        url: server,
        internalUrl: existing?.internalUrl,
        externalUrl: existing?.externalUrl,
        username: username,
        networkMode: existing?.networkMode ?? NetworkMode.auto,
        isDefault:
            existing?.isDefault ?? ref.read(serverRegistryProvider).isEmpty,
        lastUsed: DateTime.now(),
        // P3 修复（登录界面复审）：update 是按 id 整体替换，必须显式继承
        // libraryIds，否则重新登录会把该服务器记忆的媒体库多选清空
        libraryIds: existing?.libraryIds ?? const <String>[],
        service: existing?.service ?? defaultServiceForKind(kind),
      );
      if (existing != null) {
        // P3 修复（登录界面审查 F6）：取消「记住密码」时显式清除注册表里的
        // 旧密码——update 的 null 语义是「不修改」，只传 null 会让旧密码残留，
        // 后续切换服务器仍可免密登录。
        await registry.update(profile,
            password: password,
            synoSid: synoSid,
            clearPassword: clearPassword,
            clearSynoSid: clearSynoSid);
      } else {
        await registry.add(profile, password: password, synoSid: synoSid);
      }
      // 设为当前激活服务器
      await ref.read(activeServerIdProvider.notifier).setActive(profile.id);
      return profile;
    } catch (e) {
      AppLogger.error('写入服务器注册表失败', error: e);
      return null;
    }
  }

  /// 注册表写入失败后的会话回滚：移除刚建立的当前激活槽（内存 + 分桶 + 缓存），
  /// 并清空激活服务器指针；回滚异常仅记日志，不阻断留在登录页的提示。
  Future<void> _rollbackSessionAfterRegistryFailure() async {
    try {
      if (_serverType == ServerType.synology) {
        final notifier = ref.read(synologyAuthProvider.notifier);
        final key = notifier.activeSessionId;
        if (key != null) await notifier.logoutSession(key);
        // 对称清凭据层 current：注册表写失败时本次账号未落注册表，凭据 current
        // 不应残留指向刚回滚的账号（列表条目本身不删，仅清当前指针）。
        await ref.read(synoAccountsProvider.notifier).clearCurrent();
      } else {
        final notifier = ref.read(authProvider.notifier);
        final key = notifier.activeSessionId;
        if (key != null) await notifier.logoutSession(key);
      }
      await ref.read(activeServerIdProvider.notifier).setActive(null);
    } catch (e) {
      AppLogger.error('注册表写失败后回滚会话出错', error: e);
    }
  }

  /// 从 URL 提取 host:port 作为默认显示名
  static String _extractHostPortName(String url) {
    try {
      final uri = Uri.parse(url);
      return uri.host;
    } catch (_) {
      return url;
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final authState = ref.watch(authProvider);
    final isLoading = authState.isLoading;
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    // 折叠态下表单类型跟随激活服务器。这里仅做派生字段对齐：只写字段、不调
    // setState、不触发重建（Flutter 允许在 build 内同步派生状态）；用户展开类型
    // 卡片后（_typeSelectorExpanded）不再跟随。activeType 供折叠行渲染。
    final activeType = _resolveActiveServerType(ref);
    if (activeType != null && !_typeSelectorExpanded) {
      _serverType = activeType;
    }

    return Scaffold(
      backgroundColor: scheme.surface,
      // 主操作按钮固定在底部操作栏：表单内容高约 1030dp，按钮放在内容流里会掉到
      // 首屏之外（360×640/360×800/411×915 实测顶边均在 y≈975dp），用户填完表单
      // 需先滚动才能提交。底部操作栏让「登录 / 进入本地媒体库」在任何视口都可见。
      bottomNavigationBar: _buildActionBar(context, ref, isLoading),
      body: SafeArea(
        bottom: false,
        child: Center(
          child: SingleChildScrollView(
            padding: EdgeInsets.only(
              left: 32,
              right: 32,
              top: 48,
              bottom: 48 + bottomInset,
            ),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Logo 图标（居中）
                  Center(
                    child: Container(
                      width: 72,
                      height: 72,
                      decoration: BoxDecoration(
                        color: scheme.primary,
                        borderRadius: BorderRadius.circular(18),
                      ),
                      // 图标色跟随主题语义色：深色主题的 primary 是浅粉，硬编码白色只有 1.70:1
                      child: Icon(
                        Icons.play_circle_filled,
                        color: scheme.onPrimary,
                        size: 44,
                      ),
                    ),
                  ),
                  const SizedBox(height: kSpacingLg),

                  // 应用标题
                  Text(
                    'EmbyTok',
                    style: TextStyle(
                      fontSize: 40,
                      fontWeight: FontWeight.w900,
                      color: scheme.primary,
                      letterSpacing: 2,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: kSpacingSm),
                  Text(
                    '浏览你的私人媒体库',
                    style:
                        TextStyle(fontSize: 15, color: scheme.onSurfaceVariant),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 40),

                  // 服务器类型选择（先选类型，再填信息）：
                  // 卡片网格 —— 视频服务（Emby/Plex） / 音乐服务（群晖 Audio Station）
                  // UI 整理：已有激活服务器时折叠为单行（当前类型），点击展开完整卡片；
                  // 折叠态下表单类型跟随激活服务器（见 build 开头同步），避免登录写错 ServerKind。
                  if (activeType != null && !_typeSelectorExpanded) ...[
                    _buildServerTypeCollapsedRow(scheme, activeType),
                    const SizedBox(height: kSpacingMd),
                  ] else ...[
                    _buildServerTypeSelector(scheme),
                    const SizedBox(height: kSpacingLg),
                  ],

                  // 服务器地址（本地模式隐藏）
                  if (_serverType != ServerType.local) ...[
                    _buildServerField(scheme),
                    if (_serverHistory.isNotEmpty) ...[
                      const SizedBox(height: kSpacingSm),
                      _buildServerHistory(scheme),
                    ],
                    const SizedBox(height: kSpacingLg),

                    // 用户名
                    _buildTextField(
                      scheme: scheme,
                      controller: _usernameController,
                      label: '用户名',
                      icon: Icons.person_outline,
                      focusNode: _usernameFocusNode,
                      textInputAction: TextInputAction.next,
                      autofillHints: const [AutofillHints.username],
                      onFieldSubmitted: (_) =>
                          _passwordFocusNode.requestFocus(),
                      onChanged: (_) => _clearError(),
                    ),
                    const SizedBox(height: kSpacingLg),

                    // 密码
                    _buildTextField(
                      scheme: scheme,
                      controller: _passwordController,
                      label: '密码',
                      icon: Icons.lock_outline,
                      focusNode: _passwordFocusNode,
                      obscureText: !_passwordVisible,
                      textInputAction: TextInputAction.done,
                      autofillHints: const [AutofillHints.password],
                      onFieldSubmitted: (_) => _submit(),
                      onChanged: (_) => _clearError(),
                      suffixIcon: IconButton(
                        icon: Icon(
                          _passwordVisible
                              ? Icons.visibility
                              : Icons.visibility_off,
                          color: scheme.onSurfaceVariant,
                        ),
                        onPressed: () {
                          setState(() {
                            _passwordVisible = !_passwordVisible;
                          });
                        },
                        tooltip: _passwordVisible ? '隐藏密码' : '显示密码',
                      ),
                    ),
                    // 字段间距与地址/用户名等字段统一为 16
                    const SizedBox(height: kSpacingLg),
                  ],

                  // 群晖两步验证码（开启后显示）
                  if (_serverType == ServerType.synology && _otpRequired) ...[
                    _buildTextField(
                      scheme: scheme,
                      controller: _otpController,
                      label: '验证码（两步验证）',
                      icon: Icons.pin_outlined,
                      keyboardType: TextInputType.number,
                      textInputAction: TextInputAction.done,
                      autofillHints: const [AutofillHints.oneTimeCode],
                      onFieldSubmitted: (_) => _submit(),
                      onChanged: (_) => _clearError(),
                    ),
                    const SizedBox(height: kSpacingLg),
                  ],

                  // 记住密码：整行可点（CheckboxListTile），文字放大时标题自动换行，
                  // 不再出现「Checkbox + Text + Spacer + 警告」同排不可压缩导致的横向溢出。
                  // 本地媒体库模式无账号密码可记，整行不渲染，避免勾选无效控件。
                  if (_serverType != ServerType.local) ...[
                    CheckboxListTile(
                      value: _rememberMe,
                      onChanged: (v) => setState(() => _rememberMe = v ?? false),
                      activeColor: scheme.primary,
                      controlAffinity: ListTileControlAffinity.leading,
                      contentPadding: EdgeInsets.zero,
                      visualDensity: VisualDensity.compact,
                      title: const Text('记住密码'),
                    ),
                  ],

                  // HTTP 安全提示：独立一行，窄屏/大字体时随可用宽度换行而不撑破页面
                  if (_isHttpWarning())
                    Padding(
                      padding: const EdgeInsets.only(bottom: kSpacingSm),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(Icons.warning_amber_rounded,
                              color: scheme.error, size: 16),
                          const SizedBox(width: 4),
                          Flexible(
                            child: Text(
                              'HTTP 不安全',
                              style: TextStyle(
                                color: scheme.error,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                  // 内联错误提示
                  if (_errorMessage != null) ...[
                    const SizedBox(height: kSpacingMd),
                    Container(
                      padding: const EdgeInsets.all(kSpacingMd),
                      decoration: BoxDecoration(
                        color: scheme.error.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                            color: scheme.error.withValues(alpha: 0.3)),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.error_outline,
                              color: scheme.error, size: 18),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              _errorMessage!,
                              style:
                                  TextStyle(color: scheme.error, fontSize: 13),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],

                  // 主操作按钮不在内容流内，固定在底部操作栏（见 _buildActionBar）；
                  // 内容流到下方「服务器与账户」分组只留一段间距，不叠两层占位。
                  const SizedBox(height: kSpacingLg),
                  // === 服务器与账户区块（batch126：原设置页「服务器与账户」分区整体迁移） ===
                  // 服务模式 / 服务器管理 / 当前数据源 / 账户快速切换 / 自签名证书
                  // 在登录环节统一管理，设置页不再重复入口。
                  // UI 整理：未登录时不展示「当前服务器：未连接」空态分组，
                  // 账户快速切换入口保留（未登录也可点开切换已保存服务器）。
                  const Divider(height: 32),
                  buildServerGroupLabel(
                      context, Icons.cloud_outlined, '服务器与账户'),
                  _buildServerRegistryTile(context, ref),
                  _buildServiceModeSelector(context, ref),
                  if (ref.watch(serviceModeProvider) != AppServiceMode.music &&
                      ref.watch(authProvider).backendUrl != null) ...[
                    buildServerGroupLabel(
                        context, Icons.movie_outlined, '视频数据源'),
                    _buildServerInfoTile(context, ref),
                  ],
                  buildServerGroupLabel(
                      context, Icons.account_circle_outlined, '账户'),
                  _buildProfileTile(context, ref),
                  _buildSelfSignedCertificateTile(context, ref),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// 进入本地媒体库模式（P0）：无需服务器，直接管理手机本地视频
  void _enterLocalMode(BuildContext context, WidgetRef ref) {
    // ignore: invalid_use_of_protected_member
    ref.read(localModeProvider.notifier).set(true);
    // 注入 mock 登录状态，让路由守卫/顶栏正常工作
    ref.read(authProvider.notifier).enterLocalMode();
    AppLogger.info('进入本地媒体库模式');
    context.go('/');
  }

  /// 底部固定操作栏：登录页主操作（登录 / 进入本地媒体库）常驻可见。
  /// 只做承载与安全区/分隔线处理，按钮样式与加载态仍走 [_buildPrimaryButton]。
  Widget _buildActionBar(BuildContext context, WidgetRef ref, bool isLoading) {
    final scheme = Theme.of(context).colorScheme;
    // 键盘弹起时操作栏必须跟着上移：Scaffold 的 bottomNavigationBar 不参与
    // resizeToAvoidBottomInset 的避让（body 会收缩，操作栏仍钉在屏幕底部——
    // 实测 360×800、键盘 300dp 时按钮 rect 仍为 y 740–788，整块落在键盘里，
    // 输完密码时既看不到也点不到「登录」）。这里把键盘高度补成下内边距。
    final keyboardInset = MediaQuery.viewInsetsOf(context).bottom;
    return AnimatedPadding(
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeOut,
      padding: EdgeInsets.only(bottom: keyboardInset),
      child: Container(
        decoration: BoxDecoration(
          color: scheme.surface,
          border: Border(
            top: BorderSide(
              color: scheme.outlineVariant.withValues(alpha: 0.35),
            ),
          ),
        ),
        child: SafeArea(
          top: false,
          // 键盘已占满底部时不再叠加安全区内边距，避免双重留白
          minimum: EdgeInsets.fromLTRB(
              32, kSpacingSm, 32, keyboardInset > 0 ? kSpacingSm : kSpacingMd),
          child: _buildPrimaryAction(context, ref, isLoading),
        ),
      ),
    );
  }

  /// 主操作按钮的内容与回调：本地模式「进入」、服务器模式「登录」（含加载中转圈）
  Widget _buildPrimaryAction(
      BuildContext context, WidgetRef ref, bool isLoading) {
    final scheme = Theme.of(context).colorScheme;
    final isLocal = _serverType == ServerType.local;
    final busy = isLoading || _isSubmitting;
    return _buildPrimaryButton(
      context,
      onPressed: isLocal
          ? () => _enterLocalMode(context, ref)
          : (busy ? null : _submit),
      child: isLocal
          ? const Text('进入本地媒体库')
          : busy
              ? SizedBox(
                  height: 20,
                  width: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.4,
                    valueColor: AlwaysStoppedAnimation<Color>(scheme.onPrimary),
                  ),
                )
              : const Text('登录'),
    );
  }

  /// 主操作按钮：本地媒体库「进入」与服务器「登录」共用一套样式，
  /// 仅按场景区分 onPressed/child（本地无加载态，服务器登录有转圈）
  Widget _buildPrimaryButton(
    BuildContext context, {
    required VoidCallback? onPressed,
    required Widget child,
  }) {
    final scheme = Theme.of(context).colorScheme;
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: scheme.primary,
          foregroundColor: scheme.onPrimary,
          padding: const EdgeInsets.symmetric(vertical: kSpacingLg),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
        child: child,
      ),
    );
  }

  /// 成功态语义色：浅色下用深绿（与 surface 对比 ≥3:1），深色下用浅绿。
  /// 硬编码 Colors.green(#4CAF50) 在浅色 surface 上只有 2.65:1，不满足图形元素对比度要求。
  Color _successColor(ColorScheme scheme) =>
      scheme.brightness == Brightness.dark
          ? const Color(0xFF81C784)
          : const Color(0xFF2E7D32);

  /// 连接状态指示器（地址栏右侧：测试中转圈 / 成功对勾 / 失败叉号）。
  /// 空闲与已测态图标均可点击，手动触发一次连接测试（沿用 _testConnection 序号防过期）。
  Widget? _buildConnectionIndicator(ColorScheme scheme) {
    if (_isTestingConnection) {
      return Padding(
        padding: const EdgeInsets.all(kSpacingMd),
        child: SizedBox(
          width: 18,
          height: 18,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            color: scheme.primary,
          ),
        ),
      );
    }
    final IconData icon;
    final Color color;
    if (_connectionStatus == true) {
      icon = Icons.check_circle;
      color = _successColor(scheme);
    } else if (_connectionStatus == false) {
      icon = Icons.cancel;
      color = scheme.error;
    } else {
      // 空闲态：提供手动测试连接入口
      icon = Icons.wifi_find_outlined;
      color = scheme.onSurfaceVariant;
    }
    return IconButton(
      icon: Icon(icon, color: color, size: 22),
      tooltip: '测试连接',
      onPressed: () => _testConnection(),
    );
  }

  // === 以下方法自设置页「服务器与账户」分区迁移（batch126） ===
  // 原 settings_builders_extra.dart extension 成员，设置页已移除该分区，
  // 服务模式 / 服务器管理 / 账户切换 / 自签名证书在登录页统一管理。

  /// 登录页服务器管理入口（形态与个人中心一致，以个人中心为设计基准：
  /// 副标题固定为「添加、编辑、切换媒体服务器」，进入同一个服务器管理页）
  Widget _buildServerRegistryTile(BuildContext context, WidgetRef ref) {
    return settingsTapTile(
      icon: Icons.dns_outlined,
      iconColor: Colors.blueGrey,
      title: '服务器管理',
      subtitle: '添加、编辑、切换媒体服务器',
      onTap: () => context.push('/servers'),
      helpText:
          '管理已配置的服务器（Emby / Jellyfin / 群晖 Audio Station 等）。\n\n· 查看已添加的服务器列表与状态\n· 添加、编辑、删除服务器\n· 快速切换当前使用的服务器\n\n切换服务器后，媒体库/登录状态跟随切换。',
    );
  }

  Widget _buildServiceModeSelector(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final mode = ref.watch(serviceModeProvider);
    return Padding(
      padding: const EdgeInsets.fromLTRB(
          kSpacingLg, kSpacingMd, kSpacingLg, kSpacingSm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SegmentedButton<AppServiceMode>(
            segments: [
              for (final m in AppServiceMode.values)
                ButtonSegment(
                  value: m,
                  label: Text(m.label),
                  icon: Icon(m.icon, size: 16),
                ),
            ],
            selected: {mode},
            showSelectedIcon: false,
            onSelectionChanged: (selection) async {
              final next = selection.first;
              if (next == mode) return;
              // R-2：切换前校验目标模式是否已有在线账号；无在线账号时阻断切换
              // 并提示，留在原模式，避免进入另一模式的空态。
              final targetOnline = next == AppServiceMode.music
                  ? ref.read(synologyAuthProvider).isLoggedIn
                  : ref.read(authProvider).isAuthenticated;
              if (!targetOnline) {
                final messenger = ScaffoldMessenger.of(context);
                messenger.clearSnackBars();
                messenger.showSnackBar(SnackBar(
                  content: Text(next == AppServiceMode.music
                      ? '当前无可用的音乐账号，请先登录群晖 Audio Station 账号'
                      : '当前无可用的视频账号，请先登录 Emby / Plex 账号'),
                ));
                return;
              }
              await ref.read(serviceModeProvider.notifier).setMode(next);
              if (!context.mounted) return;
              // 切换模式后回到首页，立即展示对应界面
              context.go('/');
            },
            style: const ButtonStyle(
              visualDensity: VisualDensity.compact,
              // F1：保证触控高度 ≥44px（compact 默认高度约 36px）
              minimumSize: WidgetStatePropertyAll(Size(0, 44)),
              // 与设置页 _kFontSizeBody(13) 保持一致
              textStyle: WidgetStatePropertyAll(TextStyle(fontSize: 13)),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            mode == AppServiceMode.music
                ? '首页将显示音乐库界面（群晖 Audio Station）'
                : '首页将显示视频流界面（Emby / Plex）',
            style: TextStyle(fontSize: 12, color: scheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }

  Widget _buildServerInfoTile(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authProvider);
    return settingsInfoTile(
      icon: Icons.cloud_outlined,
      iconColor: Colors.blue,
      title: '当前服务器',
      subtitle: auth.backendUrl ?? '未连接',
      helpText:
          '当前正在使用的服务器地址。\n\n如需切换或添加服务器，请使用上方「服务器管理」入口。\n\n服务器切换后，媒体库、推荐与收藏内容都会跟随当前服务器变化。',
    );
  }

  Widget _buildProfileTile(BuildContext context, WidgetRef ref) {
    // 账户 tile 与「激活服务器」类型保持一致：群晖服务器显示群晖账号，
    // Emby/Plex 显示 Emby 账号；未激活服务器时按当前服务模式兜底显示。
    final activeId = ref.watch(activeServerIdProvider);
    final registry = ref.watch(serverRegistryProvider);
    ServerProfile? active;
    for (final s in registry) {
      if (s.id == activeId) {
        active = s;
        break;
      }
    }
    final isMusicActive = active?.service == AppServiceMode.music;
    if (isMusicActive ||
        (active == null &&
            ref.read(serviceModeProvider) == AppServiceMode.music)) {
      final syno = ref.watch(synologyAuthProvider);
      return settingsInfoTile(
        icon: Icons.account_circle_outlined,
        iconColor: Colors.blue,
        title: syno.account ?? (syno.isLoggedIn ? '群晖账号' : '未登录'),
        subtitle: syno.serverUrl ?? '未连接群晖 NAS',
        trailing: const Icon(Icons.chevron_right),
        onTap: () => _showAccountSwitcher(context, ref),
        helpText:
            '当前登录的账号信息（音乐模式）。\n\n· 点击可快速切换到其他已保存的服务器\n· 显示群晖 Audio Station 账号与 NAS 地址\n· 信息不符时，可到「服务器管理」重新登录或切换服务器',
      );
    }
    final auth = ref.watch(authProvider);
    final name = auth.user?.name ?? '未登录';
    return settingsInfoTile(
      icon: Icons.account_circle_outlined,
      iconColor: Colors.blue,
      title: name,
      subtitle: auth.backendUrl ?? '未连接服务器',
      trailing: const Icon(Icons.chevron_right),
      onTap: () => _showAccountSwitcher(context, ref),
      helpText:
          '当前登录的账号信息（视频模式）。\n\n· 点击可快速切换到其他已保存的服务器\n· 显示 Emby 账号名与服务器地址\n· 信息不符时，可到「服务器管理」重新登录或切换服务器',
    );
  }

  /// 账号选择 / 快速切换弹窗：列出注册表中已配置服务器，点击即切换。
  ///
  /// - [filterKinds]：传入时只列出该协议类型的账号（顶部卡片场景）；null 列出全部
  ///   （底部「账户」行场景）。
  /// - [title]：弹窗标题，默认「切换服务器」。
  /// - [showAddNew]：是否显示「添加新服务器」入口（卡片场景：关闭弹窗后回落
  ///   手动填写表单；类型已切到对应卡片）。
  void _showAccountSwitcher(
    BuildContext context,
    WidgetRef ref, {
    Set<ServerKind>? filterKinds,
    String? title,
    bool showAddNew = false,
  }) {
    final registry = ref.read(serverRegistryProvider);
    final servers = filterKinds == null
        ? registry
        : registry.where((s) => filterKinds.contains(s.kind)).toList();
    final activeId = ref.read(activeServerIdProvider);
    // 在线置顶：在线在前，未登录在后（复用 _isRegistryOnline 统一口径）
    final sorted = sortServersByOnline(servers, _isRegistryOnline);
    final scheme = Theme.of(context).colorScheme;

    showModalBottomSheet<void>(
      context: context,
      builder: (sheetCtx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.all(kSpacingLg),
              child: Text(title ?? '切换服务器',
                  style: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.bold)),
            ),
            if (servers.isEmpty)
              Padding(
                padding: const EdgeInsets.all(kSpacingXxl),
                child: Text(showAddNew
                    ? '该类型还没有已保存的账号'
                    : '尚未添加服务器'),
              )
            else
              ...sorted.map((s) {
                final isActive = s.id == activeId;
                final online = _isRegistryOnline(s);
                return ListTile(
                  leading: Icon(
                    isActive
                        ? Icons.check_circle
                        : online
                            ? Icons.check_circle_outline
                            : Icons.storage_outlined,
                    color: isActive
                        ? _successColor(scheme)
                        : online
                            ? _successColor(scheme)
                            : null,
                  ),
                  title: Text(s.name),
                  subtitle: Text(
                      '${s.kind.label} · ${s.username}${online ? ' · 在线' : ''}'),
                  onTap: _switchingQuick
                      ? null
                      : () {
                          Navigator.pop(sheetCtx);
                          _switchServerQuick(context, ref, s);
                        },
                );
              }),
            const Divider(),
            if (showAddNew)
              ListTile(
                leading: const Icon(Icons.add),
                title: const Text('添加新服务器'),
                onTap: () => Navigator.pop(sheetCtx),
              ),
            ListTile(
              leading: const Icon(Icons.settings),
              title: const Text('服务器管理'),
              onTap: () {
                Navigator.pop(sheetCtx);
                context.push('/servers');
              },
            ),
          ],
        ),
      ),
    );
  }

  /// 快速切换服务器（与服务器管理页共用 server_switch_helpers 的登录逻辑）
  ///
  /// 登录成功后才 touch / setActive；失败时保持旧服务器激活状态不变。
  Future<void> _switchServerQuick(
      BuildContext context, WidgetRef ref, ServerProfile server) async {
    // P3 修复（登录界面审查 F5）：切换进行中再次触发直接忽略，避免并发 login
    if (_switchingQuick) return;
    _switchingQuick = true;
    final messenger = ScaffoldMessenger.of(context);
    final secureStorage = ref.read(secureStorageProvider);
    final prevActiveId = ref.read(activeServerIdProvider);

    messenger.clearSnackBars();
    messenger.showSnackBar(SnackBar(
      content: Text('正在切换到「${server.name}」…'),
      duration: const Duration(seconds: 30),
    ));

    try {
      // 编排收敛到 server_switch_helpers.switchRegistryServer：
      // 先登录目标成功，再更新激活态与服务模式联动；对端会话保留，失败时不动。
      final outcome = await switchRegistryServer(
        ref,
        server,
        secureStorage,
        requestOtp: () => showSynologyOtpDialog(context),
      );
      if (outcome == ServerSwitchOutcome.missingPassword) {
        messenger.clearSnackBars();
        messenger
            .showSnackBar(const SnackBar(content: Text('未保存该服务器的密码，请编辑后重试')));
        return;
      }
      if (context.mounted) {
        messenger.clearSnackBars();
        messenger.showSnackBar(SnackBar(content: Text('已切换到「${server.name}」')));
      }
    } catch (e) {
      AppLogger.error('切换服务器失败，保持原服务器', data: {
        'error': e.toString(),
        'prevActiveId': prevActiveId,
      });
      if (context.mounted) {
        messenger.clearSnackBars();
        messenger.showSnackBar(
            SnackBar(content: Text('切换失败：${_friendlyError(e)}（保持原服务器）')));
      }
    } finally {
      _switchingQuick = false;
    }
  }

  Widget _buildSelfSignedCertificateTile(BuildContext context, WidgetRef ref) {
    return const _SelfSignedCertificateTile();
  }

  /// 加载服务器历史（SharedPreferences）和凭据（安全存储），旧格式自动迁移
  Future<void> _loadSavedData() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      // 加载服务器历史 — 尝试新格式，回退到旧格式并迁移
      final rawHistory = prefs.getStringList(kStorageKeyServerHistory) ?? [];
      final entries = <_ServerHistoryEntry>[];
      bool needsMigration = false;

      for (final raw in rawHistory) {
        if (raw.startsWith('{')) {
          // 新格式：JSON 字符串
          try {
            final json = jsonDecode(raw) as Map<String, dynamic>;
            entries.add(_ServerHistoryEntry.fromJson(json));
          } catch (_) {
            // 损坏的 JSON，跳过
          }
        } else {
          // 旧格式：纯 URL 字符串，自动迁移
          entries.add(_ServerHistoryEntry(url: raw));
          needsMigration = true;
        }
      }

      // 凭据不再回填到表单：新实现按服务器 id 分桶保存于注册表/账号列表，
      // 登录后从历史条目选择对应服务器即可；旧版本遗留单槽由统一登出清理。
      if (mounted) {
        setState(() {
          _serverHistory = entries;
        });
      }

      // 旧格式迁移：保存为新格式
      if (needsMigration) {
        await _persistHistory();
      }
    } catch (e) {
      AppLogger.error('加载登录数据失败', error: e);
    }
  }

  /// 持久化服务器历史到 SharedPreferences
  Future<void> _persistHistory() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = _serverHistory.map((e) => jsonEncode(e.toJson())).toList();
      await prefs.setStringList(kStorageKeyServerHistory, raw);
    } catch (e) {
      AppLogger.error('保存服务器历史失败', error: e);
    }
  }

  /// 保存服务器地址到历史列表（去重，最多 5 个），同时记录服务器类型
  Future<void> _saveServerHistory(String url, [ServerType? type]) async {
    try {
      // 移除同端点旧条目（host+端口一致，忽略协议/尾斜杠差异，口径同注册表 sameEndpoint）
      _serverHistory.removeWhere((e) => sameEndpoint(e.url, url));
      // 插入到最前面（batch112-F1：保存当前服务器类型，避免群晖条目被记为 emby）
      _serverHistory.insert(
          0,
          _ServerHistoryEntry(
              url: url,
              serverType: type ?? _serverType,
              lastUsed: DateTime.now()));
      // 最多保留 _kMaxServerHistory 条
      if (_serverHistory.length > _kMaxServerHistory) {
        _serverHistory = _serverHistory.sublist(0, _kMaxServerHistory);
      }
      await _persistHistory();
      if (mounted) setState(() {});
    } catch (e) {
      AppLogger.error('保存服务器历史失败', error: e);
    }
  }

  /// 删除指定服务器历史条目（索引过期/越界时直接忽略，避免竞态下 removeAt 崩溃）
  Future<void> _deleteHistoryEntry(int index) async {
    if (index < 0 || index >= _serverHistory.length) return;
    setState(() => _serverHistory.removeAt(index));
    await _persistHistory();
  }

  /// 测试服务器连接：按服务器类型走不同探测端点；
  /// 请求序号机制：快速切换服务器类型或反复失焦时，后发先至的过期结果被丢弃
  Future<void> _testConnection() async {
    final url = ServerProfile.ensureScheme(_embyController.text.trim());
    if (url.isEmpty) return;

    final seq = ++_testConnSeq;
    setState(() {
      _isTestingConnection = true;
      _connectionStatus = null;
    });

    try {
      final apiClient = ApiClient(baseUrl: url);
      bool ok;
      switch (_serverType) {
        case ServerType.emby || ServerType.jellyfin || ServerType.plex:
          ok = (await apiClient.get<dynamic>('/System/Info/Public'))
                  .statusCode ==
              200;
        // 群晖：查询 Audio Station 服务信息（info.cgi）；HTTP 200 但业务
        // success=false（未授权/错误端点）不算在线，避免探测图标误报成功。
        case ServerType.synology:
          final resp = await apiClient.get<dynamic>(
            '/webapi/AudioStation/info.cgi',
            queryParameters: {
              'api': 'SYNO.AudioStation.Info',
              'version': 1,
              'method': 'getinfo',
            },
          );
          final body = resp.data;
          ok = resp.statusCode == 200 && body is Map && body['success'] == true;
        // 本地模式：无需连接测试
        case ServerType.local:
          ok = true;
      }
      if (!mounted || seq != _testConnSeq) return; // 过期或已卸载，丢弃
      setState(() {
        _connectionStatus = ok;
        _isTestingConnection = false;
      });
    } catch (e) {
      AppLogger.warn('连接测试失败', data: {'url': url, 'error': e.toString()});
      if (!mounted || seq != _testConnSeq) return; // 过期或已卸载，丢弃
      setState(() {
        _connectionStatus = false;
        _isTestingConnection = false;
      });
    }
  }

  /// 友好的错误提示
  String _friendlyError(dynamic e) {
    // 未保存密码：统一友好提示，避免落到通用「登录失败：」兜底文案
    if (e is MissingSavedPasswordException) {
      return '未保存该服务器的密码，请编辑后重试';
    }
    // 群晖两步验证：提示输入验证码并显示 OTP 输入框
    if (e is SynologyOtpRequiredException) {
      return '该账号开启了两步验证，请输入验证码';
    }
    // 群晖认证异常：直接展示可读信息（含错误码）
    if (e is SynologyAuthException) {
      return e.message;
    }
    // AppError 已携带用户可读中文文案，直接使用，避免叠 `AppError(type):` 前缀
    if (e is AppError) {
      return e.message;
    }
    final msg = e.toString().toLowerCase();
    if (msg.contains('socket') ||
        msg.contains('connection') ||
        msg.contains('refused') ||
        msg.contains('timeout')) {
      return '无法连接到服务器，请检查地址和网络';
    }
    if (msg.contains('401') || msg.contains('unauthorized')) {
      return '用户名或密码错误';
    }
    if (msg.contains('404') || msg.contains('not found')) {
      return '服务器地址不正确';
    }
    if (msg.contains('ssl') || msg.contains('certificate')) {
      return 'SSL 证书验证失败';
    }
    return e is String ? e : '登录失败：$e';
  }

  /// 提交登录：按服务器类型走对应认证流程，带防重复提交锁和内联错误提示
  Future<void> _submit() async {
    if (_isSubmitting) return;
    if (_formKey.currentState?.validate() != true) return;

    // 规范化地址：trim + 去尾斜杠 + 补 http:// 协议（与服务器管理页同一口径），
    // 后续登录、落注册表、历史、桥接均复用该规范化值，避免裸 IP 条目落库缺协议。
    final server = ServerProfile.ensureScheme(
      _embyController.text.trim().replaceAll(RegExp(r'/+$'), ''),
    );
    final username = _usernameController.text.trim();
    final password = _passwordController.text;
    final otp = _otpController.text.trim();

    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });

    try {
      if (_serverType == ServerType.synology) {
        // 群晖 Audio Station：独立认证（sid 会话）
        await ref.read(synologyAuthProvider.notifier).login(
              serverUrl: server,
              account: username,
              password: password,
              otpCode: otp.isEmpty ? null : otp,
            );
      } else {
        await ref.read(authProvider.notifier).login(server, username, password);
      }
      // 选择服务器登录：清除本地模式标记，避免下次重启又回退到本地库
      await ref.read(localModeProvider.notifier).set(false);
      await _saveServerHistory(server);
      // 凭据按服务器 id 分桶写入注册表/账号列表（见 _saveToRegistry 与桥接），
      // 不再写旧版本遗留单槽。
      // 写入服务器注册表（多服务器管理），rememberMe 时保存密码
      final synoSid = _serverType == ServerType.synology
          ? ref.read(synologyAuthProvider).sid
          : null;
      // P3 修复（登录界面复审）：sid 是与密码同级的可复用会话凭据，
      // 未勾选「记住密码」时不得持久化，否则下次可免密切换
      final savedProfile = await _saveToRegistry(
        server: server,
        username: username,
        password: _rememberMe ? password : null,
        clearPassword: !_rememberMe,
        synoSid: (_rememberMe && _serverType == ServerType.synology)
            ? synoSid
            : null,
        clearSynoSid: !_rememberMe,
      );
      // 群晖且记住密码：同步到群晖账号列表，保持注册表与账号列表双存储一致
      if (savedProfile != null &&
          _serverType == ServerType.synology &&
          _rememberMe) {
        await bridgeRegistryToAccounts(ref, savedProfile, password);
      }
      // 群晖登录成功后对齐凭据当前账号：与切换编排/账号 sheet 口径一致，
      // 避免多槽并行下 current 残留指向另一台群晖账号，导致历史分桶/自动
      // 续期取错账号；凭据列表无本次账号匹配（未记住密码 / 纯注册表登录）
      // 时清空 current 落默认桶，避免本次会话数据写到旧账号分桶。
      if (savedProfile != null && _serverType == ServerType.synology) {
        final accountsState = ref.read(synoAccountsProvider);
        SynoAccount? matched;
        for (final a in accountsState.accounts) {
          if (matchesAccountIdentity(
              a.username, a.serverUrl, username, server)) {
            matched = a;
            break;
          }
        }
        if (matched != null) {
          await ref
              .read(synoAccountsProvider.notifier)
              .setCurrent(matched.accountId);
        } else {
          await ref.read(synoAccountsProvider.notifier).clearCurrent();
        }
      }
      // 视频会话：登录时注册表 id 尚未确定，先用 url 临时槽；条目落定后把当前槽
      // 重挂到条目 id 槽（内存 + 分桶），避免同一会话遗留 url 键副本。
      if (savedProfile != null && _serverType != ServerType.synology) {
        final authNotifier = ref.read(authProvider.notifier);
        final currentKey = authNotifier.activeSessionId;
        if (currentKey != null) {
          await authNotifier.rekeySession(currentKey, savedProfile.id);
        }
      }
      // 群晖会话同上：条目落定后把 url::account 临时槽重挂到条目 id 槽。
      if (savedProfile != null && _serverType == ServerType.synology) {
        final synoNotifier = ref.read(synologyAuthProvider.notifier);
        final currentKey = synoNotifier.activeSessionId;
        if (currentKey != null) {
          await synoNotifier.rekeySession(currentKey, savedProfile.id);
        }
      }
      if (savedProfile == null) {
        // R-3：注册表写失败，回滚刚建立的内存会话并清激活指针，避免「会话在线
        // 但注册表无条目」的不一致态；留在登录页提示重试，不进入首页。
        await _rollbackSessionAfterRegistryFailure();
        if (mounted) {
          setState(() {
            _otpRequired = false;
            _errorMessage = '服务器配置保存失败，请重试或在服务器管理中手动添加';
          });
          _otpController.clear();
        }
        return;
      }
      if (mounted) {
        // 登录成功：复位两步验证临时态，避免回留登录页时 OTP 框残留
        setState(() {
          _otpRequired = false;
        });
        _otpController.clear();
        // 服务归属与首页模式对称联动：按落库账号的归属字段进入音乐/视频模式，
        // 避免登录成功后首页模式与激活账号割裂（与退出登录回退 video、
        // 服务模式选择器切换互为对称）。
        final modeNotifier = ref.read(serviceModeProvider.notifier);
        final target = savedProfile.service;
        if (ref.read(serviceModeProvider) != target) {
          await modeNotifier.setMode(target);
        }
        if (!mounted) return;
        context.go('/');
      }
    } catch (e) {
      AppLogger.warn('登录失败', data: {
        'type': _serverType.name,
        'server': server,
        'error': e.toString()
      });
      if (mounted) {
        setState(() {
          _errorMessage = _friendlyError(e);
          // 两步验证开启：显示 OTP 输入框；非 OTP 异常复位，避免上一台账号的
          // OTP 框残留阻塞本次登录。
          final otpRequired = e is SynologyOtpRequiredException;
          _otpRequired = otpRequired;
          if (!otpRequired) _otpController.clear();
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  /// 清除内联错误（用户修改输入时调用）
  void _clearError() {
    if (_errorMessage != null) {
      setState(() => _errorMessage = null);
    }
  }

  /// 卡片类型对应的注册表服务器类型（本地模式无账号，返回空集）。
  Set<ServerKind> _kindsOf(ServerType type) => switch (type) {
        ServerType.emby => {ServerKind.emby},
        ServerType.jellyfin => {ServerKind.jellyfin},
        ServerType.plex => {ServerKind.plex},
        ServerType.synology => {ServerKind.synology},
        ServerType.local => const {},
      };

  /// 注册表条目在线判定：账号切换弹窗排序与类型下拉复用同一口径（视频/群晖
  /// 分别看各自会话在线态），避免两处闭包重复构造、口径漂移。
  bool _isRegistryOnline(ServerProfile s) {
    final auth = ref.read(authProvider);
    final synoAuth = ref.read(synologyAuthProvider);
    final videoOnline = ref.read(authProvider.notifier).isSessionOnline;
    final synoOnline = ref.read(synologyAuthProvider.notifier).isSessionOnline;
    return isRegistryServerOnline(s, auth, videoOnline, synoAuth,
        isSynoSessionOnline: synoOnline);
  }

  /// 取注册表中匹配该类型的已保存账号，在线置顶（复用切换编排的在线判定与排序口径）。
  List<ServerProfile> _profilesForType(ServerType type) {
    final kinds = _kindsOf(type);
    if (kinds.isEmpty) return const [];
    final registry = ref.read(serverRegistryProvider);
    final matched =
        registry.where((s) => kinds.contains(s.kind)).toList();
    return sortServersByOnline(matched, _isRegistryOnline);
  }

  /// 点击顶部类型卡片：切换类型并重置连接测试/两步验证状态；该类型已有保存
  /// 账号时弹出账号选择（点选即复用切换编排登录），无已存账号回落手动表单。
  void _onServerTypeChanged(ServerType type) {
    // 使在途连接测试失效，避免旧类型结果覆盖新类型状态
    _testConnSeq++;
    if (type != _serverType) {
      setState(() {
        _serverType = type;
        _connectionStatus = null;
        _isTestingConnection = false;
        // 切换服务器类型时重置两步验证状态
        _otpRequired = false;
        _otpController.clear();
        // 清空旧类型残留的用户名/密码，避免切到另一类服务器后把上一类账号
        // 回填到隐藏字段；凭据本就按服务器分桶持久化，表单不回填。
        _usernameController.clear();
        _passwordController.clear();
      });
    }
    // 本地媒体库无账号，直接走底部「进入」按钮
    if (type == ServerType.local) return;
    // 该类型已有保存账号：弹出账号选择，点选即复用切换编排登录；
    // 无已存账号则回落手动填写表单。
    final matched = _profilesForType(type);
    if (matched.isNotEmpty) {
      _showAccountSwitcher(
        context,
        ref,
        filterKinds: _kindsOf(type),
        title: _serverTypeMeta[type]!.title,
        showAddNew: true,
      );
    }
  }

  Future<void> _showDeleteConfirmDialog(int index, ColorScheme scheme) async {
    final entry = _serverHistory[index];
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: scheme.surface,
        title: const Text('删除服务器'),
        content: Text(
          '确定要删除 "${entry.displayName}" 吗？',
          style: TextStyle(color: scheme.onSurfaceVariant),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(foregroundColor: scheme.error),
            child: const Text('删除'),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      await _deleteHistoryEntry(index);
    }
  }

  /// 判断是否为 HTTP（非 HTTPS）以显示安全提示
  /// 私网段（10/8, 172.16/12, 192.168/16）与回环地址不警告
  bool _isHttpWarning() {
    final url = _embyController.text.trim().toLowerCase();
    if (!url.startsWith('http://')) return false;
    try {
      final host = Uri.parse(url).host;
      if (host == 'localhost' || host == '127.0.0.1' || host == '::1') {
        return false;
      }
      // 10.0.0.0/8
      if (host.startsWith('10.')) return false;
      // 192.168.0.0/16
      if (host.startsWith('192.168.')) return false;
      // 172.16.0.0/12（172.16.x.x – 172.31.x.x）
      if (RegExp(r'^172\.(1[6-9]|2\d|3[01])\.').hasMatch(host)) return false;
      return true;
    } catch (_) {
      return false;
    }
  }

  void _onServerFocusChanged() {
    if (!_serverFocusNode.hasFocus && _embyController.text.trim().isNotEmpty) {
      _testConnection();
    }
  }

  /// 服务器类型选择：图标卡片网格（先选类型，再填信息）
  ///
  /// 设计参考：AudioDock / AuthPortal —— 用卡片直观区分视频服务与音乐服务，
  /// 选中态以主题色边框 + 背景 + 勾选角标标识，表单随选择动态适配。
  Widget _buildServerTypeSelector(ColorScheme scheme) {
    // 布局口径：
    // 1) 卡片一律铺满可用宽度。Column 的 stretch 只作用于水平方向（宽度有界、
    //    高度无界，与 SingleChildScrollView 不冲突），之前用默认 center 时未撑宽的
    //    AnimatedContainer 会缩成内容宽度居中，导致「整宽卡」实测只有 126.7/175.5
    //    （可用宽度 296）且左边缘与两列网格不对齐。
    // 2) 大字号/窄屏改单列：2.0x 下双列卡片标题会被省略号吃成「Emby ⋯」「Jellyfi⋯」，
    //    信息不可读；单列同时放开 maxLines 到 2 行。
    final width = MediaQuery.sizeOf(context).width;
    final scaledBody = MediaQuery.textScalerOf(context).scale(14);
    final singleColumn = scaledBody >= 17 || width < 340;

    Widget card(ServerType type) {
      final meta = _serverTypeMeta[type]!;
      return _buildServerTypeCard(
        scheme: scheme,
        type: type,
        title: meta.title,
        subtitle: meta.subtitle,
        icon: meta.icon,
        allowWrap: singleColumn,
      );
    }

    // Emby 与 Jellyfin 并排；F3：副标题去掉 Plex 承诺——登录页无 Plex 新建入口，
    // Plex 服务器经「服务器管理」添加后从历史/注册表使用
    final videoCards = [
      card(ServerType.emby),
      // Jellyfin 与 Emby API 同源，登录复用 Emby 协议链路
      card(ServerType.jellyfin),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (singleColumn) ...[
          videoCards[0],
          const SizedBox(height: 12),
          videoCards[1],
        ] else
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(child: videoCards[0]),
              const SizedBox(width: 12),
              Expanded(child: videoCards[1]),
            ],
          ),
        const SizedBox(height: 12),
        // 群晖音乐（整宽卡片，与影视服务器分区）
        card(ServerType.synology),
        const SizedBox(height: 12),
        // 本地媒体库模式（P0）
        card(ServerType.local),
      ],
    );
  }

  Widget _buildServerTypeCard({
    required ColorScheme scheme,
    required ServerType type,
    required String title,
    required String subtitle,
    required IconData icon,

    /// 单列布局（大字号/窄屏）时允许标题、副标题折到 2 行，避免只剩省略号
    bool allowWrap = false,
  }) {
    final selected = _serverType == type;
    // 语义：选中态必须可被读屏识别（手势 + 勾选角标对读屏不可见）；
    // 交互：AnimatedContainer 承载视觉，InkWell 叠在其上提供按压涟漪与焦点/键盘可达性。
    return Semantics(
      button: true,
      selected: selected,
      label: '$title，$subtitle',
      // excludeSemantics 会连带丢掉 InkWell 的点击语义动作，这里显式补回，
      // 否则读屏用户能听到卡片却无法激活
      onTap: () => _onServerTypeChanged(type),
      excludeSemantics: true,
      child: Stack(
        // passthrough：让卡片继承外层 Expanded 的紧约束（loose 会让卡片缩成内容宽）
        fit: StackFit.passthrough,
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOut,
            padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
            decoration: BoxDecoration(
              color: selected
                  ? scheme.primary.withValues(alpha: 0.08)
                  : scheme.surfaceContainerLow,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: selected
                    ? scheme.primary
                    : scheme.outlineVariant.withValues(alpha: 0.4),
                width: selected ? 1.6 : 1,
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  icon,
                  size: 30,
                  color: selected ? scheme.primary : scheme.onSurfaceVariant,
                ),
                const SizedBox(height: 8),
                Text(
                  title,
                  maxLines: allowWrap ? 2 : 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: selected ? scheme.primary : scheme.onSurface,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  maxLines: allowWrap ? 2 : 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 11,
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 6),
                // 选中角标（未选中时占位保持高度一致，避免卡片跳动）
                selected
                    ? Icon(Icons.check_circle, size: 16, color: scheme.primary)
                    : const SizedBox(
                        height: 16,
                        width: 16,
                        child: Icon(Icons.check_circle,
                            size: 16, color: Colors.transparent),
                      ),
              ],
            ),
          ),
          Positioned.fill(
            child: Material(
              type: MaterialType.transparency,
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () => _onServerTypeChanged(type),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// 解析当前激活服务器的登录类型（无激活服务器返回 null）。
  ServerType? _resolveActiveServerType(WidgetRef ref) {
    final activeId = ref.watch(activeServerIdProvider);
    if (activeId == null) return null;
    final registry = ref.watch(serverRegistryProvider);
    for (final s in registry) {
      if (s.id == activeId) {
        return switch (s.kind) {
          ServerKind.emby => ServerType.emby,
          ServerKind.jellyfin => ServerType.jellyfin,
          ServerKind.plex => ServerType.plex,
          ServerKind.synology => ServerType.synology,
        };
      }
    }
    return null;
  }

  /// 类型卡片折叠行：显示当前激活服务器类型，点击展开完整卡片并同步表单类型
  Widget _buildServerTypeCollapsedRow(ColorScheme scheme, ServerType type) {
    final meta = _serverTypeMeta[type]!;
    final title = meta.title;
    final subtitle = meta.subtitle;
    final icon = meta.icon;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => setState(() {
          _typeSelectorExpanded = true;
          _serverType = type;
        }),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: scheme.surfaceContainerLow,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: scheme.primary.withValues(alpha: 0.6),
              width: 1.2,
            ),
          ),
          child: Row(
            children: [
              Icon(icon, size: 28, color: scheme.primary),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '当前：$title',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: scheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 12,
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.expand_more),
            ],
          ),
        ),
      ),
    );
  }

  /// 服务器地址输入框（带连接测试状态指示器）
  Widget _buildServerField(ColorScheme scheme) {
    final String labelText;
    final String hintText;
    switch (_serverType) {
      case ServerType.synology:
        labelText = '群晖服务器地址';
        hintText = 'http://192.168.1.100:5000';
      case ServerType.jellyfin:
        labelText = 'Jellyfin 服务器地址';
        hintText = 'http://192.168.1.1:8096';
      case ServerType.plex:
        labelText = 'Plex 服务器地址';
        hintText = 'http://192.168.1.1:32400';
      case ServerType.emby || ServerType.local:
        labelText = 'Emby 服务器地址';
        hintText = 'http://192.168.1.1:8096';
    }
    return TextFormField(
      controller: _embyController,
      focusNode: _serverFocusNode,
      keyboardType: TextInputType.url,
      textInputAction: TextInputAction.next,
      autofillHints: const [AutofillHints.url],
      style: TextStyle(color: scheme.onSurface),
      onChanged: (_) {
        // 服务器地址变化时总是 rebuild：更新 HTTP 警告与连接状态
        _clearError();
        setState(() {});
      },
      decoration: InputDecoration(
        filled: true,
        fillColor: scheme.surface,
        labelText: labelText,
        labelStyle: TextStyle(color: scheme.onSurfaceVariant),
        hintText: hintText,
        hintStyle: TextStyle(color: scheme.onSurface.withValues(alpha: 0.5)),
        prefixIcon: Icon(Icons.dns_outlined, color: scheme.primary),
        suffixIcon: _buildConnectionIndicator(scheme),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: _connectionStatus == false
                ? scheme.error
                : _connectionStatus == true
                    ? _successColor(scheme)
                    : scheme.outlineVariant,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: scheme.primary, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: scheme.error),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: scheme.error),
        ),
      ),
      validator: (value) {
        if (value == null || value.trim().isEmpty) {
          return '请输入服务器地址';
        }
        // 裸 IP/主机名不在这里拦截：提交时统一走 ServerProfile.ensureScheme 补
        // http:// 协议（与注册表/桥接/服务器管理页同一口径），避免手填协议与
        // 自动补协议两套校验口径互相冲突。
        return null;
      },
      onFieldSubmitted: (_) => _usernameFocusNode.requestFocus(),
    );
  }

  Widget _buildServerHistory(ColorScheme scheme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 6),
          child: Text(
            '最近使用',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: scheme.onSurfaceVariant,
            ),
          ),
        ),
        ...List.generate(_serverHistory.length, (index) {
          final entry = _serverHistory[index];
          final isFirst = index == 0;
          return Padding(
            padding: EdgeInsets.only(
                bottom: index < _serverHistory.length - 1 ? 4 : 0),
            child: Material(
              color: scheme.onSurface.withValues(alpha: isFirst ? 0.06 : 0.03),
              borderRadius: BorderRadius.circular(10),
              child: InkWell(
                borderRadius: BorderRadius.circular(10),
                onTap: () {
                  _embyController.text = ServerProfile.ensureScheme(entry.url);
                  // P3 修复（登录界面审查 F2）：点历史条目视为显式选择该服务器类型，
                  // 同时置 _typeSelectorExpanded=true——否则 build 中折叠态的
                  // 「表单类型跟随激活服务器」会把刚设的类型回滚，导致连接测试
                  // 与登录按错误协议发请求。
                  // batch34-F2 同类型切换（如群晖→群晖）也重置两步验证与连接测试状态，
                  // 避免上一台服务器的 OTP 残留阻塞本次登录
                  setState(() {
                    _typeSelectorExpanded = true;
                    _serverType = entry.serverType;
                    _otpRequired = false;
                    _connectionStatus = null;
                  });
                  _otpController.clear();
                  _clearError();
                  _testConnection();
                  _usernameFocusNode.requestFocus();
                },
                onLongPress: () => _showDeleteConfirmDialog(index, scheme),
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  child: Row(
                    children: [
                      // 服务器类型图标
                      _buildServerTypeIcon(entry.serverType, scheme),
                      const SizedBox(width: 10),
                      // 服务器信息
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              entry.displayName,
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: scheme.onSurface,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            if (entry.url != entry.displayName)
                              Text(
                                entry.url,
                                style: TextStyle(
                                  fontSize: 11,
                                  color: scheme.onSurfaceVariant,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 4),
                      // 删除按钮（F1：触控热区 ≥44px，视觉保持紧凑）
                      IconButton(
                        icon: Icon(Icons.close,
                            size: 16, color: scheme.onSurfaceVariant),
                        padding: EdgeInsets.zero,
                        constraints:
                            const BoxConstraints(minWidth: 44, minHeight: 44),
                        onPressed: () =>
                            _showDeleteConfirmDialog(index, scheme),
                        // 该按钮实际删除历史条目（弹窗标题「删除服务器」），
                        // tooltip 必须与行为一致，否则读屏播报「关闭」会误导
                        tooltip: '删除',
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildServerTypeIcon(ServerType type, ColorScheme scheme) {
    final meta = _serverTypeMeta[type]!;
    return Container(
      width: 32,
      height: 32,
      decoration: BoxDecoration(
        color: meta.color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Icon(meta.icon, size: 18, color: meta.color),
    );
  }

  Widget _buildTextField({
    required ColorScheme scheme,
    required TextEditingController controller,
    required String label,
    required IconData icon,
    FocusNode? focusNode,
    String? hint,
    bool obscureText = false,
    Widget? suffixIcon,
    TextInputAction? textInputAction,
    Iterable<String>? autofillHints,
    TextInputType? keyboardType,
    ValueChanged<String>? onFieldSubmitted,
    ValueChanged<String>? onChanged,
  }) {
    return TextFormField(
      controller: controller,
      focusNode: focusNode,
      obscureText: obscureText,
      textInputAction: textInputAction,
      autofillHints: autofillHints,
      keyboardType: keyboardType,
      style: TextStyle(color: scheme.onSurface),
      onChanged: onChanged,
      decoration: InputDecoration(
        filled: true,
        fillColor: scheme.surface,
        labelText: label,
        labelStyle: TextStyle(color: scheme.onSurfaceVariant),
        hintText: hint,
        hintStyle: TextStyle(color: scheme.onSurface.withValues(alpha: 0.5)),
        prefixIcon: Icon(icon, color: scheme.primary),
        suffixIcon: suffixIcon,
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: scheme.outlineVariant),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: scheme.primary, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: scheme.error),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: scheme.error),
        ),
      ),
      validator: (value) {
        if (value == null || value.trim().isEmpty) {
          return '请输入$label';
        }
        return null;
      },
      onFieldSubmitted: onFieldSubmitted,
    );
  }
}

// ==================== 自签名证书开关（batch126 自设置页迁移） ====================

/// 保存是否允许自签名证书到 SharedPreferences
///
/// 注意：证书校验配置在 ApiClient 初始化时读取，
/// 修改后需要重启 App 才能生效。
Future<void> _setAllowSelfSignedCertificate(
    BuildContext context, bool allow) async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.setBool(kStorageKeyAllowSelfSignedCertificate, allow);
  if (allow) {
    AppLogger.warn('已允许自签名证书，SSL 校验已禁用，存在安全风险');
  } else {
    AppLogger.info('已禁用自签名证书，SSL 校验已启用');
  }
  // 提示用户重启 App 生效
  if (context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(allow ? '已允许自签名证书，重启 App 后生效' : '已禁用自签名证书，重启 App 后生效'),
        duration: const Duration(seconds: 3),
      ),
    );
  }
}

/// 从 SharedPreferences 读取是否允许自签名证书
Future<bool> _loadAllowSelfSignedCertificate() async {
  final prefs = await SharedPreferences.getInstance();
  return prefs.getBool(kStorageKeyAllowSelfSignedCertificate) ?? false;
}

/// 允许自签名证书开关（batch41-F2，batch126 迁移至登录页）
///
/// 原实现（设置页 settings_builders_extra.dart）在 build 中新建
/// `_loadAllowSelfSignedCertificate()` future——每次 rebuild（切分组/返回页面/
/// 操作其他开关）回 pending、开关闪回关闭；确认开启写入 prefs 后，已 resolve
/// 的旧 future 不刷新，UI 一直显示"已禁用"直到重启，与实际状态不符。
/// 修复：initState 读一次并缓存到本地 state；开启走二次确认，写入后本地覆盖显示。
class _SelfSignedCertificateTile extends StatefulWidget {
  const _SelfSignedCertificateTile();

  @override
  State<_SelfSignedCertificateTile> createState() =>
      _SelfSignedCertificateTileState();
}

class _SelfSignedCertificateTileState
    extends State<_SelfSignedCertificateTile> {
  bool _allow = false;
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final allow = await _loadAllowSelfSignedCertificate();
    if (mounted) {
      setState(() {
        _allow = allow;
        _loaded = true;
      });
    }
  }

  Future<void> _toggle(bool value) async {
    if (value) {
      // 开启时弹出安全风险提示，确认后才保存
      final scheme = Theme.of(context).colorScheme;
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: Row(
            children: [
              Icon(Icons.warning_amber_rounded, color: scheme.error, size: 24),
              const SizedBox(width: 8),
              const Text('安全风险提示'),
            ],
          ),
          content: const Text(
            '允许自签名证书将禁用 SSL 证书校验，可能导致中间人攻击，'
            '使您的账号密码和播放数据面临泄露风险。\n\n'
            '仅建议在受信任的内网环境中使用，且仅连接您自己的服务器。\n\n'
            '确定要开启吗？',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('取消'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              style: TextButton.styleFrom(foregroundColor: scheme.error),
              child: const Text('确认开启'),
            ),
          ],
        ),
      );
      if (confirmed != true || !mounted) return;
      await _setAllowSelfSignedCertificate(context, true);
    } else {
      // 关闭时直接保存
      await _setAllowSelfSignedCertificate(context, false);
    }
    if (mounted) setState(() => _allow = value);
  }

  @override
  Widget build(BuildContext context) {
    if (!_loaded) {
      // 读取中：避免首帧开关抖动
      return const SizedBox.shrink();
    }
    return settingsSwitchTile(
      icon: Icons.security_outlined,
      iconColor: Colors.orange,
      title: '允许自签名证书',
      subtitle: _allow ? '已允许：可连接自签名证书的内网服务器（存在安全风险）' : '已禁用：严格校验 SSL 证书（推荐）',
      value: _allow,
      onChanged: _toggle,
      helpText:
          '开启后允许连接使用自签名证书的服务器（如内网 NAS、自建 Emby）。\n\n· 开启 → 信任自签名证书，避免 TLS 校验失败\n· 关闭 → 只信任受信任 CA 签发的证书\n\n仅在你信任该服务器时开启，否则存在中间人攻击风险。',
    );
  }
}
