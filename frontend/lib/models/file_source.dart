/// 文件源模型（P0 第二批）
///
/// 参考 VidHub 文件源：本地 / SMB / WebDAV 多源管理。
class FileSource {
  const FileSource({
    required this.id,
    required this.type,
    required this.name,
    this.config = const {},
    this.status = FileSourceStatus.idle,
    this.videoCount = 0,
    this.lastScanAt,
    this.enabled = true,
  });

  factory FileSource.fromJson(Map<String, dynamic> json) => FileSource(
        id: (json['id'] as String?) ?? '',
        type: _typeFromName(json['type'] as String?),
        name: (json['name'] as String?) ?? '',
        // 防御：config 里可能有旧数据写入的 bool/int，统一转字符串
        config: (json['config'] as Map?)?.map(
              (k, v) => MapEntry(k.toString(), v?.toString() ?? ''),
            ) ??
            const {},
        status: _statusFromName(json['status'] as String?),
        videoCount: json['videoCount'] as int? ?? 0,
        lastScanAt: json['lastScanAt'] == null
            ? null
            : DateTime.tryParse(json['lastScanAt'] as String? ?? '') ??
                DateTime.fromMillisecondsSinceEpoch(0),
        enabled: json['enabled'] as bool? ?? true,
      );

  // 脏数据/未知枚举值兜底：byName 遇未知名会抛 ArgumentError，反序列化整条源直接崩；
  // 退化为保守默认值，保证其余源正常加载，用户可在编辑页改回正确类型。
  static FileSourceType _typeFromName(String? v) {
    for (final e in FileSourceType.values) {
      if (e.name == v) return e;
    }
    return FileSourceType.localDir;
  }

  static FileSourceStatus _statusFromName(String? v) {
    for (final e in FileSourceStatus.values) {
      if (e.name == v) return e;
    }
    return FileSourceStatus.idle;
  }
  final String id; // UUID
  final FileSourceType type;
  final String name; // 用户自定义名称
  final Map<String, String> config; // 类型相关配置
  final FileSourceStatus status;
  final int videoCount;
  final DateTime? lastScanAt;

  /// 是否启用（P0 增强）：禁用后媒体库隐藏该源影片，不删除数据
  final bool enabled;

  FileSource copyWith({
    String? name,
    Map<String, String>? config,
    FileSourceStatus? status,
    int? videoCount,
    DateTime? lastScanAt,
    bool? enabled,
  }) =>
      FileSource(
        id: id,
        type: type,
        name: name ?? this.name,
        config: config ?? this.config,
        status: status ?? this.status,
        videoCount: videoCount ?? this.videoCount,
        lastScanAt: lastScanAt ?? this.lastScanAt,
        enabled: enabled ?? this.enabled,
      );

  /// 本地文件夹源挂载目录列表：优先多目录 `paths`，回退旧单目录 `path`，去重保序。
  /// 列表副标题、路径清单、浏览扫描等统一经此解析，避免各处手写拆分合并口径分叉。
  List<String> get dirPaths => dirPathsFromConfig(config);

  Map<String, dynamic> toJson() => {
        'id': id,
        'type': type.name,
        'name': name,
        'config': config,
        'status': status.name,
        'videoCount': videoCount,
        'lastScanAt': lastScanAt?.toIso8601String(),
        'enabled': enabled,
      };
}

/// 从源配置解析挂载目录列表：优先多目录 `paths`（逗号分隔），回退旧单目录 `path`，
/// 去重保序。视图层与扫描服务统一经此解析，避免各处手写拆分合并口径分叉。
List<String> dirPathsFromConfig(Map<String, String> config) {
  final paths = <String>[];
  void addPath(String p) {
    final t = p.trim();
    if (t.isEmpty || paths.contains(t)) return;
    paths.add(t);
  }

  final raw = config['paths'];
  if (raw != null && raw.isNotEmpty) {
    for (final p in raw.split(',')) {
      addPath(p);
    }
  }
  final old = config['path'];
  if (old != null) addPath(old);
  return paths;
}

enum FileSourceType {
  local, // 手机媒体库（默认，photo_manager 扫描，不可删）
  localDir, // 指定的手机文件夹（用户从文件浏览器选路径）
  smb, // 网络共享
  webdav, // WebDAV 网盘
}

enum FileSourceStatus {
  idle, // 空闲
  scanning, // 扫描中
  connected, // 已连接
  failed, // 失败
}
