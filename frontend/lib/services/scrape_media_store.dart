// 刮削元数据与图片本地落盘（双轨）
// - App 目录视频（isAppDirFile=true）：存视频旁 {name}.nfo + {name}-poster/backdrop/still.jpg
// - 媒体库视频（assetId）：集中存 scrape_media/{metadata,posters,backdrops,stills}/{pathHash}.xxx
// - 演员头像共享：scrape_media/cast/{personId}.jpg
// 展示时本地文件优先，缺失时 fallback TMDB CDN URL
import 'dart:convert';
import 'dart:io';
import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/local_video_item.dart';
import '../utils/json_isolate.dart';
import '../utils/logger.dart';
import 'scrape_service.dart';
import 'tmdb_service.dart';
import 'local_frame_extractor.dart';

class ScrapeMediaStore {
  static const _centralDir = 'scrape_media';

  // ---- 路径拼接（不依赖 path 包）----
  static String _join(String a, String b) => a.endsWith('/') ? '$a$b' : '$a/$b';

  static String _extOf(String p) {
    final i = p.lastIndexOf('.');
    final s = p.lastIndexOf('/');
    if (i < 0 || i < s) return '';
    return p.substring(i);
  }

  static String _baseName(String p) {
    final s = p.lastIndexOf('/');
    final b = s >= 0 ? p.substring(s + 1) : p;
    final i = b.lastIndexOf('.');
    return i > 0 ? b.substring(0, i) : b;
  }

  // pathHash 可能含 / : 等字符，做 md5 作为安全文件名
  static String _safeName(String pathHash) =>
      md5.convert(utf8.encode(pathHash)).toString();

  // ---- 目录 ----
  static Future<Directory> _centralRoot() async {
    final docs = await getApplicationDocumentsDirectory();
    final d = Directory(_join(docs.path, _centralDir));
    if (!await d.exists()) await d.create(recursive: true);
    return d;
  }

  static Future<Directory> _subDir(String sub) async {
    final root = await _centralRoot();
    final d = Directory(_join(root.path, sub));
    if (!await d.exists()) await d.create(recursive: true);
    return d;
  }

  /// 视频旁 base path（去扩展名）：localDir 共享存储和 App 目录都写视频旁
  static String? _siblingBase(LocalVideoItem item) {
    final p = item.path;
    if (p.isEmpty) return null;
    // asset 路径走中央目录，真实文件路径都写视频旁
    if (item.assetId != null && p.isEmpty) return null;
    return p.substring(0, p.length - _extOf(p).length);
  }

