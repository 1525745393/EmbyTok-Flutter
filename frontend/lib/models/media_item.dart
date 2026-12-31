// 媒体项模型：电影/剧集/集数/音乐视频等（支持 Emby 原生字段与简化字段）

import 'media_source.dart';
import 'person.dart';
import 'subtitle_track.dart';
import 'user_data.dart';

/// 章节信息（Emby /Items/{id} 的 Chapters 字段）
class VideoChapter {
  const VideoChapter({
    required this.startPositionTicks,
    required this.name,
    this.imagePath,
  });

  factory VideoChapter.fromJson(Map<String, dynamic> json) {
    return VideoChapter(
      startPositionTicks:
          (json['StartPositionTicks'] as num?)?.toInt() ?? 0,
      name: (json['Name'] as String?) ?? '章节',
      imagePath: json['ImagePath'] as String?,
    );
  }

  /// 起始时间（ticks，1 tick = 100ns）
  final int startPositionTicks;

  /// 章节名称
  final String name;

  /// 章节缩略图路径（Emby 相对路径，可拼 serverUrl/Items/{itemId}/Images/Chapter/{index}）
  final String? imagePath;

  /// 起始时间（秒）
  double get startPositionSeconds => startPositionTicks / 10000000.0;
}

// 类型安全转换：将动态值解析为 int，支持 String 形式的数字（如 "2023"）
// 避免脏数据导致 type 'String' is not a subtype of type 'int?' 崩溃
int? _parseIntDynamic(dynamic value) {
  if (value == null) return null;
  if (value is int) return value;
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value);
  return null;
}

// 类型安全转换：将动态值解析为 num，支持 String 形式的数字（如 "8.5"）
num? _parseNumDynamic(dynamic value) {
  if (value == null) return null;
  if (value is num) return value;
  if (value is String) return num.tryParse(value);
  return null;
}

class MediaItem {
  const MediaItem({
    required this.id,
    required this.title,
    required this.type,
    this.seriesName,
    this.seriesId,
    this.indexNumber,
    this.parentIndexNumber,
    this.productionYear,
    this.runtimeTicks,
    this.durationSeconds,
    this.overview,
    this.communityRating,
    this.rating,
    this.year,
    this.genres,
    this.genreNames,
    this.studioNames,
    this.people,
    this.imageTags,
    this.backdropImageTags,
    this.thumbnailUrl,
    this.userData,
    this.isFavorite,
    this.mediaSources,
    this.playbackUrl,
    this.chapters,
    this.rawJson,
    this.isLocalFile = false,
    this.localPath,
    this.localNetworkUrl,
  });

