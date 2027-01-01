// 通用格式化工具函数

// 将秒数格式化为 "12:34"，超过 1 小时则格式化为 "2h 14m"。
// [clock] 为 true 时始终输出时钟格式 "mm:ss" / "hh:mm:ss"（卡片角标用）。
String formatDuration(double? seconds, {bool clock = false}) {
  if (seconds == null || seconds <= 0) return clock ? '00:00' : '0:00';
  final total = seconds.toInt();
  final hours = total ~/ 3600;
  final minutes = (total % 3600) ~/ 60;
  final secs = total % 60;
  final mm = minutes.toString().padLeft(2, '0');
  final ss = secs.toString().padLeft(2, '0');
  if (clock) {
    return hours > 0
        ? '${hours.toString().padLeft(2, '0')}:$mm:$ss'
        : '$mm:$ss';
  }
  if (hours > 0) return '${hours}h ${mm}m';
  return '${minutes.toString()}:$ss';
}

// 格式化观看进度百分比：例如 "已观看 75%"
String formatWatchProgress(double current, double total) {
  if (total <= 0) return '已观看 0%';
  final pct = (current / total) * 100;
  final display = pct.clamp(0.0, 100.0);
  return '已观看 ${display.toInt()}%';
}

// HTML 实体解码：将 &#39; 转换为 ' 等
String htmlDecode(String input) {
  return input
      .replaceAll('&#39;', "'")
      .replaceAll('&quot;', '"')
      .replaceAll('&amp;', '&')
      .replaceAll('&lt;', '<')
      .replaceAll('&gt;', '>');
}

// 相对时间：刚刚 / x 分钟前 / x 小时前 / x 天前 / M月D日；入参为毫秒时间戳，空或非法返回空串
String formatRelativeTime(int? timestampMs) {
  if (timestampMs == null || timestampMs <= 0) return '';
  final t = DateTime.fromMillisecondsSinceEpoch(timestampMs);
  final diff = DateTime.now().difference(t);
  if (diff.isNegative || diff.inMinutes < 1) return '刚刚';
  if (diff.inHours < 1) return '${diff.inMinutes} 分钟前';
  if (diff.inDays < 1) return '${diff.inHours} 小时前';
  if (diff.inDays < 7) return '${diff.inDays} 天前';
  return '${t.month}月${t.day}日';
}

// 格式化字节数为人类可读字符串：B / KB / MB / GB
String formatBytes(int bytes) {
  if (bytes <= 0) return '暂无缓存';
  if (bytes < 1024) return '$bytes B';
  if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
  if (bytes < 1024 * 1024 * 1024) {
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }
  return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(2)} GB';
}

// 将 Emby 人员类型英文代码转换为中文标签
// Actor→演员 / Director→导演 / Writer→编剧，其他非空→人物，null→全部
String personTypeLabelFromCode(String? type) {
  final key = type?.trim().toLowerCase();
  switch (key) {
    case 'actor':
      return '演员';
    case 'director':
      return '导演';
    case 'writer':
      return '编剧';
    default:
      if (key == null || key.isEmpty) return '全部';
      return '人物';
  }
}

// 详情页作品区标题：根据人员类型返回「XX的作品」格式
// Actor→参演作品 / Director→执导作品 / Writer→编剧作品，其他→相关作品
String personWorksTitleFromCode(String? type) {
  final key = type?.trim().toLowerCase();
  switch (key) {
    case 'actor':
      return '参演作品';
    case 'director':
      return '执导作品';
    case 'writer':
      return '编剧作品';
    default:
      return '相关作品';
  }
}

// Emby 媒体类型中文标签：Movie→电影 / Series→剧集 / BoxSet→合集 / Episode→单集
String mediaTypeLabelFromCode(String? type) {
  switch (type) {
    case 'Movie':
      return '电影';
    case 'Series':
      return '剧集';
    case 'BoxSet':
      return '合集';
    case 'Episode':
      return '单集';
    default:
      if (type == null || type.isEmpty) return '作品';
      return type; // fallback: 英文原文
  }
}