  // ---- 保存 ----
  // 双写策略：中央目录（App 沙箱，一定成功）作为权威副本；
  // 视频旁 .nfo/-poster.jpg（共享存储，可能因 Android 11+ 权限失败）尽力而为。
  // downloadImages=false 时仅落盘文本元数据（.nfo/中央 JSON/刮削记录），
  // 不下载/覆盖图片（batch52-F1：详情页重刮"保留旧图片"场景）
  static Future<void> save(LocalVideoItem item, ScrapedMedia media,
      {String? sessionId,
      bool logHistory = true,
      bool downloadImages = true}) async {
    // 1) 中央目录元数据（一定成功）
    try {
      final dir = await _subDir('metadata');
      await File(_join(dir.path, '${_safeName(item.pathHash)}.json'))
          .writeAsString(
              jsonEncode({'id': item.pathHash, 'media': media.toJson()}));
    } catch (e) {
      AppLogger.warn('写中央元数据失败', data: {'error': e.toString()});
    }

    // 1b) 立即写刮削成功记录（不等图片下载，让记录页实时显示进度）
    // logHistory:false 用于电视剧整剧刮削时的单集落盘（整剧末尾统一写一条汇总记录）
    if (logHistory) {
      await recordHistory(
        videoPath: item.path,
        status: 'success',
        matchedTitle: media.title,
        matchedYear: media.year,
        sessionId: sessionId,
      );
    }

    // 2) 视频旁 .nfo（Kodi/Emby/Jellyfin 兼容 XML 格式，尽力而为）
    final base = _siblingBase(item);
    if (base != null) {
      try {
        await File('$base.nfo').writeAsString(_buildXmlNfo(media));
      } catch (e) {
        AppLogger.warn('写视频旁 .nfo 失败（共享存储权限不足）',
            data: {'path': '$base.nfo', 'error': e.toString()});
      }
    }

    // 2b) 电视剧：额外写 show 级别元数据到剧集根目录
    if (media.type == 'tv' && base != null) {
      try {
        final episodeDir = File(base).parent; // 视频所在目录
        // 剧集根目录：仅当所在目录是季目录（Season X/S01/第X季）时上提一级；
        // 单层结构（剧名目录下直接放剧集文件）则以所在目录为剧集根，
        // 避免 tvshow.nfo/poster.jpg 写到错误的上级目录
        final isSeasonDir = ScrapeService.isSeasonDirName(
            episodeDir.path.split('/').where((s) => s.isNotEmpty).last);
        final showDir = isSeasonDir ? episodeDir.parent : episodeDir;
        // tvshow.nfo（show 级别，非 episodedetails）
        final showNfo = File('${showDir.path}/tvshow.nfo');
        if (!await showNfo.exists()) {
          await showNfo.writeAsString(_buildShowNfo(media));
        }
        // poster.jpg/fanart.jpg 需等中央图片下载完成后写入剧集根目录（见下载段末尾 2c），
        // 否则首次刮削时图尚未下载，剧集根会缺海报/背景
      } catch (e) {
        AppLogger.warn('写 show 级别元数据失败', data: {'error': e.toString()});
      }
    }

    // 3) 海报/背景/缩略图：先下中央目录，再尽力复制到视频旁
    // 同时写两种命名：{视频名}-poster.jpg 和 poster.jpg（Kodi/Jellyfin 标准）
    // 图片下载是 best-effort，任何失败都不应让 save() 抛异常（成功记录已写入）
    // batch52-F1：downloadImages=false 时跳过整段图片下载
    if (downloadImages) {
      try {
        final jobs = <Future<void>>[];
        Future<void> dl(
            String? tmdbPath,
            String Function() url,
            String centralSubDir,
            String siblingSuffix,
            String standardName) async {
          if (tmdbPath == null || tmdbPath.isEmpty) return;
          final dir = await _subDir(centralSubDir);
          final centralPath =
              _join(dir.path, '${_safeName(item.pathHash)}.jpg');
          // batch55-F2：重刮换图必须覆盖中央旧图——否则 _downloadImage"已存在即跳过"
          // 导致新图既不落中央、视频旁也被 forceOverwriteSiblingImages 用旧图覆盖，
          // 用户"使用选中图片"重刮后换图无效
          await _downloadImage(url(), centralPath, force: true);
          if (base != null) {
            try {
              final cf = File(centralPath);
              if (await cf.exists()) {
                final bytes = await cf.readAsBytes();
                // 带视频名前缀
                final named = File('$base$siblingSuffix');
                if (!await named.exists()) await named.writeAsBytes(bytes);
                // Kodi/Emby 标准固定名
                final standard =
                    File('${File(base).parent.path}/$standardName');
                if (!await standard.exists())
                  await standard.writeAsBytes(bytes);
              }
            } catch (e) { AppLogger.warn('刮削存储清理/写入失败', data: {'error': e.toString()}); }
          }
        }

        if (media.posterPath != null && media.posterPath!.isNotEmpty) {
          jobs.add(dl(
              media.posterPath,
              () => TmdbService.posterUrl(media.posterPath!, size: 'w500'),
              'posters',
              '-poster.jpg',
              'poster.jpg'));
        }
        if (media.backdropPath != null && media.backdropPath!.isNotEmpty) {
          jobs.add(dl(
              media.backdropPath,
              () => TmdbService.backdropUrl(media.backdropPath!, size: 'w780'),
              'backdrops',
              '-backdrop.jpg',
              'fanart.jpg'));
        }
        if (media.stillPath != null && media.stillPath!.isNotEmpty) {
          jobs.add(dl(
              media.stillPath,
              () => TmdbService.posterUrl(media.stillPath!, size: 'w300'),
              'stills',
              '-still.jpg',
              'thumb.jpg'));
        }

        // 4) 演员头像：中央目录缓存 + 视频旁 actors/ 子目录（Kodi 约定）
        for (final c in media.cast) {
          final pid = c['id'];
          final profile = c['profilePath'];
          final name = c['name'] as String?;
          if (pid != null && profile != null && profile.isNotEmpty) {
            final castDir = await _subDir('cast');
            final f = File(_join(castDir.path, '$pid.jpg'));
            // 先下载到中央目录（如不存在）
            Future<void> downloadFuture;
            if (!await f.exists()) {
              downloadFuture = _downloadImage(
                  TmdbService.posterUrl(profile, size: 'w185'), f.path);
            } else {
              downloadFuture = Future.value();
            }
            jobs.add(downloadFuture);
            // 下载完成后复制到视频旁 actors/ 目录
            if (base != null && name != null && name.isNotEmpty) {
              jobs.add(() async {
                await downloadFuture;
                try {
                  if (!await f.exists()) return;
                  final actorsDir =
                      Directory('${File(base).parent.path}/.actors');
                  if (!await actorsDir.exists())
                    await actorsDir.create(recursive: true);
                  final bytes = await f.readAsBytes();
                  // Kodi/Jellyfin 约定：按演员名命名
                  final safeName =
                      name.replaceAll(RegExp(r'[\\/:*?"<>|]'), '_');
                  final actorFile = File('${actorsDir.path}/$safeName.jpg');
                  if (!await actorFile.exists()) {
                    await actorFile.writeAsBytes(bytes);
                  }
                  // 同时按 personId 命名，清除 App 数据后可从 .nfo 恢复 personId 直接查找
                  if (pid != null && pid.isNotEmpty) {
                    final pidFile = File('${actorsDir.path}/$pid.jpg');
                    if (!await pidFile.exists()) {
                      await pidFile.writeAsBytes(bytes);
                    }
                  }
                } catch (e) { AppLogger.warn('刮削存储清理/写入失败', data: {'error': e.toString()}); }
              }());
            }
          }
        }

        await Future.wait(jobs);

        // 2c) 电视剧：图片下载完成后，将海报/背景复制到剧集根目录。
        // 必须等下载完成：首次刮削时中央目录图此时才存在，否则剧集根缺 poster/fanart
        if (media.type == 'tv' && base != null) {
          try {
            final episodeDir = File(base).parent;
            final isSeasonDir = ScrapeService.isSeasonDirName(
                episodeDir.path.split('/').where((s) => s.isNotEmpty).last);
            final showDir = isSeasonDir ? episodeDir.parent : episodeDir;
            if (media.posterPath != null && media.posterPath!.isNotEmpty) {
              final centralDir = await _subDir('posters');
              final centralPoster = File(
                  _join(centralDir.path, '${_safeName(item.pathHash)}.jpg'));
              if (await centralPoster.exists()) {
                final dst = File('${showDir.path}/poster.jpg');
                if (!await dst.exists()) {
                  await dst.writeAsBytes(await centralPoster.readAsBytes());
                }
              }
            }
            if (media.backdropPath != null && media.backdropPath!.isNotEmpty) {
              final centralDir = await _subDir('backdrops');
              final centralBackdrop = File(
                  _join(centralDir.path, '${_safeName(item.pathHash)}.jpg'));
              if (await centralBackdrop.exists()) {
                final dst = File('${showDir.path}/fanart.jpg');
                if (!await dst.exists()) {
                  await dst.writeAsBytes(await centralBackdrop.readAsBytes());
                }
              }
            }
          } catch (e) {
            AppLogger.warn('写 show 级别图片失败', data: {'error': e.toString()});
          }
        }
      } catch (e) {
        AppLogger.warn('图片下载阶段异常（不影响元数据落盘）', data: {'error': e.toString()});
      }
    }
    // 中央元数据已变更，失效内存镜像
    _invalidateCentralCache();
  }