  // 从 JSON 解析（同时支持 Emby 原生 PascalCase 与简化 snake_case）
  factory MediaItem.fromJson(Map<String, dynamic> json) {
    // 字段兼容解析
    final id = (json['Id'] as String?) ?? (json['id'] as String?) ?? '';
    final title = (json['Name'] as String?) ?? (json['title'] as String?) ?? '';
    final type =
        (json['Type'] as String?) ?? (json['type'] as String?) ?? 'Movie';
    final seriesName = (json['SeriesName'] as String?) ??
        (json['series_name'] as String?) ??
        (json['seriesName'] as String?);
    final seriesId = (json['SeriesId'] as String?) ??
        (json['series_id'] as String?) ??
        (json['seriesId'] as String?);
    // 类型安全：IndexNumber 字段可能是字符串数字（如脏数据），需降级处理避免崩溃
    final indexNumber = _parseIntDynamic(json['IndexNumber']) ??
        _parseIntDynamic(json['index_number']) ??
        _parseIntDynamic(json['indexNumber']);
    final parentIndexNumber = _parseIntDynamic(json['ParentIndexNumber']) ??
        _parseIntDynamic(json['parent_index_number']) ??
        _parseIntDynamic(json['parentIndexNumber']);

    // 年份
    final productionYear = _parseIntDynamic(json['ProductionYear']) ??
        _parseIntDynamic(json['production_year']) ??
        _parseIntDynamic(json['year']);

    // 评分
    final communityRatingNum = _parseNumDynamic(json['CommunityRating']) ??
        _parseNumDynamic(json['community_rating']) ??
        _parseNumDynamic(json['communityRating']) ??
        _parseNumDynamic(json['rating']);
    final communityRating = communityRatingNum?.toDouble();

    // 时长
    // 类型安全：RunTimeTicks 可能是字符串数字，需降级处理
    final runtimeTicks = _parseIntDynamic(json['RunTimeTicks']) ??
        _parseIntDynamic(json['run_time_ticks']) ??
        _parseIntDynamic(json['runtime_ticks']) ??
        _parseIntDynamic(json['runtimeTicks']);
    final runtimeSec = runtimeTicks != null
        ? runtimeTicks / 10000000.0
        : (_parseNumDynamic(json['duration_seconds']) ??
                _parseNumDynamic(json['durationSeconds']))
            ?.toDouble();

    // 简介
    final overview =
        (json['Overview'] as String?) ?? (json['overview'] as String?);

    // 类型
    List<String>? genres;
    List<String>? genreNames;
    // 类型安全：Genres 字段可能不是 List（如脏数据返回 String），需降级处理避免崩溃
    final genresDynamic =
        (json['Genres'] is List ? json['Genres'] as List<dynamic> : null) ??
            (json['genres'] is List ? json['genres'] as List<dynamic> : null);
    if (genresDynamic != null) {
      genreNames = genresDynamic.map((e) => e.toString()).toList();
      genres = genreNames;
    }

    // 工作室
    List<String>? studioNames;
    final studiosDynamic = json['Studios'] as List<dynamic>?;
    if (studiosDynamic != null) {
      studioNames = studiosDynamic.map((e) {
        if (e is Map) return (e['Name'] as String?) ?? e.toString();
        return e.toString();
      }).toList();
    }

    // 人员
    List<Person>? people;
    final peopleDynamic = json['People'] as List<dynamic>?;
    if (peopleDynamic != null && peopleDynamic.isNotEmpty) {
      people = peopleDynamic
          .map((e) => Person.fromJson(e as Map<String, dynamic>))
          .toList();
    }

    // 图片 tags
    Map<String, String>? imageTags;
    // 类型安全：ImageTags 字段可能不是 Map（如脏数据返回 String），需降级处理避免崩溃
    final imageTagsDynamic = (json['ImageTags'] is Map<String, dynamic>
            ? json['ImageTags'] as Map<String, dynamic>
            : null) ??
        (json['image_tags'] is Map<String, dynamic>
            ? json['image_tags'] as Map<String, dynamic>
            : null);
    if (imageTagsDynamic != null && imageTagsDynamic.isNotEmpty) {
      final tags = <String, String>{};
      imageTagsDynamic.forEach((key, value) {
        tags[key] = value.toString();
      });
      imageTags = tags;
    }

    // 背景图 tag 列表
    List<String>? backdropImageTags;
    final backdropDynamic = json['BackdropImageTags'] as List<dynamic>?;
    if (backdropDynamic != null && backdropDynamic.isNotEmpty) {
      backdropImageTags = backdropDynamic.map((e) => e.toString()).toList();
    }

    // 缩略图 URL（直接构造，简化字段）
    final thumbnailUrl =
        json['thumbnail_url'] as String? ?? json['thumbnailUrl'] as String?;

    // 播放源
    List<MediaSource>? mediaSources;
    final mediaSourcesDynamic = json['MediaSources'] as List<dynamic>? ??
        json['media_sources'] as List<dynamic>?;
    if (mediaSourcesDynamic != null && mediaSourcesDynamic.isNotEmpty) {
      mediaSources = mediaSourcesDynamic
          .map((e) => MediaSource.fromJson(e as Map<String, dynamic>))
          .toList();
    }

    // 用户数据
    // 类型安全：UserData 字段可能不是 Map（如脏数据返回 String），需降级处理避免崩溃
    final userDataDynamic = (json['UserData'] is Map<String, dynamic>
            ? json['UserData'] as Map<String, dynamic>
            : null) ??
        (json['user_data'] is Map<String, dynamic>
            ? json['user_data'] as Map<String, dynamic>
            : null);
    final userData =
        userDataDynamic != null ? UserData.fromJson(userDataDynamic) : null;

    // 兼容字段：收藏、播放 URL
    final isFavorite = userData?.isFavorite ??
        (json['is_favorite'] as bool?) ??
        (json['isFavorite'] as bool?) ??
        false;
    final playbackUrl =
        json['playback_url'] as String? ?? json['playbackUrl'] as String?;

    // 章节列表（Emby Chapters 字段）
    List<VideoChapter>? chapters;
    final chaptersDynamic = json['Chapters'];
    if (chaptersDynamic is List) {
      chapters = chaptersDynamic
          .whereType<Map<String, dynamic>>()
          .map(VideoChapter.fromJson)
          .toList();
    }

    return MediaItem(
      id: id,
      title: title,
      type: type,
      seriesName: seriesName,
      seriesId: seriesId,
      indexNumber: indexNumber,
      parentIndexNumber: parentIndexNumber,
      productionYear: productionYear,
      year: productionYear,
      runtimeTicks: runtimeTicks,
      durationSeconds: runtimeSec,
      overview: overview,
      communityRating: communityRating,
      rating: communityRating,
      genres: genres,
      genreNames: genreNames,
      studioNames: studioNames,
      people: people,
      imageTags: imageTags,
      backdropImageTags: backdropImageTags,
      thumbnailUrl: thumbnailUrl,
      userData: userData,
      isFavorite: isFavorite,
      mediaSources: mediaSources,
      playbackUrl: playbackUrl,
      chapters: chapters,
      rawJson: json,
    );
  }

