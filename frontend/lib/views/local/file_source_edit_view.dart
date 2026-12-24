import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/file_source.dart';
import '../../providers/file_sources_provider.dart';
import '../../providers/local_video_provider.dart';
import '../../services/smb_scanner.dart';
import '../../services/webdav_scanner.dart';
import '../../utils/constants.dart';

/// 文件源添加/编辑表单（P0 第二批）
///
/// WebDAV：URL / 用户名 / 密码。SMB：主机/端口/共享/用户名/密码。
class FileSourceEditView extends ConsumerStatefulWidget {

  const FileSourceEditView({super.key, this.type, this.existing});
  final FileSourceType? type;
  final FileSource? existing;

  @override
  ConsumerState<FileSourceEditView> createState() => _FileSourceEditViewState();
}

class _FileSourceEditViewState extends ConsumerState<FileSourceEditView> {
  late final TextEditingController _name;
  late final TextEditingController _host;
  late final TextEditingController _port;
  late final TextEditingController _share;
  late final TextEditingController _url;
  late final TextEditingController _user;
  late final TextEditingController _password;

  /// P3 修复：SMB 测试连接进行中标志——防重入（连点会弹两个 loading 圈
  /// 并显示两条结果 SnackBar）；测试期间按钮同步禁用
  bool _testing = false;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _name = TextEditingController(text: e?.name ?? '');
    _host = TextEditingController(text: e?.config['host'] ?? '');
    _port = TextEditingController(text: e?.config['port'] ?? '445');
    _share = TextEditingController(text: e?.config['share'] ?? '');
    _url = TextEditingController(text: e?.config['url'] ?? '');
    _user = TextEditingController(text: e?.config['username'] ?? '');
    _password = TextEditingController(text: e?.config['password'] ?? '');
  }

  @override
  void dispose() {
    _name.dispose();
    _host.dispose();
    _port.dispose();
    _share.dispose();
    _url.dispose();
    _user.dispose();
    _password.dispose();
    super.dispose();
  }

  FileSourceType get _type => widget.existing?.type ?? widget.type!;
  bool get _isWebdav => _type == FileSourceType.webdav;

  @override
  Widget build(BuildContext context) {
    final isWebdav = _isWebdav;
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.existing == null ? '添加文件源' : '编辑文件源'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(kSpacingLg),
        children: [
          TextField(
            controller: _name,
            decoration: const InputDecoration(
              labelText: '名称',
              hintText: '如：家里 NAS',
            ),
          ),
          const SizedBox(height: kSpacingMd),
          if (isWebdav)
            TextField(
              controller: _url,
              decoration: const InputDecoration(
                labelText: 'WebDAV 地址',
                hintText: 'https://dav.example.com/dav/',
              ),
            )
          else ...[
            TextField(
              controller: _host,
              decoration: const InputDecoration(
                labelText: '主机地址',
                hintText: '192.168.1.10',
              ),
            ),
            const SizedBox(height: kSpacingMd),
            TextField(
              controller: _port,
              decoration: const InputDecoration(labelText: '端口'),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: kSpacingMd),
            TextField(
              controller: _share,
              decoration: const InputDecoration(
                labelText: '共享名',
                hintText: 'video',
              ),
            ),
          ],
          const SizedBox(height: kSpacingMd),
          TextField(
            controller: _user,
            decoration: const InputDecoration(labelText: '用户名'),
          ),
          const SizedBox(height: kSpacingMd),
          TextField(
            controller: _password,
            decoration: const InputDecoration(labelText: '密码'),
            obscureText: true,
          ),
          const SizedBox(height: kSpacingXl),
          // 连接测试按钮：WebDAV / SMB 共用，按类型分派探测
          OutlinedButton.icon(
            onPressed: _testing ? null : _testConnection,
            icon: const Icon(Icons.wifi_tethering),
            label: const Text('测试连接'),
          ),
          const SizedBox(height: kSpacingMd),
          FilledButton(
            onPressed: _save,
            child: const Text('保存'),
          ),
        ],
      ),
    );
  }

  /// 解析 SMB 端口：委托给顶层纯函数 [resolveSmbPort]，便于单测
  int? _resolveSmbPort() => resolveSmbPort(_port.text);

  /// 测试连接：按类型分派 WebDAV / SMB 探测，共用防重入、loading 与结果提示
  Future<void> _testConnection() async {
    if (_testing) return;

    // 字段前置校验：不通过直接提示，不进入测试态
    if (_isWebdav) {
      if (_url.text.trim().isEmpty) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('请先填写 WebDAV 地址')));
        return;
      }
    } else {
      if (_host.text.trim().isEmpty) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('请先填写主机地址')));
        return;
      }
      if (_resolveSmbPort() == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('端口非法，请输入 1-65535 的数字')),
        );
        return;
      }
    }

    _testing = true;
    try {
      showDialog<Widget>(context: context,
        // 系统返回键不能关闭加载框，避免 await 完成后
        // Navigator.pop 误 pop 掉表单页
        barrierDismissible: false,
        builder: (_) => const PopScope(
          canPop: false,
          child: Center(child: CircularProgressIndicator()),
        ),
      );
      final String? err = _isWebdav
          ? await WebdavScanner.testConnection(
              url: _url.text.trim(),
              username: _user.text.trim(),
              password: _password.text,
            )
          : await SmbScanner.testConnection(
              host: _host.text.trim(),
              port: _resolveSmbPort()!,
              username: _user.text.trim(),
              password: _password.text,
              share: _share.text.trim(),
            );
      if (!mounted) return;
      Navigator.pop(context); // 关闭 loading
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(err == null ? '连接成功' : '连接失败: $err'),
          backgroundColor: err == null ? Colors.green : Colors.red,
        ),
      );
    } finally {
      _testing = false;
    }
  }


  Future<void> _save() async {
    // 校验必填字段
    if (_name.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('请输入名称')));
      return;
    }
    if (_type == FileSourceType.webdav && _url.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('请输入 WebDAV 地址')));
      return;
    }
    if (_type != FileSourceType.webdav && _host.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('请输入主机地址')));
      return;
    }
    if (_type != FileSourceType.webdav && _resolveSmbPort() == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('端口非法，请输入 1-65535 的数字')),
      );
      return;
    }
    // P1 修复：编辑时以原 config 为底拷贝，保留 mediaType 等非连接字段。
    // copyWith(config:) 是整体替换而非浅合并，若只重建连接字段，
    // 会把「修改媒体类型」写入的 mediaType 静默清空（剧集被当电影平铺）。
    final cfg = <String, String>{
      if (widget.existing != null) ...widget.existing!.config,
    };
    if (_type == FileSourceType.webdav) {
      cfg['url'] = _url.text.trim();
    } else {
      cfg['host'] = _host.text.trim();
      // 空端口归一化为默认 445 落库，与探测/读取侧兜底口径一致
      cfg['port'] = _resolveSmbPort()!.toString();
      cfg['share'] = _share.text.trim();
    }
    cfg['username'] = _user.text.trim();
    cfg['password'] = _password.text;

    final notifier = ref.read(fileSourcesProvider.notifier);
    try {
      if (widget.existing != null) {
        await notifier.update(widget.existing!.copyWith(
          name: _name.text.trim().isEmpty ? widget.existing!.name : _name.text.trim(),
          config: cfg,
        ));
      } else {
        await notifier.add(FileSource(
          id: DateTime.now().microsecondsSinceEpoch.toString(),
          type: _type,
          name: _name.text.trim().isEmpty ? '未命名源' : _name.text.trim(),
          config: cfg,
        ));
      }
    } catch (e) {
      // 持久化（安全存储/SP）失败：停留在表单并提示，避免弹窗已退、内存与落盘不一致
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('保存失败: $e')));
      }
      return;
    }
    if (mounted) {
      // 连接信息/名称变更后即时重扫本地库，避免改动残留到手动进浏览才生效
      ref.read(localVideoProvider.notifier).refresh();
      Navigator.pop(context);
    }
  }
}

/// 解析 SMB 端口：空回退默认 445；非数字或越界（1-65535）返回 null，由调用方提示
int? resolveSmbPort(String raw) {
  final r = raw.trim();
  if (r.isEmpty) return 445;
  final p = int.tryParse(r);
  if (p == null || p < 1 || p > 65535) return null;
  return p;
}