  /// 补下载海报/背景/剧照：本地没有但有 CDN path 时，后台下载到中央沙箱和视频旁。
  /// 用于旧视频（清了 App 数据，沙箱图没了，视频旁也没写过）。
  static Future<void> backfillImages(
      String videoPath, String pathHash, ScrapedMedia media) async {
    try {
      final base =
          videoPath.substring(0, videoPath.length - _extOf(videoPath).length);
      // 先下中央沙箱（作为权威副本，供展示兜底/强制覆盖），再复制到视频旁
      Future<void> dl(String? tmdbPath, String Function() url,
          String centralSubDir, String siblingSuffix) async {
        if (tmdbPath == null || tmdbPath.isEmpty) return;
        final dir = await _subDir(centralSubDir);
        final centralPath = _join(dir.path, '${_safeName(pathHash)}.jpg');
        await _downloadImage(url(), centralPath);
        if (await File(centralPath).exists()) {
          final bytes = await File(centralPath).readAsBytes();
          final sibling = File('$base$siblingSuffix');
          if (!await sibling.exists() || await sibling.length() == 0) {
            await sibling.writeAsBytes(bytes);
          }
        }
      }

      await Future.wait([
        dl(
            media.posterPath,
            () => TmdbService.posterUrl(media.posterPath!, size: 'w500'),
            'posters',
            '-poster.jpg'),
        dl(
            media.backdropPath,
            () => TmdbService.backdropUrl(media.backdropPath!),
            'backdrops',
            '-backdrop.jpg'),
        dl(
            media.stillPath,
            () => TmdbService.posterUrl(media.stillPath!, size: 'w300'),
            'stills',
            '-still.jpg'),
      ]);
    } catch (e) { AppLogger.warn('刮削存储清理/写入失败', data: {'error': e.toString()}); }
  }

  /// 补下载演员头像：本地没有但有 personId+profilePath 时，后台下载到沙箱和视频旁 .actors/。
  /// 用于旧视频（刮削时 .nfo 缺 id/thumb，后来合并补全了）。
  static Future<void> backfillCastAvatars(
      String videoPath, List<Map<String, String>> cast) async {
    try {
      final actorsDir = Directory('${File(videoPath).parent.path}/.actors');
      final castDir = await _subDir('cast');
      for (final c in cast) {
        final pid = c['id'];
        final profile = c['profilePath'];
        final name = c['name'];
        if (pid == null || pid.isEmpty || profile == null || profile.isEmpty)
          continue;
        final sandboxFile = File(_join(castDir.path, '$pid.jpg'));
        File? pidFile;
        try {
          pidFile = File('${actorsDir.path}/$pid.jpg');
        } catch (e) { AppLogger.warn('刮削存储清理/写入失败', data: {'error': e.toString()}); }
        if (await sandboxFile.exists() && await sandboxFile.length() > 0)
          continue;
        if (pidFile != null &&
            await pidFile.exists() &&
            await pidFile.length() > 0) continue;
        // 下载到沙箱
        await _downloadImage(
            TmdbService.posterUrl(profile, size: 'w185'), sandboxFile.path);
        if (!await sandboxFile.exists() || await sandboxFile.length() == 0)
          continue;
        // 复制到视频旁 .actors/
        try {
          final bytes = await sandboxFile.readAsBytes();
          if (!await actorsDir.exists())
            await actorsDir.create(recursive: true);
          final pidOut = File('${actorsDir.path}/$pid.jpg');
          if (!await pidOut.exists()) await pidOut.writeAsBytes(bytes);
          if (name != null && name.isNotEmpty) {
            final safeName = name.replaceAll(RegExp(r'[\\/:*?"<>|]'), '_');
            final nameFile = File('${actorsDir.path}/$safeName.jpg');
            if (!await nameFile.exists()) await nameFile.writeAsBytes(bytes);
          }
        } catch (e) { AppLogger.warn('刮削存储清理/写入失败', data: {'error': e.toString()}); }
      }
    } catch (e) { AppLogger.warn('刮削存储清理/写入失败', data: {'error': e.toString()}); }
  }