  /// 本地媒体库视频：不是 Emby 服务器 item
  final bool isLocalFile;

  /// 本地文件绝对路径（isLocalFile=true 时使用）
  final String? localPath;

  /// 网络源（WebDAV/SMB）播放地址（本地源但走 HTTP 时使用）
  final String? localNetworkUrl;
  // 基本信息
  final String id;
  final String title;
  final String type; // Movie/Series/Episode/MusicVideo/...
  final String? seriesName; // 剧集名（集数项的归属剧集）
  final String? seriesId; // 剧集 ID（用于 NextUp 查询）
  final int? indexNumber; // 集序号（集数）
  final int? parentIndexNumber; // 季序号
  final int? productionYear; // 制作年份
  final int? runtimeTicks; // 时长（Emby tick，1 tick = 100ns）
  final double? durationSeconds; // 时长（秒），可选，若 runtimeTicks 存在则用其计算
  final String? overview; // 简介
  final double? communityRating; // 社区评分（1-10）
  final double? rating; // 兼容字段，与 communityRating 同义
  final int? year; // 兼容字段，与 productionYear 同义
  // 类型/演员/工作室
  final List<String>? genres;
  final List<String>? genreNames;
  final List<String>? studioNames;
  final List<Person>? people;

  // 图片
  final Map<String, String>? imageTags; // Primary/Backdrop/Thumb/Logo/Art...
  final List<String>? backdropImageTags; // 背景图列表
  final String? thumbnailUrl; // 兼容字段

  // 状态（收藏、播放进度等）
  final UserData? userData;
  final bool? isFavorite; // 兼容字段，与 userData.isFavorite 同义

  // 播放
  final List<MediaSource>? mediaSources;
  final String? playbackUrl; // 兼容字段

  /// 章节列表（Emby Chapters 字段，无章节时为 null/空）
  final List<VideoChapter>? chapters;

