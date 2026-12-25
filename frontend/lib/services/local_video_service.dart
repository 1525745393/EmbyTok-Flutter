// 本地视频服务：根据启用的文件源聚合扫描，缓存到 SharedPreferences
// 对应 PRD《本地模式》§4.2 / §5.5
import 'dart:convert';
import 'dart:io';
import 'package:crypto/crypto.dart';
import 'package:photo_manager/photo_manager.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/file_source.dart';
import '../models/local_video_item.dart';
import '../utils/logger.dart';
import 'local_dir_scanner.dart';
import 'local_frame_extractor.dart';
import 'scrape_service.dart' show ScrapedMedia, ScrapeService;
import 'scrape_media_store.dart';

class LocalVideoService {
  static const _cacheKey = 'local_video_cache_v1';
  static const _resumePrefix = 'local_resume_';

  /// 文件名非法字符（与视图侧 _sanitizeRegex 一致）：服务层统一兜底清洗，避免各入口漏处理
  static final _invalidNameChars = RegExp(r'[\\/:*?"<>|]');

  /// 清洗文件名字符：剥离非法字符与路径分隔，返回合法文件名；空名/`.`/`..` 或清洗后为空返回 null。
  static String? sanitizeFileName(String newName) {
    final clean = newName.replaceAll(_invalidNameChars, '').trim();
    if (clean.isEmpty || clean == '.' || clean == '..') return null;
    return clean;
  }

  /// 已声明的字幕扩展名
  static const _subtitleExt = {'.srt', '.ass', '.vtt'};

  /// 请求媒体权限（Android 13+ photo_manager 自动分版本）
  /// 返回授权状态；用户拒绝后调用方引导去设置
  static Future<PermissionState> requestPermission() =>
      PhotoManager.requestPermissionExtend(
        requestOption: const PermissionRequestOption(),
      );

  /// 检查是否有"所有文件访问"权限（Android 11+ 写 .nfo/海报到视频旁需要）
  static Future<bool> hasManageExternalStorage() async {
    if (!Platform.isAndroid) return true;
    return await Permission.manageExternalStorage.isGranted;
  }

  /// 请求"所有文件访问"权限（跳转系统设置页）
  /// 返回 true 表示已授权；false 表示用户未授权，调用方应引导去应用设置
  static Future<bool> requestManageExternalStorage() async {
    if (!Platform.isAndroid) return true;
    if (await Permission.manageExternalStorage.isGranted) return true;
    await Permission.manageExternalStorage.request();
    if (await Permission.manageExternalStorage.isGranted) return true;
    // 部分国产 ROM 没有"所有文件访问"页面，直接打开应用详情页让用户手动找
    await openAppSettings();
    return false;
  }

  /// 当前权限状态
  static Future<PermissionState> currentPermission() =>
      PhotoManager.getPermissionState(
        requestOption: const PermissionRequestOption(),
      );

  /// 打开系统设置
  static Future<void> openSetting() => PhotoManager.openSetting();

  /// 扫描系统媒体库视频（photo_manager）
  Future<List<LocalVideoItem>> _scanMediaStore() async {
    final result = <LocalVideoItem>[];
    final paths = await PhotoManager.getAssetPathList(
      type: RequestType.video,
      hasAll: true,
    );
    for (final path in paths) {
      // 每个路径分页取（photo_manager 每页上限 500），避免一次拉太多或漏掉 500+ 的视频
      var offset = 0;
      while (true) {
        final assets =
            await path.getAssetListRange(start: offset, end: offset + 500);
        if (assets.isEmpty) break;
        // fileSize 是平台通道异步调用，同页 500 条并行取，避免全量刷新被串行拖慢
        final sizes = await Future.wait(assets.map((a) => a.fileSize));
        for (var i = 0; i < assets.length; i++) {
          final a = assets[i];
          // AssetEntity.duration 单位是秒
          final fileSize = sizes[i];
          result.add(LocalVideoItem(
            id: a.id,
            name: a.title ?? a.id,
            path: '', // 延迟到需要时再取 file.path
            relativePath: a.relativePath,
            sizeBytes: fileSize,
            duration: Duration(seconds: a.duration),
            width: a.width,
            height: a.height,
            mimeType: 'video/*',
            modifiedAt: a.modifiedDateTime,
            isAppDirFile: false,
            assetId: a.id,
          ));
        }
        offset += assets.length;
        if (assets.length < 500) break;
      }
    }
    return result;
  }

