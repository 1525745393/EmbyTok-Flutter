// 本地媒体库设置：文件源管理、扫描、TMDB API Key、清除刮削缓存、退出本地模式
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../providers/auth_provider.dart';
import '../../providers/file_sources_provider.dart';
import '../../providers/local_mode_provider.dart';
import '../../providers/local_video_provider.dart';
import '../../services/local_video_service.dart';
import '../../services/scrape_service.dart';
import '../../services/scrape_media_store.dart';
import '../../services/tmdb_service.dart';
import '../../utils/logger.dart';
import '../../test_mode/subpages/log_viewer_page.dart';
import '../../widgets/loading_state_card.dart';
import 'file_sources_view.dart';
import '../../utils/constants.dart';

class LocalLibrarySettingsPage extends ConsumerWidget {
  const LocalLibrarySettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sources = ref.watch(fileSourcesProvider);
    final enabledCount = sources.where((s) => s.enabled).length;
    final totalVideos = sources.fold<int>(0, (sum, s) => sum + s.videoCount);

    return Scaffold(
      appBar: AppBar(title: const Text('本地媒体库')),
      body: ListView(
        children: [
          const _SectionTitle('文件源'),
          ListTile(
            leading:
                const Icon(Icons.folder_special_outlined, color: Colors.purple),
            title: const Text('文件源管理'),
            subtitle: Text('$enabledCount 个启用源 · $totalVideos 个视频'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const FileSourcesView()),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.refresh, color: Colors.blue),
            title: const Text('立即扫描'),
            subtitle: const Text('重新扫描所有启用的文件源'),
            onTap: () => _scanNow(context, ref),
          ),
          const Divider(),
          const _SectionTitle('刮削'),
          ListTile(
            leading: const Icon(Icons.key, color: Colors.blue),
            title: const Text('TMDB API Key'),
            subtitle: const Text('配置自己的 TMDB key（留空使用内置演示 key）'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _editTmdbKey(context),
          ),
          ListTile(
            leading: const Icon(Icons.cloud_download, color: Colors.purple),
            title: const Text('清除刮削缓存'),
            subtitle: const Text('删除 TMDB 元数据、海报、演员头像（不删除视频旁 .nfo）'),
            onTap: () => _clearScrapeCache(context, ref),
          ),
          ListTile(
            leading: const Icon(Icons.history, color: Colors.teal),
            title: const Text('刮削记录'),
            subtitle: const Text('查看最近刮削历史与结果'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const _ScrapeHistoryPage()),
            ),
          ),
          const _MoveFailedSwitch(),
          const Divider(),
          const _SectionTitle('日志'),
          StatefulBuilder(
            builder: (context, setLocal) => ListTile(
              leading: const Icon(Icons.filter_alt, color: Colors.blueGrey),
              title: const Text('日志级别'),
              subtitle: Text('当前: ${AppLogger.minLevel.name}'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () async {
                // 必须 await 选择器关闭后再 setLocal：用户在底部弹窗选定级别
                // 才更新 subtitle；原写法未 await，弹窗打开瞬间就用旧级别重建，
                // 选定后无任何重建，"当前: xxx" 一直停留在旧值。
                await _showLogLevelPicker(context);
                setLocal(() {});
              },
            ),
          ),
          ListTile(
            leading: const Icon(Icons.article, color: Colors.blueGrey),
            title: const Text('查看日志'),
            subtitle: const Text('查看应用运行日志，便于排查问题'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const LogViewerPage()),
            ),
          ),
          const Divider(),
          const _SectionTitle('其他'),
          ListTile(
            leading: const Icon(Icons.logout, color: Colors.red),
            title: const Text('退出本地模式'),
            subtitle: const Text('返回登录页，连接 Emby 服务器'),
            onTap: () => _exitLocalMode(context, ref),
          ),
        ],
      ),
    );
  }

  Future<void> _scanNow(BuildContext context, WidgetRef ref) async {
    final messenger = ScaffoldMessenger.of(context);
    var hasPerm = await LocalVideoService.hasManageExternalStorage();
    if (!hasPerm) {
      if (!context.mounted) return;
      final go = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('需要文件访问权限'),
          content: const Text(
            '刮削后写 .nfo/海报到视频文件夹需要存储权限。\n\n'
            '点击"去开启"后：\n'
            '• 如有"允许管理所有文件"开关 → 打开它\n'
            '• 如没有此开关 → 在应用信息页找"权限"→"文件和媒体"→ 允许访问所有文件',
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('取消')),
            TextButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: const Text('去开启')),
          ],
        ),
      );
      if (go == true) {
        await LocalVideoService.requestManageExternalStorage();
        hasPerm = await LocalVideoService.hasManageExternalStorage();
        if (!hasPerm && context.mounted) {
          messenger.showSnackBar(const SnackBar(
            content: Text('未获得存储权限，.nfo 将只写到 App 内部目录'),
            duration: Duration(seconds: 4),
          ));
        }
      } else {
        return;
      }
    }
    if (!context.mounted) return;
    messenger.showSnackBar(const SnackBar(content: Text('开始扫描…')));
    await ref.read(localVideoProvider.notifier).refresh();
    if (context.mounted) {
      messenger.showSnackBar(const SnackBar(content: Text('扫描完成')));
    }
  }

  Future<void> _editTmdbKey(BuildContext context) async {
    final current = await TmdbService.getUserKey();
    if (!context.mounted) return;
    final controller = TextEditingController(text: current ?? '');
    try {
      final result = await showDialog<String>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('TMDB API Key'),
          content: TextField(
            controller: controller,
            decoration: const InputDecoration(
              hintText: '输入自己的 TMDB API key',
              helperText: '留空则恢复使用内置演示 key',
            ),
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx), child: const Text('取消')),
            TextButton(
                onPressed: () => Navigator.pop(ctx, controller.text),
                child: const Text('保存')),
          ],
        ),
      );
      if (result != null) {
        try {
          await TmdbService.setUserKey(result);
          if (context.mounted) {
            ScaffoldMessenger.of(context)
                .showSnackBar(const SnackBar(content: Text('已保存')));
          }
        } catch (e) {
          if (context.mounted) {
            ScaffoldMessenger.of(context)
                .showSnackBar(SnackBar(content: Text('保存失败: $e')));
          }
        }
      }
    } finally {
      controller.dispose(); // 弹窗已关闭，释放控制器避免泄漏
    }
  }

  Future<void> _clearScrapeCache(BuildContext context, WidgetRef ref) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('清除刮削缓存？'),
        content: const Text('将删除 App 内保存的 TMDB 元数据、海报和演员头像。视频旁的 .nfo 文件不会被删除。'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('取消')),
          TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('清除')),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await ScrapeService.clearCache();
      await ScrapeMediaStore.clearCentral();
      await ref.read(localVideoProvider.notifier).refresh();
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('刮削缓存已清除')));
      }
    } catch (e) {
      AppLogger.error('清除刮削缓存失败', error: e);
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('清除失败: $e')));
      }
    }
  }

  void _exitLocalMode(BuildContext context, WidgetRef ref) {
    showDialog<Widget>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('退出本地模式'),
        content: const Text('确定退出本地媒体库模式并返回登录页？'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context), child: const Text('取消')),
          TextButton(
            onPressed: () {
              ref.read(localModeProvider.notifier).set(false);
              ref.read(authProvider.notifier).reset();
              Navigator.pop(context);
              context.go('/login');
            },
            child: const Text('退出', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  /// 弹出日志级别选择器，返回弹窗关闭的 Future 供调用方 await 后刷新 UI
  Future<void> _showLogLevelPicker(BuildContext context) {
    return showModalBottomSheet(
      context: context,
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Padding(
              padding: EdgeInsets.all(kSpacingLg),
              child: Text('日志级别',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            ),
            for (final level in LogLevel.values)
              ListTile(
                title: Text(level == LogLevel.debug
                    ? '调试（最详细）'
                    : level == LogLevel.info
                        ? '信息'
                        : level == LogLevel.warn
                            ? '警告（默认）'
                            : '错误'),
                trailing: AppLogger.minLevel == level
                    ? const Icon(Icons.check, color: Colors.pink)
                    : null,
                onTap: () {
                  AppLogger.setMinLevel(level);
                  Navigator.pop(context);
                },
              ),
            Padding(
              padding: const EdgeInsets.all(kSpacingLg),
              child: Text('开启调试级别会增加日志量与存储占用，排查完请关闭。',
                  style: TextStyle(fontSize: 12, color: Theme.of(context).colorScheme.onSurfaceVariant)),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;
  const _SectionTitle(this.title);

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(kSpacingLg, kSpacingLg, kSpacingLg, kSpacingSm),
      child: Text(
        title,
        style: TextStyle(
            fontSize: 12, fontWeight: FontWeight.bold, color: scheme.onSurfaceVariant),
      ),
    );
  }
}

class _MoveFailedSwitch extends StatefulWidget {
  const _MoveFailedSwitch();

  @override
  State<_MoveFailedSwitch> createState() => _MoveFailedSwitchState();
}

class _MoveFailedSwitchState extends State<_MoveFailedSwitch> {
  bool _value = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    if (mounted)
      setState(() => _value = prefs.getBool('move_failed_enabled') ?? false);
  }

  @override
  Widget build(BuildContext context) {
    return SwitchListTile(
      secondary: const Icon(Icons.drive_file_move, color: Colors.orange),
      title: const Text('失败文件移入 failed/'),
      subtitle: const Text('刮削失败的视频自动移动到同级 failed/ 文件夹'),
      value: _value,
      onChanged: (v) async {
        // 先持久化再更新 UI；写失败则回滚到旧值，避免界面与存储不一致。
        final prefs = await SharedPreferences.getInstance();
        try {
          await prefs.setBool('move_failed_enabled', v);
          if (mounted) setState(() => _value = v);
        } catch (_) {
          if (mounted) setState(() => _value = !v);
        }
      },
    );
  }
}

class _ScrapeHistoryPage extends StatefulWidget {
  const _ScrapeHistoryPage();

  @override
  State<_ScrapeHistoryPage> createState() => _ScrapeHistoryPageState();
}

class _ScrapeHistoryPageState extends State<_ScrapeHistoryPage> {
  List<Map<String, dynamic>> _history = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
    ScrapeMediaStore.historyChanged.addListener(_onHistoryChanged);
    ScrapeMediaStore.isScraping.addListener(_onScrapingChanged);
  }

  @override
  void dispose() {
    ScrapeMediaStore.historyChanged.removeListener(_onHistoryChanged);
    ScrapeMediaStore.isScraping.removeListener(_onScrapingChanged);
    super.dispose();
  }

  void _onHistoryChanged() => _load();
  void _onScrapingChanged() {
    if (mounted) setState(() {});
  }

  Future<void> _load() async {
    final h = await ScrapeMediaStore.loadHistory();
    if (mounted)
      setState(() {
        _history = h;
        _loading = false;
      });
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    // 按 sessionId 分组
    final Map<String, List<Map<String, dynamic>>> groups = {};
    for (final h in _history) {
      final key = h['sessionId'] as String? ?? 'single';
      groups.putIfAbsent(key, () => []).add(h);
    }
    final groupKeys = groups.keys.toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('刮削记录'),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_outline),
            tooltip: '清空记录',
            onPressed: () async {
              final ok = await showDialog<bool>(
                context: context,
                builder: (_) => AlertDialog(
                  title: const Text('清空刮削记录？'),
                  content: const Text('将删除全部刮削历史记录，此操作不可恢复。'),
                  actions: [
                    TextButton(
                        onPressed: () => Navigator.pop(context, false),
                        child: const Text('取消')),
                    TextButton(
                        onPressed: () => Navigator.pop(context, true),
                        child: const Text('清空',
                            style: TextStyle(color: Colors.red))),
                  ],
                ),
              );
              if (ok == true) {
                await ScrapeMediaStore.clearHistory();
                _load();
              }
            },
          ),
        ],
      ),
      body: _loading
          ? LoadingStateCard.generic()
          : Column(
              children: [
                if (ScrapeMediaStore.isScraping.value)
                  Container(
                    width: double.infinity,
                    color: scheme.primary.withValues(alpha: 0.1),
                    padding: const EdgeInsets.symmetric(
                        horizontal: kSpacingLg, vertical: 10),
                    child: Row(
                      children: [
                        const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                        const SizedBox(width: kSpacingSm),
                        Text('正在刮削中…',
                            style: TextStyle(
                                fontSize: 13, color: scheme.onSurface)),
                      ],
                    ),
                  ),
                Expanded(
                  child: _history.isEmpty
                      ? RefreshIndicator(
                          onRefresh: _load,
                          child: const SingleChildScrollView(
                            physics: AlwaysScrollableScrollPhysics(),
                            child: Padding(
                              padding: EdgeInsets.only(top: 100),
                              child: Center(child: Text('暂无刮削记录')),
                            ),
                          ),
                        )
                      : RefreshIndicator(
                          onRefresh: _load,
                          child: ListView.builder(
                            physics: const AlwaysScrollableScrollPhysics(),
                            itemCount: groupKeys.length,
                            itemBuilder: (_, gi) {
                              final list = groups[groupKeys[gi]]!;
                              final okCount = list
                                  .where((h) => h['status'] == 'success')
                                  .length;
                              final failCount = list.length - okCount;
                              // 历史按时间降序（最新在前）：list.first=最新，list.last=最早
                              final oldestTime =
                                  DateTime.tryParse(list.last['time'] ?? '');
                              final newestTime =
                                  DateTime.tryParse(list.first['time'] ?? '');
                              final duration =
                                  (oldestTime != null && newestTime != null)
                                      ? newestTime.difference(oldestTime)
                                      : null;
                              final rate = list.isEmpty
                                  ? 0
                                  : (okCount / list.length * 100).round();
                              final gkey = groupKeys[gi];
                              final groupLabel = switch (gkey) {
                                'auto' => '后台自动刮削',
                                'single' => '手动操作',
                                _ when gkey.startsWith('retry_') => '重试失败项',
                                _ => '批量刮削',
                              };
                              return Card(
                                margin: const EdgeInsets.symmetric(
                                    horizontal: 12, vertical: 6),
                                child: ExpansionTile(
                                  leading: Icon(
                                    gkey == 'auto'
                                        ? Icons.cloud_download_outlined
                                        : (failCount == 0
                                            ? Icons.check_circle
                                            : Icons.warning),
                                    color: gkey == 'auto'
                                        ? Colors.blue
                                        : (failCount == 0
                                            ? Colors.green
                                            : Colors.orange),
                                  ),
                                  title: Text(
                                      '$groupLabel · ${list.length} 个文件 · 成功 $okCount · 失败 $failCount'),
                                  subtitle: Text(
                                    '${oldestTime?.toString().substring(0, 16) ?? ''} · 成功率 $rate%'
                                    '${duration != null ? ' · 耗时 ${duration.inSeconds}s' : ''}',
                                    style: TextStyle(
                                        fontSize: 11,
                                        color: scheme.onSurfaceVariant),
                                  ),
                                  children: list.map((h) {
                                    final ok = h['status'] == 'success';
                                    final t = DateTime.tryParse(h['time'] ?? '')
                                            ?.toString()
                                            .substring(11, 19) ??
                                        '';
                                    return ListTile(
                                      dense: true,
                                      leading: Icon(
                                          ok ? Icons.check : Icons.close,
                                          size: 16,
                                          color:
                                              ok ? Colors.green : Colors.red),
                                      title: Text(h['file'] ?? '',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis),
                                      subtitle: Text(
                                        ok
                                            ? '${h['title'] ?? ''} (${h['year'] ?? ''})'
                                            : (h['error'] ?? '失败'),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(fontSize: 11),
                                      ),
                                      trailing: Text(t,
                                          style: TextStyle(
                                              fontSize: 12,
                                              color: scheme.onSurfaceVariant)),
                                      onTap: () => _showEntryDetail(h),
                                    );
                                  }).toList(),
                                ),
                              );
                            },
                          ),
                        ),
                ),
              ],
            ),
    );
  }

  void _showEntryDetail(Map<String, dynamic> h) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(h['file'] ?? ''),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _row('状态', h['status'] == 'success' ? '成功' : '失败'),
            if (h['title'] != null)
              _row('匹配', '${h['title']} (${h['year'] ?? ''})'),
            if (h['error'] != null) _row('错误', h['error']),
            _row('路径', h['path'] ?? ''),
            _row('时间', h['time'] ?? ''),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context), child: const Text('关闭')),
        ],
      ),
    );
  }

  Widget _row(String label, String value) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: kSpacingXs),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 48,
            child: Text(label,
                style: TextStyle(
                    fontSize: 12, color: scheme.onSurfaceVariant)),
          ),
          Expanded(
            child: Text(value, style: const TextStyle(fontSize: 13)),
          ),
        ],
      ),
    );
  }
}