  // 原始 JSON（用于访问未映射字段，如 PlaylistItemId）
  final Map<String, dynamic>? rawJson;

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'type': type,
        'series_name': seriesName,
        'series_id': seriesId,
        'index_number': indexNumber,
        'parent_index_number': parentIndexNumber,
        'production_year': productionYear,
        'runtime_ticks': runtimeTicks,
        'duration_seconds': durationSeconds,
        'overview': overview,
        'community_rating': communityRating,
        'rating': communityRating,
        'year': productionYear,
        'genre_names': genreNames,
        'studio_names': studioNames,
        'people': people?.map((p) => p.toJson()).toList(),
        'image_tags': imageTags,
        'backdrop_image_tags': backdropImageTags,
        'thumbnail_url': thumbnailUrl,
        'user_data': userData?.toJson(),
        'is_favorite': isFavorite,
      };

  // ============================
  // 便捷属性
  // ============================

  // 统一的时长读取（秒）：优先 runtimeTicks，其次 durationSeconds
  double get durationSec {
    final ticks = runtimeTicks;
    if (ticks != null) return ticks / 10000000.0;
    return durationSeconds ?? 0.0;
  }

  // 格式化的时长显示（如 "1h 30m" 或 "45 分钟"）
  String get formattedDuration {
    final sec = durationSec;
    if (sec <= 0) return '';
    final totalMinutes = sec ~/ 60;
    final hours = totalMinutes ~/ 60;
    final minutes = totalMinutes % 60;
    if (hours > 0) {
      return minutes > 0 ? '${hours}h ${minutes}m' : '${hours}h';
    }
    return '$minutes 分钟';
  }

  // 最终展示用的年份（productionYear / year 都兼容）
  int? get displayYear => productionYear ?? year;

  // 合并的类型名称列表（取第一个非空）
  List<String> get displayGenres => genreNames ?? genres ?? const <String>[];

  // 有效评分：取 communityRating / rating 第一个有效值
  double? get displayRating => communityRating ?? rating;

  // PR #89：用户对该 item 的评分（从 userData.rating 读取）
  // - null = 用户未评分
  // - 区别于 displayRating（社区评分）
  // - 用法：推荐时按用户评分加权
  double? get userRating => userData?.rating;

  // 加入日期（从 rawJson 读取 DateCreated）
  DateTime? get dateCreated {
    final raw = rawJson?['DateCreated'] as String?;
    if (raw == null || raw.isEmpty) return null;
    return DateTime.tryParse(raw);
  }

  // 家长评级（从 rawJson 读取 OfficialRating）
  String? get officialRating => rawJson?['OfficialRating'] as String?;

  // 影评人评分（从 rawJson 读取 CriticRating）
  double? get criticRating {
    final raw = rawJson?['CriticRating'];
    if (raw == null) return null;
    return (raw as num).toDouble();
  }

  // 文件名/路径（从 rawJson 读取 Path）
  String? get path => rawJson?['Path'] as String?;

  /// 是否为本地条目（本地文件，或 id 带 `local_` 前缀）。
  /// 本地条目不向 Emby 服务端上报播放状态：服务端 OnPlaybackProgress 会对
  /// ItemId 强制 Guid 解析，`local_` 前缀等非 Guid、非纯数字 id 会触发 500。
  bool get isLocalPlayback => isLocalFile || id.startsWith('local_');

  /// 是否为 ISO 原盘文件（Emby 的 /Videos/{id}/stream 端点对 ISO 会挂起，
  /// 需要改用 /Items/{id}/Download 并由支持 ISO 的引擎（VLC）播放）
  bool get isIso {
    final p = path?.toLowerCase() ?? '';
    final name = (rawJson?['Name'] as String? ?? '').toLowerCase();
    return p.endsWith('.iso') || name.endsWith('.iso');
  }

  /// 构造 ISO 原盘的 Download URL（不走 stream 端点）
  String? computeIsoDownloadUrl(String? serverUrl, String? token) {
    if (serverUrl == null || serverUrl.isEmpty) return null;
    final base = serverUrl.endsWith('/')
        ? serverUrl.substring(0, serverUrl.length - 1)
        : serverUrl;
    return '$base/Items/$id/Download?api_key=$token';
  }

  // 排序用名称（从 rawJson 读取 SortName）
  String? get sortName => rawJson?['SortName'] as String?;

  // 主媒体源（第一个媒体源）
  MediaSource? get primaryMediaSource {
    final sources = mediaSources;
    if (sources == null || sources.isEmpty) return null;
    return sources.first;
  }

  // 视频宽度（主媒体源；列表响应常不带 MediaSources，回退顶层 Width 兜底）
  int? get videoWidth => primaryMediaSource?.width ??
      _parseIntDynamic(rawJson?['Width']) ??
      _parseIntDynamic(rawJson?['width']);

  // 视频高度（主媒体源；列表响应常不带 MediaSources，回退顶层 Height 兜底）
  int? get videoHeight => primaryMediaSource?.height ??
      _parseIntDynamic(rawJson?['Height']) ??
      _parseIntDynamic(rawJson?['height']);

  // 多播放器 PRD R4：自动检测杜比 Vision（主媒体源的视频流）
  bool get isDolbyVision => primaryMediaSource?.mediaStreams
          .any((s) => s.isDolbyVision && s.type == 'Video') ??
      false;

  // 多播放器 PRD R4：自动检测 HDR10（主媒体源的视频流）
  bool get isHdr => primaryMediaSource?.mediaStreams
          .any((s) => s.isHdr && s.type == 'Video') ??
      false;

  // 视频分辨率（像素数，用于排序比较）
  int get videoResolutionPixels {
    final w = videoWidth ?? 0;
    final h = videoHeight ?? 0;
    return w * h;
  }

  // 媒体容器类型（主媒体源）
  String? get container => primaryMediaSource?.container;

  // 文件大小（字节，主媒体源）
  int? get fileSize => primaryMediaSource?.size;

  // 比特率（主媒体源）
  int? get bitrate => primaryMediaSource?.bitrate;

  // 播放次数
  int get playCount => userData?.playCount ?? 0;

  // 最后播放日期
  DateTime? get lastPlayedDate {
    final raw = userData?.lastPlayedDate;
    if (raw == null || raw.isEmpty) return null;
    return DateTime.tryParse(raw);
  }

  bool get hasImage {
    final tags = imageTags;
    return tags != null && tags.isNotEmpty;
  }

  bool get hasBackdrop {
    final tags = backdropImageTags;
    return tags != null && tags.isNotEmpty;
  }

  bool get hasProgress {
    final data = userData;
    return data != null && data.playbackPositionTicks > 0;
  }

  // 播放进度百分比（0.0 ~ 1.0），统一进度计算逻辑
  double get progressPercent {
    final data = userData;
    if (data == null || data.playbackPositionTicks <= 0) return 0.0;
    final durSec = durationSec;
    if (durSec <= 0) return 0.0;
    return (data.playbackPositionTicks / 10000000.0 / durSec).clamp(0.0, 1.0);
  }

  bool get isWatched => userData?.played ?? false;

  // 类型判断：统一封装 type 字符串比较，避免分散的 toLowerCase() 硬编码
  bool get isMovie => type.toLowerCase() == 'movie';
  bool get isSeries => type.toLowerCase() == 'series';
  bool get isEpisode => type.toLowerCase() == 'episode';
  bool get isBoxSet => type.toLowerCase() == 'boxset';
  bool get isPerson => type.toLowerCase() == 'person';
  bool get isMusicVideo => type.toLowerCase() == 'musicvideo';
  bool get isFolder => type.toLowerCase() == 'folder' || type.toLowerCase() == 'collectionfolder';

  /// 是否为可直接播放的媒体类型。
  /// 合集（BoxSet）、人物（Person）、文件夹等不可播类型不应展示播放按钮或进入播放页。
  bool get canPlay {
    final t = type.toLowerCase();
    return t == 'movie' ||
        t == 'episode' ||
        t == 'video' ||
        t == 'musicvideo' ||
        t == 'series';
  }

  // 判断是否为横屏视频（根据媒体源的宽高）
  bool get isLandscape {
    final sources = mediaSources;
    if (sources == null || sources.isEmpty) return true; // 默认显示为横屏
    for (final source in sources) {
      if (source.isLandscape) return true;
      if (source.isPortrait) return false;
    }
    return true; // 默认显示为横屏
  }

  // 判断是否为竖屏视频（根据媒体源的宽高）
  bool get isPortrait {
    final sources = mediaSources;
    if (sources == null || sources.isEmpty) return false;
    for (final source in sources) {
      if (source.isPortrait) return true;
      if (source.isLandscape) return false;
    }
    return false;
  }

  // 获取所有字幕轨道（从 mediaSources 的 subtitleStreams 提取）
  List<SubtitleTrack> get subtitleTracks {
    final sources = mediaSources;
    if (sources == null || sources.isEmpty) {
      return const <SubtitleTrack>[];
    }
    final tracks = <SubtitleTrack>[];
    for (final source in sources) {
      for (final stream in source.subtitleStreams) {
        // 多 MediaSource 时轨道 index 可能重复，用 sourceId:index 保证唯一
        final trackId = '${source.id}:${stream.index}';
        tracks.add(SubtitleTrack(
          id: trackId,
          name: stream.displayTitle ?? '',
          language: stream.language ?? '',
          // codec 为空时默认按 srt 解析
          format: (stream.codec ?? '').isEmpty ? 'srt' : stream.codec!,
          isDefault: stream.isDefault,
          isForced: stream.isForced,
          url: stream.deliveryUrl,
        ));
      }
    }
    return tracks;
  }

  // 获取所有音轨（从 mediaSources 的 audioStreams 提取）
  List<MediaStream> get audioTracks {
    final sources = mediaSources;
    if (sources == null || sources.isEmpty) return const [];
    for (final source in sources) {
      if (source.audioStreams.isNotEmpty) return source.audioStreams;
    }
    return const [];
  }

  // 字幕 cues（从 subtitleCues 字段，或从 mediaSources 的 subtitleCues ）
  List<SubtitleCue>? get subtitleCues {
    // 优先从 rawJson 读取（如果已缓存的话）
    final cuesJson = rawJson?['subtitleCues'] as List<dynamic>?;
    if (cuesJson != null && cuesJson.isNotEmpty) {
      return cuesJson
          .map((c) => SubtitleCue(
                Duration(milliseconds: c['start_ms'] as int? ?? 0),
                Duration(milliseconds: c['end_ms'] as int? ?? 0),
                c['text'] as String? ?? '',
              ))
          .toList();
    }
    return null;
  }

  // 演示模式：demo index → TMDB poster path（真实电影海报）
  static const Map<int, String> _demoPosters = {
    0: '/gEU2QniE6E77NI6lCU6MxlNBvIx.jpg', // 星际穿越
    1: '/9gk7adHYeDk6vihnYdoV8iSdOv5.jpg', // 盗梦空间
    2: '/9cqNxx0GxF0bflZmeSMuL5tnGzr.jpg', // 肖申克的救赎
    3: '/9xjZS2rlVxm8SFx8kPC3aIGCOJk.jpg', // 泰坦尼克号
    4: '/jRXYjXNq0Cs2TcJjLkki24MLp7u.jpg', // 阿凡达
  };

  // 生成图片 URL（需要 Emby 服务器 URL 与 api_key/token）
  // type: Primary/Backdrop/Thumb/Art/Logo/Box/BoxRear
  String? imageUrl(
    String type, {
    String? embyServerUrl,
    String? apiKey,
    int maxWidth = 800,
  }) {
    // TMDB 演示数据：ImageTags 存的是 poster_path，直拼 TMDB CDN
    if (id.startsWith('tmdb_')) {
      String? path;
      if (type == 'Backdrop') {
        final bts = backdropImageTags;
        path = (bts != null && bts.isNotEmpty) ? bts.first : null;
      }
      path ??= imageTags?[type] ?? imageTags?['Primary'];
      if (path == null || path.isEmpty || !path.startsWith('/')) return null;
      final w = maxWidth <= 200
          ? 'w200'
          : maxWidth <= 300
              ? 'w300'
              : maxWidth <= 500
                  ? 'w500'
                  : 'w780';
      return 'https://image.tmdb.org/t/p/$w$path';
    }
    // 演示模式：优先用 TMDB 真实海报，未收录的回退 picsum
    if (id.startsWith('demo_')) {
      final idx = int.tryParse(id.replaceFirst('demo_', '')) ?? 0;
      final poster = _demoPosters[idx];
      if (poster != null && type == 'Primary') {
        final w = maxWidth <= 200 ? 'w200' : (maxWidth <= 300 ? 'w300' : 'w500');
        return 'https://image.tmdb.org/t/p/$w$poster';
      }
      final seed = 'embytok_$id';
      final h = type == 'Primary' ? (maxWidth * 1.5).round() : (maxWidth * 9 ~/ 16);
      return 'https://picsum.photos/seed/$seed/$maxWidth/$h';
    }
    final url = embyServerUrl;
    if (url == null || url.isEmpty) return thumbnailUrl;
    final tags = imageTags;
    if (tags == null || !tags.containsKey(type)) return null;
    final tag = tags[type];
    if (tag == null) return null;
    final key = apiKey ?? '';
    final tagParam = Uri.encodeQueryComponent(tag);
    return '$url/Items/$id/Images/$type?MaxWidth=$maxWidth&Tag=$tagParam&Format=jpg${key.isNotEmpty ? '&api_key=$key' : ''}';
  }

  // 获取主要海报/封面 URL（Primary 类型）
  String? primaryUrl(
      {String? embyServerUrl, String? apiKey, int maxWidth = 500}) {
    return imageUrl('Primary',
        embyServerUrl: embyServerUrl, apiKey: apiKey, maxWidth: maxWidth);
  }

  // 获取背景图 URL（从 BackdropImageTags 列表取第一个 tag）
  String? backdropUrl(
      {String? embyServerUrl, String? apiKey, int maxWidth = 1280}) {
    // TMDB 演示数据：直拼 TMDB CDN
    if (id.startsWith('tmdb_')) {
      final bts = backdropImageTags;
      if (bts == null || bts.isEmpty) return null;
      final path = bts.first;
      if (path.isEmpty || !path.startsWith('/')) return null;
      final w = maxWidth <= 780 ? 'w780' : 'w1280';
      return 'https://image.tmdb.org/t/p/$w$path';
    }
    // 演示模式
    if (id.startsWith('demo_')) {
      return 'https://picsum.photos/seed/embytok_${id}_bg/$maxWidth/${(maxWidth * 9 ~/ 16)}';
    }
    final url = embyServerUrl;
    if (url == null || url.isEmpty) return null;
    // Emby 返回的 Backdrop tag 优先在 BackdropImageTags（List<String>）中，
    // 兼容旧版 ImageTags['Backdrop']（Map）格式。
    List<String>? tags = backdropImageTags;
    if (tags == null || tags.isEmpty) {
      final mapTag = imageTags?['Backdrop'];
      if (mapTag is String && mapTag.isNotEmpty) {
        tags = [mapTag];
      }
    }
    if (tags == null || tags.isEmpty) return null;
    final tag = tags.first;
    if (tag.isEmpty) return null;
    final key = apiKey ?? '';
    final tagParam = Uri.encodeQueryComponent(tag);
    return '$url/Items/$id/Images/Backdrop?MaxWidth=$maxWidth&Tag=$tagParam&Format=jpg${key.isNotEmpty ? '&api_key=$key' : ''}';
  }

  // 动态构造 Emby 视频流播放 URL
  // Emby API 不返回 playbackUrl，需要根据服务器地址和 token 动态构造
  String? computePlaybackUrl(String? embyServerUrl, String? token) {
    if (embyServerUrl == null || embyServerUrl.isEmpty) return null;
    if (token == null || token.isEmpty) return null;
    final encodedToken = Uri.encodeQueryComponent(token);
    return '$embyServerUrl/Videos/$id/stream?api_key=$encodedToken&Static=true';
  }

  // 构造 Direct Stream URL（Remux 不重编码）
  // 用于 Direct Play 失败后的第一级降级
  String? computeDirectStreamUrl(String? embyServerUrl, String? token) {
    if (embyServerUrl == null || embyServerUrl.isEmpty) return null;
    if (token == null || token.isEmpty) return null;
    final encodedToken = Uri.encodeQueryComponent(token);
    final sources = mediaSources;
    final mediaSourceId =
        sources != null && sources.isNotEmpty ? sources.first.id : null;
    final msIdParam =
        mediaSourceId != null ? '&MediaSourceId=$mediaSourceId' : '';
    return '$embyServerUrl/Videos/$id/stream.mp4?api_key=$encodedToken'
        '&VideoCodec=h264,hevc,av1&AudioCodec=aac,mp3,ac3'
        '&AllowVideoStreamCopy=true&AllowAudioStreamCopy=true$msIdParam';
  }

  // 构造 HLS 转码 URL（最后一级降级）
  /// [maxVideoBitrate] 视频码率上限（bps），移动数据时传入较小值节省流量
  String? computeHlsUrl(String? embyServerUrl, String? token,
      {String? playSessionId, int? maxVideoBitrate}) {
    if (embyServerUrl == null || embyServerUrl.isEmpty) return null;
    if (token == null || token.isEmpty) return null;
    final encodedToken = Uri.encodeQueryComponent(token);
    final sources = mediaSources;
    final mediaSourceId =
        sources != null && sources.isNotEmpty ? sources.first.id : null;
    final msIdParam =
        mediaSourceId != null ? '&MediaSourceId=$mediaSourceId' : '';
    final sessionParam =
        playSessionId != null ? '&PlaySessionId=$playSessionId' : '';
    final bitrate = maxVideoBitrate ?? 20000000;
    return '$embyServerUrl/Videos/$id/master.m3u8?api_key=$encodedToken'
        '&VideoCodec=h264&AudioCodec=aac,mp3,ac3'
        '&VideoBitrate=$bitrate&AudioBitrate=320000'
        '&TranscodingMaxAudioChannels=2'
        '&SegmentContainer=ts&MinSegments=1&BreakOnNonKeyFrames=True'
        '&AllowVideoStreamCopy=true&AllowAudioStreamCopy=true'
        '$msIdParam$sessionParam';
  }

  // 获取认证 HTTP 请求头（用于 video_player 插件和 CachedNetworkImage）
  //
  // 同时返回 X-Emby-Authorization（含 Token 内嵌，Emby 规范要求）
  // 和 X-Emby-Token（向后兼容旧版服务器）。
  // 仅返回 X-Emby-Token 不满足部分 Emby 版本的鉴权要求，会导致 401。
  Map<String, String> authHeaders(String? token) {
    if (token == null || token.isEmpty) return {};
    return {
      'X-Emby-Authorization': 'MediaBrowser Client="EmbyTok", Device="Mobile",'
          ' DeviceId="embytok-client", Version="1.0.0", Token="$token"',
      'X-Emby-Token': token,
    };
  }

  // 获取缩略图 URL（带认证信息）
  // 优先使用 Emby 图片 URL，fallback 到 thumbnailUrl
  String? thumbnailUrlWithAuth(String? embyServerUrl, String? apiKey,
      {int maxWidth = 400}) {
    // 如果有 Emby 服务器地址和图片标签，构造 Emby 图片 URL
    if (embyServerUrl != null && embyServerUrl.isNotEmpty) {
      final embUrl = primaryUrl(
          embyServerUrl: embyServerUrl, apiKey: apiKey, maxWidth: maxWidth);
      if (embUrl != null) return embUrl;
    }
    // Fallback 到直接 URL
    return thumbnailUrl;
  }

  // 复制并修改部分字段
  MediaItem copyWith({
    String? id,
    String? title,
    String? type,
    String? seriesName,
    String? seriesId,
    int? indexNumber,
    int? parentIndexNumber,
    int? productionYear,
    int? runtimeTicks,
    double? durationSeconds,
    String? overview,
    double? communityRating,
    List<String>? genres,
    List<String>? genreNames,
    List<String>? studioNames,
    List<Person>? people,
    Map<String, String>? imageTags,
    List<String>? backdropImageTags,
    String? thumbnailUrl,
    UserData? userData,
    bool? isFavorite,
    List<MediaSource>? mediaSources,
    String? playbackUrl,
    Map<String, dynamic>? rawJson,
  }) {
    return MediaItem(
      id: id ?? this.id,
      title: title ?? this.title,
      type: type ?? this.type,
      seriesName: seriesName ?? this.seriesName,
      seriesId: seriesId ?? this.seriesId,
      indexNumber: indexNumber ?? this.indexNumber,
      parentIndexNumber: parentIndexNumber ?? this.parentIndexNumber,
      productionYear: productionYear ?? this.productionYear,
      year: productionYear ?? year,
      runtimeTicks: runtimeTicks ?? this.runtimeTicks,
      durationSeconds: durationSeconds ?? this.durationSeconds,
      overview: overview ?? this.overview,
      communityRating: communityRating ?? this.communityRating,
      rating: communityRating ?? this.communityRating ?? rating,
      genres: genres ?? this.genres,
      genreNames: genreNames ?? this.genreNames,
      studioNames: studioNames ?? this.studioNames,
      people: people ?? this.people,
      imageTags: imageTags ?? this.imageTags,
      backdropImageTags: backdropImageTags ?? this.backdropImageTags,
      thumbnailUrl: thumbnailUrl ?? this.thumbnailUrl,
      userData: userData ?? this.userData,
      isFavorite: isFavorite ?? this.isFavorite,
      mediaSources: mediaSources ?? this.mediaSources,
      playbackUrl: playbackUrl ?? this.playbackUrl,
      rawJson: rawJson ?? this.rawJson,
    );
  }
}