  /// 扫描 App 专属目录（递归常见视频扩展名）
  Future<List<LocalVideoItem>> _scanAppDir() async {
    final result = <LocalVideoItem>[];
    // 同目录的 N 个视频文件共享一次目录列出，避免对每个文件重复 listSync 阻塞主线程
    final dirCache = <String, List<FileSystemEntity>>{};
    try {
      final dirs = <Directory?>[
        await getApplicationDocumentsDirectory(),
        await getApplicationSupportDirectory(),
        await getExternalStorageDirectory(),
      ].whereType<Directory>().toList();

      for (final dir in dirs) {
        if (!dir.existsSync()) continue;
        await for (final entity
            in dir.list(recursive: true, followLinks: false)) {
          if (entity is! File) continue;
          final name = entity.path.split('/').last;
          // 与文件夹扫描一致：跳过隐藏文件（.开头）
          if (name.startsWith('.')) continue;
          final ext = _ext(entity.path);
          if (!kLocalVideoExts.contains(ext)) continue;
          try {
            final stat = entity.statSync();
            final hash = md5.convert(utf8.encode(entity.path)).toString();
            // 扫描同目录下同名字幕文件（.srt/.ass/.vtt）
            final subtitlePaths = <String>[];
            final dirName = entity.parent.path;
            final fileName = entity.path.split('/').last;
            final dot = fileName.lastIndexOf('.');
            final baseName = dot < 0 ? fileName : fileName.substring(0, dot);
            try {
              final dirEntities = dirCache.putIfAbsent(
                  dirName, () => Directory(dirName).listSync());
              for (final e in dirEntities) {
                if (e is! File) continue;
                final se = _ext(e.path);
                if (!_subtitleExt.contains(se)) continue;
                final subName = e.path.split('/').last;
                final subDot = subName.lastIndexOf('.');
                final sBase = subDot < 0
                    ? subName
                    : subName.substring(0, subDot);
                // 匹配 "视频名" 或 "视频名.zh" / "视频名.en" 等
                if (sBase == baseName || sBase.startsWith('$baseName.')) {
                  subtitlePaths.add(e.path);
                }
              }
              } catch (e) { AppLogger.warn('字幕文件解析失败', data: {'error': e.toString()}); }
            result.add(LocalVideoItem(
              id: 'app_$hash',
              name: baseName,
              path: entity.path,
              sizeBytes: stat.size,
              duration: Duration.zero, // App 目录文件时长需 MediaMetadataRetriever，懒取
              width: 0,
              height: 0,
              mimeType: 'video/$ext',
              modifiedAt: stat.modified,
              isAppDirFile: true,
              subtitlePaths: subtitlePaths,
            ));
          } catch (_) {
            // 单个文件读取失败跳过
          }
        }
      }
    } catch (_) {
      // App 目录扫描失败不影响媒体库
    }
    return result;
  }

  static String _ext(String p) {
    final i = p.lastIndexOf('.');
    return i < 0 ? '' : p.substring(i).toLowerCase();
  }

  /// 去掉路径末尾扩展名；无扩展名（lastIndexOf('.') < 0）时原样返回，避免 substring 越界
  static String _stripExt(String p) {
    final i = p.lastIndexOf('.');
    return i < 0 ? p : p.substring(0, i);
  }

