// 人员（演员/导演/编剧）模型
class Person { // 演员简介

  const Person({
    required this.name,
    this.id,
    this.role = '',
    this.type = 'Actor',
    this.imageUrl,
    this.primaryImageTag,
    this.itemId,
    this.overview,
  });

  factory Person.fromJson(Map<String, dynamic> json) {
    // 同时支持 Emby 原生字段（People 数组中）和简化字段
    return Person(
      name: (json['Name'] as String?) ?? (json['name'] as String?) ?? '',
      id: (json['Id'] as String?) ?? (json['id'] as String?),
      role: (json['Role'] as String?) ?? (json['role'] as String?) ?? '',
      type: (json['Type'] as String?) ?? (json['type'] as String?) ?? 'Actor',
      imageUrl: (json['ImageUrl'] as String?) ??
          (json['image_url'] as String?) ??
          (json['imageUrl'] as String?),
      primaryImageTag: (json['PrimaryImageTag'] as String?) ??
          (json['primaryImageTag'] as String?) ??
          _primaryImageTagFromImageTags(json['ImageTags']),
      itemId: (json['ItemId'] as int?) ??
          (json['itemId'] as int?) ??
          (json['item_id'] as int?),
      overview: (json['Overview'] as String?) ?? (json['overview'] as String?),
    );
  }
  final String name;
  final String? id;
  final String? role; // 角色名（如 "主角"）
  final String type; // 类型：Actor/Director/Writer 等

  /// 归一化类型键：trim 后转小写，供大小写不敏感比较。
  /// 原始 [type] 仍保留 Emby 返回的 PascalCase 原样用于序列化/展示。
  String get typeKey => type.trim().toLowerCase();
  final String? imageUrl; // 头像图片 URL
  final String? primaryImageTag; // Emby People PrimaryImageTag，用于带 Tag 参数请求头像
  final int? itemId; // 关联的媒体项 ID（如存在）
  final String? overview;

  /// 是否存在可显示的头像：有 Primary 图片 tag，或 imageUrl 已是完整 http 地址。
  /// 无头像时调用方不应再拼接服务端 /Items/{id}/Images/Primary 兜底，
  /// 否则无图人物会触发服务端 GetImage 空引用 500。
  bool get hasPrimaryImage {
    final tag = primaryImageTag;
    if (tag != null && tag.isNotEmpty) return true;
    final url = imageUrl;
    return url != null && url.startsWith('http');
  }

  Map<String, dynamic> toJson() => {
        'name': name,
        'id': id,
        'role': role,
        'type': type,
        'image_url': imageUrl,
        'primary_image_tag': primaryImageTag,
        'item_id': itemId,
        'overview': overview,
      };

  /// 从兼容结构 `ImageTags: {Primary: tag}` 兜底取 tag；脏数据（非 Map）返回 null。
  static String? _primaryImageTagFromImageTags(Object? imageTags) {
    if (imageTags is Map) {
      final tag = imageTags['Primary'];
      if (tag is String && tag.isNotEmpty) return tag;
    }
    return null;
  }
}