  // 查找本地图片文件：先视频旁，不存在则回退中央目录
  static Future<File?> _findImage(
      LocalVideoItem item, String subDir, String siblingSuffix,
      {String? standardName}) async {
    // 1) 视频旁：带前缀名
    final base = _siblingBase(item);
    if (base != null) {
      final sibling = File('$base$siblingSuffix');
      if (await sibling.exists() && await sibling.length() > 0) return sibling;
      // 1b) Kodi/Emby 标准固定名
      if (standardName != null) {
        final standard = File('${File(base).parent.path}/$standardName');
        if (await standard.exists() && await standard.length() > 0)
          return standard;
      }
    }
    // 2) 中央目录
    final dir = await _subDir(subDir);
    final central = File(_join(dir.path, '${_safeName(item.pathHash)}.jpg'));
    if (await central.exists() && await central.length() > 0) return central;
    return null;
  }

  static Future<File?> posterFile(LocalVideoItem item) async =>
      _findImage(item, 'posters', '-poster.jpg', standardName: 'poster.jpg');

  static Future<File?> backdropFile(LocalVideoItem item) async =>
      _findImage(item, 'backdrops', '-backdrop.jpg',
          standardName: 'fanart.jpg');

  static Future<File?> stillFile(LocalVideoItem item) async =>
      _findImage(item, 'stills', '-still.jpg', standardName: 'thumb.jpg');

  static Future<File?> castFile(int personId) async {
    final dir = await _subDir('cast');
    final f = File(_join(dir.path, '$personId.jpg'));
    return await f.exists() ? f : null;
  }

  /// 查演员头像：先沙箱缓存，再查视频旁 .actors/{pid}.jpg（清除App数据后兜底）
  static Future<File?> castFileForVideo(int personId, String videoPath) async {
    // 1) 沙箱
    final sandbox = await castFile(personId);
    if (sandbox != null) return sandbox;
    // 2) 视频旁 .actors/{pid}.jpg
    try {
      final dir = File(videoPath).parent;
      final f = File('${dir.path}/.actors/$personId.jpg');
      if (await f.exists() && await f.length() > 0) return f;
    } catch (e) { AppLogger.warn('刮削存储清理/写入失败', data: {'error': e.toString()}); }
    return null;
  }

  /// 强制用中央目录的图片覆盖视频旁的海报/背景图（用户确认后调用）
  /// 前置：save(downloadImages:true) 已把新图下到中央目录（batch55-F2 后不再跳过），
  /// 这里只负责同步到视频旁与标准名
  static Future<void> forceOverwriteSiblingImages(LocalVideoItem item) async {
    final base = _siblingBase(item);
    if (base == null) return;
    try {
      final centralPosters = await _subDir('posters');
      final srcPoster =
          File(_join(centralPosters.path, '${_safeName(item.pathHash)}.jpg'));
      if (await srcPoster.exists()) {
        final bytes = await srcPoster.readAsBytes();
        await File('$base-poster.jpg').writeAsBytes(bytes);
        await File('${File(base).parent.path}/poster.jpg').writeAsBytes(bytes);
      }
      final centralBackdrops = await _subDir('backdrops');
      final srcBackdrop =
          File(_join(centralBackdrops.path, '${_safeName(item.pathHash)}.jpg'));
      if (await srcBackdrop.exists()) {
        final bytes = await srcBackdrop.readAsBytes();
        await File('$base-backdrop.jpg').writeAsBytes(bytes);
        await File('${File(base).parent.path}/fanart.jpg').writeAsBytes(bytes);
      }
    } catch (e) {
      AppLogger.warn('覆盖视频旁图片失败', data: {'error': e.toString()});
    }
  }

  // ---- 删除 / 重命名 ----
  /// 删除：清视频旁四种旁置文件 + 中央目录缓存，并移除 SharedPreferences 刮削键
  static Future<void> delete(LocalVideoItem item) async {
    try {
      final base = _siblingBase(item);
      if (base != null) {
        for (final s in [
          '.nfo',
          '-poster.jpg',
          '-backdrop.jpg',
          '-still.jpg'
        ]) {
          final f = File('$base$s');
          if (await f.exists()) await f.delete();
        }
      }
      // 同时清理 App 沙箱内中央目录缓存
      final metaDir = await _subDir('metadata');
      for (final sub in ['posters', 'backdrops', 'stills']) {
        final dir = await _subDir(sub);
        final f = File(_join(dir.path, '${_safeName(item.pathHash)}.jpg'));
        if (await f.exists()) await f.delete();
      }
      final mf = File(_join(metaDir.path, '${_safeName(item.pathHash)}.json'));
      if (await mf.exists()) await mf.delete();
      // SharedPreferences 旧键族（batch 1 迁移路径）同步删除，避免删除后 loadCache 残留孤儿
      await ScrapeService.removeCacheEntry(item.pathHash);
      _invalidateCentralCache();
    } catch (e) {
      AppLogger.warn('ScrapeMediaStore.delete 失败',
          data: {'error': e.toString()});
    }
  }