  /// 全量扫描（媒体库 + App 目录），写缓存并返回
  /// 根据启用的文件源聚合扫描
  ///
  /// 文件源存储在 SharedPreferences（key: file_sources_v1），
  /// local 源走 photo_manager，localDir 走 LocalDirScanner，禁用源跳过。
  Future<List<LocalVideoItem>> scan() async {
    final sp = await SharedPreferences.getInstance();
    final raw = sp.getString('file_sources_v1');
    // 默认：手机媒体库
    final defaultSources = <Map<String, dynamic>>[
      {
        'id': 'local_default',
        'type': 'local',
        'name': '手机媒体库',
        'enabled': true
      }
    ];
    var sources = defaultSources;
    if (raw != null) {
      try {
        sources = (json.decode(raw) as List)
            .map((e) => Map<String, dynamic>.from(e as Map))
            .toList();
      } catch (e) {
        // 脏 JSON / 版本不匹配：回退默认本地源，避免全量扫描整体失败
        AppLogger.warn('文件源配置解析失败，回退默认本地源',
            data: {'error': e.toString()});
        sources = defaultSources;
      }
    }

    final all = <LocalVideoItem>[];
    // 同次扫描内多个 local 源复用同一份系统媒体库结果，避免每个源重复全量拉取
    List<LocalVideoItem>? mediaStoreCache;
    for (final s in sources) {
      final enabled = s['enabled'] as bool? ?? true;
      if (!enabled) continue;
      final type = s['type'] as String? ?? 'local';
      final sid = s['id'] as String? ?? 'local_default';
      try {
        switch (type) {
          case 'local':
            mediaStoreCache ??= await _scanMediaStore();
            for (final it in mediaStoreCache) {
              all.add(it.copyWith(sourceId: sid));
            }
            break;
          case 'localDir':
            final cfg = <String, String>{
              for (final e in (s['config'] as Map? ?? const {}).entries)
                e.key.toString(): e.value?.toString() ?? '',
            };
            // 挂载目录解析口径统一复用模型 [dirPathsFromConfig]
            final paths = dirPathsFromConfig(cfg);
            // 用户指定的媒体类型（movie/tv/short）
            final mediaType = cfg['mediaType'];
            if (paths.isNotEmpty) {
              for (final it in await LocalDirScanner().scan(paths)) {
                all.add(it.copyWith(sourceId: sid, mediaType: mediaType));
              }
            }
            break;
          // webdav/smb 源的视频通过文件源浏览页单独管理，不合并到首页
        }
      } catch (e) { AppLogger.warn('本地媒体扫描失败', data: {'error': e.toString()}); }
    }
    // App 专属目录始终包含（用户下载的视频）
    all.addAll(await _scanAppDir());
    // 去重（按 pathHash：asset 用 assetId，localDir 用真实路径，避免 path='' 空串 collapse）
    final seen = <String>{};
    all.retainWhere((e) => seen.add(e.pathHash));
    all.sort((a, b) => b.modifiedAt.compareTo(a.modifiedAt));
    await _writeCache(all);
    return all;
  }

  /// 读缓存（无权限时仍可显示上次扫描结果）
  Future<List<LocalVideoItem>> loadCache() async {
    final sp = await SharedPreferences.getInstance();
    final raw = sp.getString(_cacheKey);
    if (raw == null) return [];
    try {
      final list = json.decode(raw) as List<dynamic>;
      return list
          .map((e) => LocalVideoItem.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> _writeCache(List<LocalVideoItem> items) async {
    final sp = await SharedPreferences.getInstance();
    final json = items.map((e) => e.toJson()).toList();
    await sp.setString(_cacheKey, jsonEncode(json));
  }

  /// 删除视频：系统媒体库走 photo_manager（系统确认弹窗），App 目录走 File.delete
  Future<bool> delete(LocalVideoItem item) async {
    try {
      if (item.isAppDirFile) {
        final f = File(item.path);
        if (f.existsSync()) await f.delete();
      } else if (item.assetId != null) {
        final ok = await PhotoManager.editor.deleteWithIds([item.assetId!]);
        if (!ok.contains(item.assetId)) return false;
      } else if (item.path.isNotEmpty && File(item.path).existsSync()) {
        // localDir 共享存储文件：直接删除（需 MANAGE_EXTERNAL_STORAGE）
        await File(item.path).delete();
      }
      // 清理旁置 .nfo/海报/剧照和中央缓存
      try {
        await ScrapeMediaStore.delete(item);
      } catch (e) { AppLogger.warn('清理刮削旁置/中央缓存失败', data: {'error': e.toString()}); }
      // 清理首帧沙箱缓存（内存 + 帧文件），避免删除条目后孤儿残留
      await LocalFrameExtractor.remove(item.pathHash);
      // 清理 SharedPreferences：刮削缓存、收藏、续播位置
      try {
        final sp = await SharedPreferences.getInstance();
        await sp.remove('scrape_${item.pathHash}');
        await sp.remove('local_favorite_${item.pathHash}');
        await sp.remove('local_resume_${item.pathHash}');
        await sp.remove('local_resume_time_${item.pathHash}');
        // 兼容早期带 local_ 前缀的旧续播键，避免未被读取迁移过的残留孤儿键
        await sp.remove('${_resumePrefix}local_${item.pathHash}');
      } catch (e) { AppLogger.warn('清理本地状态缓存失败', data: {'error': e.toString()}); }
      return true;
    } catch (e) {
      // 失败原因转 bool 上报调用方（批次Q1：不再静默吞错，保留失败线索）
      AppLogger.warn('删除本地视频失败', data: {
        'pathHash': item.pathHash,
        'path': item.path,
        'error': e.toString(),
      });
      return false;
    }
  }

  // ==================== 续播位置 ====================

  /// 读本地视频续播位置（毫秒）；未记录返回 null
  /// 兼容旧版 key（`local_resume_local_<pathHash>`，早期播放器写带 local_ 前缀的键），
  /// 读到旧键数据时顺手迁移到统一 key（pathHash 为基准）。
  Future<int?> readResumeMs(String pathHash) async {
    final sp = await SharedPreferences.getInstance();
    final v = sp.getInt(_resumePrefix + pathHash);
    if (v != null) return v;
    final legacy = sp.getInt('${_resumePrefix}local_$pathHash');
    if (legacy != null) {
      await sp.setInt(_resumePrefix + pathHash, legacy);
      await sp.remove('${_resumePrefix}local_$pathHash');
      return legacy;
    }
    return null;
  }

  /// 批量读取续播位置（毫秒）；未记录或位置为 0（已看完）的条目不入表
  Future<Map<String, int>> readResumePositions(Iterable<String> pathHashes) async {
    final positions = <String, int>{};
    for (final hash in pathHashes) {
      final ms = await readResumeMs(hash);
      if (ms != null && ms > 0) positions[hash] = ms;
    }
    return positions;
  }

  /// 最近播放 pathHash → 播放时间戳（毫秒），供记录卡片展示相对播放时间
  Future<Map<String, int>> getRecentPlayTimes() async {
    final sp = await SharedPreferences.getInstance();
    const prefix = '${_resumePrefix}time_';
    final times = <String, int>{};
    for (final key in sp.getKeys()) {
      if (!key.startsWith(prefix)) continue;
      final v = sp.getInt(key);
      if (v != null && v > 0) times[key.substring(prefix.length)] = v;
    }
    return times;
  }

  /// 获取最近播放的视频 pathHash 列表（按播放时间倒序，最多 10 条）
  Future<List<String>> getRecentPlayHashes() async {
    final times = await getRecentPlayTimes();
    final entries = times.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return entries.take(10).map((e) => e.key).toList();
  }

  // ---- 本地收藏（P3）----
  static const _favoritePrefix = 'local_favorite_';

  Future<Set<String>> getFavorites() async {
    final sp = await SharedPreferences.getInstance();
    final keys = sp.getKeys().where((k) => k.startsWith(_favoritePrefix));
    return keys.map((k) => k.substring(_favoritePrefix.length)).toSet();
  }

  Future<bool> isFavorite(String pathHash) async {
    final sp = await SharedPreferences.getInstance();
    return sp.getBool(_favoritePrefix + pathHash) ?? false;
  }

  Future<void> setFavorite(String pathHash, bool fav) async {
    final sp = await SharedPreferences.getInstance();
    if (fav) {
      await sp.setBool(_favoritePrefix + pathHash, true);
    } else {
      await sp.remove(_favoritePrefix + pathHash);
    }
  }

  /// 迁移单个 pathHash 下的本地状态键（刮削缓存/续播位置/续播时间/收藏）到新 pathHash
  /// 各键按原始存储类型读迁（scrape_ 为 String、resume/time 为 int、favorite 为 bool），
  /// 跨类型 get 会返回 null；重命名/撤销后用户续播与收藏不丢失
  static Future<void> _migrateStateByHash(
      SharedPreferences sp, String oldHash, String newHash) async {
    final scrape = sp.getString('scrape_$oldHash');
    if (scrape != null) {
      await sp.setString('scrape_$newHash', scrape);
      await sp.remove('scrape_$oldHash');
    }
    final resume = sp.getInt('$_resumePrefix$oldHash');
    if (resume != null) {
      await sp.setInt('$_resumePrefix$newHash', resume);
      await sp.remove('$_resumePrefix$oldHash');
    }
    final resumeTime = sp.getInt('${_resumePrefix}time_$oldHash');
    if (resumeTime != null) {
      await sp.setInt('${_resumePrefix}time_$newHash', resumeTime);
      await sp.remove('${_resumePrefix}time_$oldHash');
    }
    final fav = sp.getBool('$_favoritePrefix$oldHash');
    if (fav != null) {
      await sp.setBool('$_favoritePrefix$newHash', fav);
      await sp.remove('$_favoritePrefix$oldHash');
    }
  }

  /// 重命名本地文件（photo_manager 资产不支持；localDir/App 目录真实文件可重命名）
  /// 返回新的路径；失败抛异常
  Future<String> renameFile(LocalVideoItem item, String newName) async {
    if (item.assetId != null) {
      throw Exception('系统媒体库文件不支持重命名');
    }
    // 服务层统一清洗非法字符与路径分隔，拒绝空名/当前目录/父目录穿越，
    // 保护所有调用方（手动输入、刮削生成、文件夹名派生），避免落到错误路径。
    final clean = sanitizeFileName(newName);
    if (clean == null) {
      throw Exception('文件名含非法字符或为空');
    }
    final oldFile = File(item.path);
    if (!await oldFile.exists()) throw Exception('文件不存在');
    final ext = _ext(item.path);
    final parent = item.path.substring(0, item.path.lastIndexOf('/'));
    final newPath = '$parent/$clean$ext';
    final target = File(newPath);
    if (await target.exists()) throw Exception('目标文件名已存在');
    await oldFile.rename(newPath);
    // P2#10 记录重命名历史用于撤销
    await _recordRename(item.path, newPath);
    // 双轨落盘：同步重命名视频旁刮削文件（传 pathHash 按实际键族清理旧缓存孤儿）
    try {
      await ScrapeMediaStore.rename(item.path, newPath,
          pathHash: item.pathHash);
    } catch (e) { AppLogger.warn('迁移刮削旁置文件失败', data: {'error': e.toString()}); }
    // 迁移本地状态：旧 pathHash → 新 pathHash
    // 覆盖刮削缓存、续播位置、续播时间戳、收藏（重命名后用户状态不丢，也不残留脏键）
    // 新键必须与扫描时的 pathHash 一致：App 目录文件 = app_<md5(path)>，localDir = localdir:<path>
    try {
      final sp = await SharedPreferences.getInstance();
      final newPathHash = item.isAppDirFile
          ? 'app_${md5.convert(utf8.encode(newPath)).toString()}'
          : 'localdir:$newPath';
      await _migrateStateByHash(sp, item.pathHash, newPathHash);
    } catch (e) { AppLogger.warn('迁移本地播放状态失败', data: {'error': e.toString()}); }
    // 首帧缓存按旧 pathHash 落盘，改名后 hash 变化，清掉旧帧避免孤儿残留（新条目按需重抽）
    await LocalFrameExtractor.remove(item.pathHash);
    return newPath;
  }

  static const _renameHistoryKey = 'rename_history';

  /// 记录重命名（old→new），最多保留 50 条
  Future<void> _recordRename(String oldPath, String newPath) async {
    try {
      final sp = await SharedPreferences.getInstance();
      final list = sp.getStringList(_renameHistoryKey) ?? [];
      list.insert(0, '$oldPath|$newPath');
      if (list.length > 50) list.removeRange(50, list.length);
      await sp.setStringList(_renameHistoryKey, list);
    } catch (e) { AppLogger.warn('记录重命名历史失败', data: {'error': e.toString()}); }
  }

  /// 获取最近重命名历史：list of (oldPath, newPath)
  Future<List<MapEntry<String, String>>> getRenameHistory() async {
    final sp = await SharedPreferences.getInstance();
    final list = sp.getStringList(_renameHistoryKey) ?? [];
    return list.map((s) {
      final i = s.indexOf('|');
      return MapEntry(s.substring(0, i), s.substring(i + 1));
    }).toList();
  }

  /// 记录重命名历史（公开方法，供文件夹重命名调用）
  Future<void> recordRename(String oldPath, String newPath) async {
    await _recordRename(oldPath, newPath);
  }

  /// 文件夹重命名后，批量迁移内部所有文件的缓存与本地状态
  /// 覆盖刮削缓存（scrape_localdir:）与续播/续播时间/收藏（local_*_localdir:），
  /// 按各键原始存储类型读迁（String/int/bool），避免跨类型读取返回 null
  Future<void> migrateFolderCache(String oldDir, String newDir) async {
    try {
      final sp = await SharedPreferences.getInstance();
      final oldDirPrefix = 'localdir:$oldDir/';
      final newDirPrefix = 'localdir:$newDir/';
      final keys = sp.getKeys().toList();
      for (final key in keys) {
        // 顺序判断：续播时间戳前缀（local_resume_time_）必须先于续播前缀（local_resume_）
        if (key.startsWith('${_resumePrefix}time_$oldDirPrefix')) {
          final v = sp.getInt(key);
          if (v != null) {
            await sp.setInt(
                key.replaceFirst('${_resumePrefix}time_$oldDirPrefix',
                    '${_resumePrefix}time_$newDirPrefix'),
                v);
            await sp.remove(key);
          }
        } else if (key.startsWith('$_resumePrefix$oldDirPrefix')) {
          final v = sp.getInt(key);
          if (v != null) {
            await sp.setInt(
                key.replaceFirst('$_resumePrefix$oldDirPrefix',
                    '$_resumePrefix$newDirPrefix'),
                v);
            await sp.remove(key);
          }
        } else if (key.startsWith('$_favoritePrefix$oldDirPrefix')) {
          final v = sp.getBool(key);
          if (v != null) {
            await sp.setBool(
                key.replaceFirst('$_favoritePrefix$oldDirPrefix',
                    '$_favoritePrefix$newDirPrefix'),
                v);
            await sp.remove(key);
          }
        } else if (key.startsWith('scrape_$oldDirPrefix')) {
          final raw = sp.getString(key);
          if (raw != null) {
            await sp.setString(
                key.replaceFirst(
                    'scrape_$oldDirPrefix', 'scrape_$newDirPrefix'),
                raw);
            await sp.remove(key);
          }
        }
      }
      // 中央沙箱同步迁移：pathHash 以 localdir:<绝对路径> 命名，目录改名后
      // md5 文件名变化，平移旧名文件到新名，避免中央元数据/图片孤儿残留
      await ScrapeMediaStore.migrateDir(oldDir, newDir);
    } catch (e) { AppLogger.warn('迁移文件夹缓存失败', data: {'error': e.toString()}); }
  }

  /// 单个文件移动后，迁移本地状态从旧路径到新路径。
  /// 覆盖刮削缓存、续播位置、续播时间戳、收藏（归类/整理后用户状态不丢，也不残留脏键）。
  /// 仅适用 localDir 共享存储文件：pathHash 以 `localdir:<绝对路径>` 命名。
  Future<void> migrateCachePath(String oldPath, String newPath) async {
    try {
      final sp = await SharedPreferences.getInstance();
      await _migrateStateByHash(sp, 'localdir:$oldPath', 'localdir:$newPath');
    } catch (e) { AppLogger.warn('迁移文件缓存失败', data: {'error': e.toString()}); }
  }

  /// 撤销最近一次重命名（文件或文件夹）
  Future<String> undoLastRename() async {
    final sp = await SharedPreferences.getInstance();
    final list = sp.getStringList(_renameHistoryKey) ?? [];
    if (list.isEmpty) throw Exception('没有可撤销的重命名');
    final first = list.first;
    final i = first.indexOf('|');
    final oldPath = first.substring(0, i);
    final newPath = first.substring(i + 1);
    await undoRenameEntry(oldPath, newPath);
    list.removeAt(0);
    await sp.setStringList(_renameHistoryKey, list);
    return oldPath;
  }

  /// 撤销指定重命名条目：恢复文件+旁置文件+缓存
  Future<void> undoRenameEntry(String oldPath, String newPath) async {
    // 1. 恢复主文件/文件夹（先判定类型：rename 后 newPath 即不存在，无法再判）
    final f = File(newPath);
    final d = Directory(newPath);
    final wasFile = await f.exists();
    if (wasFile) {
      await f.rename(oldPath);
    } else if (await d.exists()) {
      await d.rename(oldPath);
    } else {
      throw Exception('文件已不存在，无法撤销');
    }
    // 2. 恢复旁置 .nfo/海报/剧照（仅文件重命名存在旁置文件，文件夹重命名跳过）
    if (wasFile) {
      try {
        final oldBase = _stripExt(oldPath);
        final newBase = _stripExt(newPath);
        for (final suffix in [
          '.nfo',
          '-poster.jpg',
          '-backdrop.jpg',
          '-still.jpg'
        ]) {
          final oldSibling = File('$newBase$suffix');
          if (await oldSibling.exists()) {
            await oldSibling.rename('$oldBase$suffix');
          }
        }
      } catch (e) { AppLogger.warn('撤销重命名旁置文件失败', data: {'error': e.toString()}); }
    }
    // 3. 迁移缓存与本地状态：newPathHash → oldPathHash
    //    目录重命名时内部所有文件的缓存也要反向迁移
    //    单文件覆盖 App 目录（app_<md5>）与 localDir（localdir:<path>）两种键族，
    //    避免硬编码前缀导致 App 目录文件撤销后刮削缓存丢失
    try {
      await migrateFolderCache(newPath, oldPath);
      final sp = await SharedPreferences.getInstance();
      await _migrateStateByHash(
          sp,
          'app_${md5.convert(utf8.encode(newPath)).toString()}',
          'app_${md5.convert(utf8.encode(oldPath)).toString()}');
      await _migrateStateByHash(sp, 'localdir:$newPath', 'localdir:$oldPath');
    } catch (e) { AppLogger.warn('撤销重命名状态迁移失败', data: {'error': e.toString()}); }
    // 4. 清理整理时创建的空目录（从newPath父目录向上最多删3层）
    try {
      var dir = newPath.substring(0, newPath.lastIndexOf('/'));
      for (var i = 0; i < 3; i++) {
        final d = Directory(dir);
        if (!await d.exists()) break;
        final contents = await d.list().toList();
        if (contents.isNotEmpty) break;
        await d.delete();
        dir = dir.substring(0, dir.lastIndexOf('/'));
      }
    } catch (e) { AppLogger.warn('清理空目录失败', data: {'error': e.toString()}); }
  }

  /// 根据刮削元数据一键重命名文件
  /// 电影: "标题 (年份).ext"
  /// 剧集: "标题 S01E01.ext"（从文件名/父目录解析集数）
  Future<String> renameByScraped(LocalVideoItem item, ScrapedMedia s) async {
    if (item.assetId != null) throw Exception('系统媒体库文件不支持重命名');
    final safeTitle = (s.title).replaceAll(RegExp(r'[\\/:*?"<>|]'), '').trim();
    String newName;
    if (s.type == 'tv') {
      // 优先使用刮削的季集号，其次从文件名提取
      String? se;
      if (s.season != null && s.episode != null) {
        se =
            'S${s.season!.toString().padLeft(2, '0')}E${s.episode!.toString().padLeft(2, '0')}';
      } else {
        // 复用统一季集解析（支持 EP01/第X集/纯数字编号等变体，season 兜底 1）
        final ep = ScrapeService.extractEpisode(item.name);
        if (ep != null) {
          se =
              'S${ep.season.toString().padLeft(2, '0')}E${ep.episode.toString().padLeft(2, '0')}';
        }
      }
      newName = se != null ? '$safeTitle $se' : safeTitle;
    } else if (s.year != null) {
      newName = '$safeTitle (${s.year})';
    } else {
      newName = safeTitle;
    }
    return renameFile(item, newName);
  }
}