  /// 重命名：平移视频旁四种旁置文件；清理旧路径的中央/SP 缓存孤儿。
  /// [pathHash] 为旧路径对应的缓存键（localDir=`localdir:`，App 目录=`app_<md5>`）；
  /// 未传时按 localdir 前缀兜底（历史调用场景）。
  static Future<void> rename(String oldPath, String newPath,
      {String? pathHash}) async {
    try {
      final oldBase =
          oldPath.substring(0, oldPath.length - _extOf(oldPath).length);
      final newBase =
          newPath.substring(0, newPath.length - _extOf(newPath).length);
      for (final s in ['.nfo', '-poster.jpg', '-backdrop.jpg', '-still.jpg']) {
        final oldF = File('$oldBase$s');
        if (await oldF.exists()) await oldF.rename('$newBase$s');
      }
      // 清理中央目录里旧路径的孤儿元数据；pathHash 显式传值时按实际键族构造
      final oldPathHash = pathHash ?? 'localdir:$oldPath';
      final oldSafe = _safeName(oldPathHash);
      for (final sub in ['metadata', 'posters', 'backdrops', 'stills']) {
        final dir = await _subDir(sub);
        final ext = sub == 'metadata' ? '.json' : '.jpg';
        final f = File(_join(dir.path, '$oldSafe$ext'));
        if (await f.exists()) await f.delete();
      }
      // SP 旧键族同步移除
      await ScrapeService.removeCacheEntry(oldPathHash);
      _invalidateCentralCache();
    } catch (e) {
      AppLogger.warn('ScrapeMediaStore.rename 失败',
          data: {'error': e.toString()});
    }
  }

  static Future<void> clearCentral() async {
    final root = await _centralRoot();
    if (await root.exists()) await root.delete(recursive: true);
    // 中央目录已删，必须失效内存镜像；否则下次 loadCentralAll 返回旧数据，
    // 设置页清除缓存后元数据会被"自动救回"并触发重新下载（与 clearCache 对称）
    _invalidateCentralCache();
    // 同步清首帧内存缓存（磁盘 frames 目录已随 root 递归删除，此处失效内存兜底）
    await LocalFrameExtractor.clearAll();
  }

  /// 文件夹重命名后迁移中央沙箱：目录内每个视频的 pathHash 由
  /// localdir:<oldDir>/<rel> 变为 localdir:<newDir>/<rel>，md5 文件名随之变化。
  /// 将中央 metadata/posters/backdrops/stills 旧名文件平移/删除到新名，
  /// 避免与 ScrapeMediaStore.rename（单文件）语义不一致的孤儿残留。
  static Future<void> migrateDir(String oldDir, String newDir) async {
    if (oldDir == newDir || oldDir.isEmpty || newDir.isEmpty) return;
    try {
      final dir = Directory(newDir);
      if (!await dir.exists()) return;
      await for (final e in dir.list(recursive: true)) {
        if (e is! File) continue;
        final lower = e.path.toLowerCase();
        if (!kLocalVideoExts.any(lower.endsWith)) continue;
        final rel =
            e.path.substring(newDir.length).replaceFirst(RegExp(r'^/+'), '');
        final oldHash = 'localdir:$oldDir/$rel';
        final newHash = 'localdir:$newDir/$rel';
        final oldSafe = _safeName(oldHash);
        final newSafe = _safeName(newHash);
        for (final sub in ['metadata', 'posters', 'backdrops', 'stills']) {
          final subDir = await _subDir(sub);
          final ext = sub == 'metadata' ? '.json' : '.jpg';
          final oldF = File(_join(subDir.path, '$oldSafe$ext'));
          final newF = File(_join(subDir.path, '$newSafe$ext'));
          if (!await oldF.exists()) continue;
          if (await newF.exists()) {
            await oldF.delete(); // 目标已存在则删除旧孤儿
          } else {
            await oldF.rename(newF.path);
          }
        }
      }
      _invalidateCentralCache();
    } catch (e) {
      AppLogger.warn('迁移中央目录失败',
          data: {'oldDir': oldDir, 'error': e.toString()});
    }
  }

  // ---- 刮削历史记录 ----
  static const _historyFile = 'scrape_history.json';
  static const _maxHistory = 500;

  /// 历史记录变更通知（刮削中实时刷新用），值为写入次数
  static final ValueNotifier<int> historyChanged = ValueNotifier<int>(0);

  /// 全局刮削状态（进行中/完成），刮削记录页据此显示"进行中"横幅
  static final ValueNotifier<bool> isScraping = ValueNotifier<bool>(false);

  /// 串行化历史写入，避免并发刮削时 read-modify-write 竞争丢记录
  static Future<void> _historyLock = Future.value();

  static Future<File> _historyPath() async {
    final root = await _centralRoot();
    return File(_join(root.path, _historyFile));
  }

  static Future<void> recordHistory({
    required String videoPath,
    required String status,
    String? matchedTitle,
    int? matchedYear,
    String? error,
    String? sessionId,
  }) async {
    final entry = {
      'time': DateTime.now().toIso8601String(),
      'file': _baseName(videoPath),
      'path': videoPath,
      'status': status,
      'title': matchedTitle,
      'year': matchedYear,
      'error': error,
      if (sessionId != null) 'sessionId': sessionId,
    };
    _historyLock = _historyLock.then((_) async {
      try {
        final f = await _historyPath();
        List<dynamic> list = [];
        if (await f.exists()) {
          try {
            list = (await decodeJson(await f.readAsString())) as List<dynamic>;
          } catch (e) { AppLogger.warn('刮削存储清理/写入失败', data: {'error': e.toString()}); }
        }
        list.insert(0, entry);
        if (list.length > _maxHistory) list = list.sublist(0, _maxHistory);
        await f.writeAsString(jsonEncode(list));
        historyChanged.value++;
      } catch (e) {
        AppLogger.warn('写刮削历史失败', data: {'error': e.toString()});
      }
    });
    await _historyLock;
  }

  /// 刮削失败后将视频文件移动到同级 failed/ 文件夹
  static Future<void> moveToFailed(String videoPath) async {
    try {
      final f = File(videoPath);
      if (!await f.exists()) return;
      final parent = f.parent;
      final failedDir = Directory('${parent.path}/failed');
      if (!await failedDir.exists()) await failedDir.create();
      final fileName = f.path.split('/').last;
      var newPath = '${failedDir.path}/$fileName';
      // 同名文件加序号
      var i = 1;
      while (await File(newPath).exists()) {
        final dotIdx = fileName.lastIndexOf('.');
        final name = dotIdx > 0 ? fileName.substring(0, dotIdx) : fileName;
        final ext = dotIdx > 0 ? fileName.substring(dotIdx) : '';
        newPath = '${failedDir.path}/$name ($i)$ext';
        i++;
      }
      await f.rename(newPath);
      AppLogger.info('已移动失败文件',
          tag: 'media', data: {'from': videoPath, 'to': newPath});
    } catch (e) {
      AppLogger.warn('移动失败文件出错', tag: 'media', data: {'error': e.toString()});
    }
  }

  static Future<List<Map<String, dynamic>>> loadHistory() async {
    try {
      final f = await _historyPath();
      if (!await f.exists()) return [];
      final list = (await decodeJson(await f.readAsString())) as List<dynamic>;
      return list.cast<Map<String, dynamic>>();
    } catch (_) {
      return [];
    }
  }

  static Future<void> clearHistory() async {
    try {
      final f = await _historyPath();
      if (await f.exists()) await f.delete();
      historyChanged.value++;
    } catch (e) { AppLogger.warn('刮削存储清理/写入失败', data: {'error': e.toString()}); }
  }

  // ---- 下载 ----
  // TMDB 限流保护：全局限定同时最多 3 个下载任务。
  // save() 的整剧刮削会一次性排队几十张图（海报+演员头像），无限制并发容易 429。
  static int _activeDownloads = 0;
  static const int _maxConcurrentDownloads = 3;

  static Future<T> _limited<T>(Future<T> Function() task) async {
    while (_activeDownloads >= _maxConcurrentDownloads) {
      await Future<void>.delayed(const Duration(milliseconds: 120));
    }
    _activeDownloads++;
    try {
      return await task();
    } finally {
      _activeDownloads--;
    }
  }

  static Future<void> _downloadImage(String url, String? savePath,
          {bool force = false}) =>
      _limited(() => _downloadImageInner(url, savePath, force: force));

  static Future<void> _downloadImageInner(String url, String? savePath,
      {bool force = false}) async {
    if (url.isEmpty || savePath == null) return;
    try {
      final f = File(savePath);
      // force=true（重刮换图）时覆盖旧图；否则已存在即跳过（省流量）
      if (!force && await f.exists() && await f.length() > 0) return;
      final r =
          await http.get(Uri.parse(url)).timeout(const Duration(seconds: 8));
      if (r.statusCode == 200 && r.bodyBytes.isNotEmpty) {
        await f.parent.create(recursive: true);
        await f.writeAsBytes(r.bodyBytes);
      }
    } catch (e) {
      AppLogger.warn('下载海报失败', data: {'url': url, 'error': e.toString()});
    }
  }

  // ---- 加载 ----
  /// 中央元数据内存镜像：同一状态周期内复用，避免每次 refresh 全量读盘 decode 千级 json
  static Map<String, ScrapedMedia>? _centralCache;

  /// 中央元数据变更后失效内存镜像（save/delete/rename/migrate 调用）
  static void _invalidateCentralCache() => _centralCache = null;

  static Future<Map<String, ScrapedMedia>> loadCentralAll() async {
    if (_centralCache != null) return Map.of(_centralCache!); // 浅拷贝，防调用方污染共享实例
    final out = <String, ScrapedMedia>{};
    try {
      final dir = await _subDir('metadata');
      await for (final e in dir.list()) {
        if (e is! File || !e.path.endsWith('.json')) continue;
        try {
          final raw =
              jsonDecode(await e.readAsString()) as Map<String, dynamic>;
          // wrapper: {"id": pathHash, "media": {...}}; 兼容旧格式直接 media map
          final id = raw['id'] as String?;
          final mediaMap = raw['media'] as Map<String, dynamic>? ?? raw;
          final m = ScrapedMedia.fromJson(mediaMap);
          out[id ?? _baseName(e.path)] = m;
        } catch (err) {
          AppLogger.warn('元数据文件解析失败',
              data: {'file': e.path, 'error': err.toString()});
        }
      }
    } catch (err) {
      AppLogger.warn('加载中央元数据失败', data: {'error': err.toString()});
    }
    _centralCache = out;
    return Map.of(out);
  }

  static Future<ScrapedMedia?> loadSibling(String videoPath) async {
    try {
      final nfo = File(
          '${videoPath.substring(0, videoPath.length - _extOf(videoPath).length)}.nfo');
      if (!await nfo.exists()) return null;
      final raw = await nfo.readAsString();
      // 优先解析 XML（Kodi/Emby 标准），旧版 JSON 兜底
      if (raw.trim().startsWith('<')) {
        return _parseXmlNfo(raw);
      }
      return ScrapedMedia.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  /// 补全旧 .nfo：如果缺少 embytok_* 扩展标签或单集字段，用中央缓存数据重新写一遍 .nfo。
  /// 这是一次性迁移：写过一次后新 .nfo 就有完整字段了。
  /// 返回 true 表示写了文件。
  static Future<bool> backfillSibling(
      String videoPath, ScrapedMedia merged) async {
    try {
      final base =
          videoPath.substring(0, videoPath.length - _extOf(videoPath).length);
      final nfo = File('$base.nfo');
      // .nfo 不存在：直接创建
      if (!await nfo.exists()) {
        await nfo.writeAsString(_buildXmlNfo(merged));
        return true;
      }
      final raw = await nfo.readAsString();
      if (!raw.trim().startsWith('<')) return false;
      // 已有 embytok_poster 标签说明是新格式，跳过
      if (raw.contains('<embytok_poster>')) return false;
      // 旧 .nfo：用合并后的数据重新写一遍（保留用户可能手改的 title/plot）
      await nfo.writeAsString(_buildXmlNfo(merged));
      return true;
    } catch (e) {
      AppLogger.warn('补全 .nfo 失败',
          data: {'path': videoPath, 'error': e.toString()});
      return false;
    }
  }

  /// 生成 Kodi/Emby/Jellyfin 兼容的 XML NFO
  static String _buildXmlNfo(ScrapedMedia m) {
    return _buildNfo(m, isShow: false);
  }

  /// 构建 tvshow.nfo（show 级别，根节点 <tvshow>）
  static String _buildShowNfo(ScrapedMedia m) {
    return _buildNfo(m, isShow: true);
  }

  static String _buildNfo(ScrapedMedia m, {required bool isShow}) {
    String esc(String? s) => (s ?? '')
        .replaceAll('&', '&amp;')
        .replaceAll('<', '&lt;')
        .replaceAll('>', '&gt;')
        .replaceAll('"', '&quot;');
    final root =
        isShow ? 'tvshow' : (m.type == 'tv' ? 'episodedetails' : 'movie');
    final sb = StringBuffer(
        '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>\n<$root>\n');
    if (!isShow && m.type == 'tv')
      sb.writeln('  <showtitle>${esc(m.title)}</showtitle>');
    sb.writeln(
        '  <title>${esc(isShow ? m.title : (m.episodeTitle ?? m.title))}</title>');
    if (!isShow && m.type != 'tv' && m.year != null)
      sb.writeln('  <year>${m.year}</year>');
    if (isShow && m.year != null)
      sb.writeln('  <premiered>${m.year}-01-01</premiered>');
    if (!isShow && m.type == 'tv' && m.season != null)
      sb.writeln('  <season>${m.season}</season>');
    if (!isShow && m.type == 'tv' && m.episode != null)
      sb.writeln('  <episode>${m.episode}</episode>');
    if (m.rating != null) sb.writeln('  <rating>${m.rating}</rating>');
    if (m.overview != null && m.overview!.isNotEmpty) {
      sb.writeln('  <plot>${esc(m.overview)}</plot>');
    }
    if (m.imdbId != null && m.imdbId!.isNotEmpty)
      sb.writeln('  <imdbid>${esc(m.imdbId)}</imdbid>');
    sb.writeln('  <tmdbid>${m.tmdbId}</tmdbid>');
    for (final g in m.genres) {
      if (g.isNotEmpty) sb.writeln('  <genre>${esc(g)}</genre>');
    }
    for (final d in m.directors) {
      if (d.isNotEmpty) sb.writeln('  <director>${esc(d)}</director>');
    }
    for (final c in m.cast) {
      sb.writeln('  <actor>');
      sb.writeln('    <name>${esc(c['name'])}</name>');
      sb.writeln('    <role>${esc(c['role'])}</role>');
      final cid = c['id'];
      if (cid != null && cid.isNotEmpty) {
        sb.writeln('    <id>${esc(cid)}</id>');
      }
      final cprofile = c['profilePath'];
      if (cprofile != null && cprofile.isNotEmpty) {
        sb.writeln('    <thumb>${esc(cprofile)}</thumb>');
      }
      sb.writeln('  </actor>');
    }
    // EmbyTok 自用扩展标签：存 TMDB CDN 路径，Kodi/Jellyfin 会忽略
    if (m.posterPath != null && m.posterPath!.isNotEmpty) {
      sb.writeln('  <embytok_poster>${esc(m.posterPath)}</embytok_poster>');
    }
    if (m.backdropPath != null && m.backdropPath!.isNotEmpty) {
      sb.writeln(
          '  <embytok_backdrop>${esc(m.backdropPath)}</embytok_backdrop>');
    }
    if (m.stillPath != null && m.stillPath!.isNotEmpty) {
      sb.writeln('  <embytok_still>${esc(m.stillPath)}</embytok_still>');
    }
    sb.writeln('</$root>');
    return sb.toString();
  }

  /// 反转义 XML 文本实体（与 _buildNfo 的 esc 对称）：落盘时 & < > " 被转义，
  /// 读回需还原，否则含 & 的片名/简介会显示成 &amp;。先解尖括号/引号，最后解 &amp;，
  /// 避免双重转义串（&amp;lt;）残留成未还原的 &lt;。
  static String _unescapeNfo(String s) => s
      .replaceAll('&lt;', '<')
      .replaceAll('&gt;', '>')
      .replaceAll('&quot;', '"')
      .replaceAll('&amp;', '&');

  /// 从 XML NFO 提取关键字段（简单正则解析，无需 XML 依赖）
  static ScrapedMedia? _parseXmlNfo(String xml) {
    String? tag(String name) {
      final m = RegExp('<$name[^>]*>([^<]*)</$name>').firstMatch(xml);
      final raw = m?.group(1);
      return raw == null ? null : _unescapeNfo(raw);
    }

    final title = tag('title');
    if (title == null || title.isEmpty) return null;
    final isTv = xml.contains('<episodedetails>');
    // TV: <showtitle> 是剧名，<title> 是单集标题；恢复时用剧名作为主标题
    final showTitle = tag('showtitle');
    final mainTitle = isTv ? (showTitle ?? title) : title;
    final tmdbIdStr = tag('tmdbid');
    final tmdbId = int.tryParse(tmdbIdStr ?? '') ?? 0;
    final year = int.tryParse(tag('year') ?? '');
    final rating = double.tryParse(tag('rating') ?? '');
    final genres = RegExp('<genre[^>]*>([^<]*)</genre>')
        .allMatches(xml)
        .map((m) => _unescapeNfo(m.group(1) ?? ''))
        .where((s) => s.isNotEmpty)
        .toList();
    final directors = RegExp('<director[^>]*>([^<]*)</director>')
        .allMatches(xml)
        .map((m) => _unescapeNfo(m.group(1) ?? ''))
        .where((s) => s.isNotEmpty)
        .toList();
    final cast = <Map<String, String>>[];
    for (final m
        in RegExp('<actor>(.*?)</actor>', dotAll: true).allMatches(xml)) {
      final block = m.group(1) ?? '';
      final name =
          RegExp('<name[^>]*>([^<]*)</name>').firstMatch(block)?.group(1);
      final role =
          RegExp('<role[^>]*>([^<]*)</role>').firstMatch(block)?.group(1);
      final id = RegExp('<id[^>]*>([^<]*)</id>').firstMatch(block)?.group(1);
      final thumb =
          RegExp('<thumb[^>]*>([^<]*)</thumb>').firstMatch(block)?.group(1);
      if (name != null && name.isNotEmpty) {
        cast.add({
          'name': _unescapeNfo(name),
          'role': role == null ? '' : _unescapeNfo(role),
          if (id != null && id.isNotEmpty) 'id': id,
          if (thumb != null && thumb.isNotEmpty)
            'profilePath': _unescapeNfo(thumb),
        });
      }
    }
    return ScrapedMedia(
      tmdbId: tmdbId,
      type: isTv ? 'tv' : 'movie',
      title: mainTitle,
      year: year,
      rating: rating,
      overview: tag('plot'),
      imdbId: tag('imdbid'),
      genres: genres,
      directors: directors,
      cast: cast,
      season: int.tryParse(tag('season') ?? ''),
      episode: int.tryParse(tag('episode') ?? ''),
      episodeTitle: isTv ? title : null,
      posterPath: tag('embytok_poster'),
      backdropPath: tag('embytok_backdrop'),
      stillPath: tag('embytok_still'),
      scrapedAt: DateTime.now().millisecondsSinceEpoch,
    );
  }

  // ---- 迁移 ----
  static const _migratedFlag = 'scrape_migrated_v2';

  static Future<void> migrateFromPrefs() async {
    try {
      final sp = await SharedPreferences.getInstance();
      if (sp.getBool(_migratedFlag) == true) return;
      final old = <String, String>{};
      for (final k in sp.getKeys().where((k) => k.startsWith('scrape_'))) {
        if (k == _migratedFlag) continue;
        final v = sp.getString(k);
        if (v != null) old[k] = v;
      }
      if (old.isNotEmpty) {
        final metaDir = await _subDir('metadata');
        final futures = <Future<File>>[];
        old.forEach((k, v) {
          final pathHash = k.substring('scrape_'.length);
          try {
            final mediaMap = jsonDecode(v) as Map<String, dynamic>;
            final wrapped = jsonEncode({'id': pathHash, 'media': mediaMap});
            final f = File(_join(metaDir.path, '${_safeName(pathHash)}.json'));
            futures.add(f.writeAsString(wrapped));
          } catch (_) {
            // 单条解析失败跳过，不阻塞其他条目
          }
        });
        // 千级媒体库一次性并发写上千文件峰值过高，按 16/批分批落盘
        for (var i = 0; i < futures.length; i += 16) {
          final end = i + 16 < futures.length ? i + 16 : futures.length;
          await Future.wait(futures.sublist(i, end));
        }
      }
      await sp.setBool(_migratedFlag, true);
      // 中央元数据已写入，失效内存镜像
      _invalidateCentralCache();
    } catch (e) {
      debugPrint('migrateFromPrefs: $e');
    }
  }
}
