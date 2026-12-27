// 群晖 Audio Station 音乐离线下载服务
//
// 将歌曲流（带 _sid 鉴权的 stream.cgi）下载到应用文档目录 downloads/，
// 支持下载队列、进度回调、暂停/取消、已下载管理与离线播放。
//
// V1.0 核心版：
// - 并发下载队列（默认最多 2 个任务并行，可在设置调整）
// - 进度实时回调
// - 取消任务并清理部分文件
// - 已下载歌曲元数据持久化到 SharedPreferences
// - 严格 HTTP Range 断点续传列为 V1.1 增强

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/audio_models.dart';
import '../utils/logger.dart';

/// 下载任务状态
enum DownloadStatus { waiting, downloading, paused, failed, completed }

/// 单个下载任务
class DownloadTask {
  DownloadTask({
    required this.songId,
    required this.title,
    required this.artist,
    required this.coverUrl,
    required this.status,
    this.progress = 0,
    this.downloadedBytes = 0,
    this.totalBytes = 0,
    this.savedPath,
    required this.addedAt,
    this.errorMessage,
  });

  factory DownloadTask.fromJson(Map<String, dynamic> j) => DownloadTask(
        songId: j['songId'] as String,
        title: j['title'] as String? ?? '',
        artist: j['artist'] as String? ?? '',
        coverUrl: j['coverUrl'] as String?,
        status: DownloadStatus.values.firstWhere(
          (s) => s.name == j['status'],
          orElse: () => DownloadStatus.waiting,
        ),
        progress: (j['progress'] as num?)?.toDouble() ?? 0,
        downloadedBytes: j['downloadedBytes'] as int? ?? 0,
        totalBytes: j['totalBytes'] as int? ?? 0,
        savedPath: j['savedPath'] as String?,
        addedAt:
            DateTime.fromMillisecondsSinceEpoch(j['addedAtMs'] as int? ?? 0),
        errorMessage: j['errorMessage'] as String?,
      );
  final String songId;
  final String title;
  final String artist;
  final String? coverUrl;
  DownloadStatus status;
  double progress; // 0-1
  int downloadedBytes;
  int totalBytes;
  String? savedPath;
  final DateTime addedAt;
  String? errorMessage;

  Map<String, dynamic> toJson() => {
        'songId': songId,
        'title': title,
        'artist': artist,
        'coverUrl': coverUrl,
        'status': status.name,
        'progress': progress,
        'downloadedBytes': downloadedBytes,
        'totalBytes': totalBytes,
        'savedPath': savedPath,
        'addedAtMs': addedAt.millisecondsSinceEpoch,
        'errorMessage': errorMessage,
      };

  DownloadTask copyWith({
    DownloadStatus? status,
    double? progress,
    int? downloadedBytes,
    int? totalBytes,
    String? savedPath,
    String? errorMessage,
  }) =>
      DownloadTask(
        songId: songId,
        title: title,
        artist: artist,
        coverUrl: coverUrl,
        status: status ?? this.status,
        progress: progress ?? this.progress,
        downloadedBytes: downloadedBytes ?? this.downloadedBytes,
        totalBytes: totalBytes ?? this.totalBytes,
        savedPath: savedPath ?? this.savedPath,
        addedAt: addedAt,
        errorMessage: errorMessage ?? this.errorMessage,
      );
}

/// 已下载歌曲条目
class DownloadedSong {
  DownloadedSong({
    required this.songId,
    required this.path,
    required this.title,
    required this.artist,
    required this.fileSize,
    required this.downloadedAt,
  });

  factory DownloadedSong.fromJson(String songId, Map<String, dynamic> j) =>
      DownloadedSong(
        songId: songId,
        path: j['path'] as String,
        title: j['title'] as String? ?? '',
        artist: j['artist'] as String? ?? '',
        fileSize: j['fileSize'] as int? ?? 0,
        downloadedAt: DateTime.fromMillisecondsSinceEpoch(j['ts'] as int? ?? 0),
      );
  final String songId;
  final String path;
  final String title;
  final String artist;
  final int fileSize;
  final DateTime downloadedAt;

  Map<String, dynamic> toJson() => {
        'path': path,
        'title': title,
        'artist': artist,
        'fileSize': fileSize,
        'ts': downloadedAt.millisecondsSinceEpoch,
      };
}

class SynologyDownloadService {
  SynologyDownloadService._();
  static final SynologyDownloadService instance = SynologyDownloadService._();

  static const String _kTasksKey = 'download_tasks_v1';
  static const String _kDownloadedKey = 'downloaded_songs_v1';

  /// connectTimeout=10s / receiveTimeout=30s（相邻数据间隔超时，长下载安全）：
  /// 下载中途掉线/对端卡死时 future 不会永久挂起，避免任务僵尸停在 downloading
  final Dio _dio = Dio(BaseOptions(
    connectTimeout: const Duration(seconds: 10),
    receiveTimeout: const Duration(seconds: 30),
  ));
  final Map<String, CancelToken> _cancelTokens = {};
  Directory? _dir;

  /// 由 app 注入：按 songId 取带 _sid 的流 URL（未登录返回 null）
  String? Function(String songId)? streamUrlResolver;

  /// downloads/ 目录（惰性创建）
  Future<Directory> _downloadsDir() async {
    if (_dir != null) return _dir!;
    final base = await getApplicationDocumentsDirectory();
    final dir = Directory('${base.path}/downloads');
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    _dir = dir;
    return dir;
  }

  // ============================
  // 持久化
  // ============================

  Future<List<DownloadTask>> loadTasks() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_kTasksKey);
      if (raw == null) return [];
      final list = json.decode(raw) as List<dynamic>;
      return list
          .map((e) => DownloadTask.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> _saveTasks(List<DownloadTask> tasks) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _kTasksKey,
      json.encode(tasks.map((t) => t.toJson()).toList()),
    );
  }

  /// 已下载歌曲元数据（songId -> DownloadedSong）
  Future<Map<String, DownloadedSong>> loadDownloaded() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_kDownloadedKey);
      if (raw == null) return {};
      final m = json.decode(raw) as Map<String, dynamic>;
      return m.map((k, v) =>
          MapEntry(k, DownloadedSong.fromJson(k, v as Map<String, dynamic>)));
    } catch (_) {
      return {};
    }
  }

  Future<void> _saveDownloaded(Map<String, DownloadedSong> map) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _kDownloadedKey,
      json.encode(map.map((k, v) => MapEntry(k, v.toJson()))),
    );
  }

  /// 查询某歌曲是否已下载，返回本地路径（未下载返回 null）
  Future<String?> localPathFor(String songId) async {
    final map = await loadDownloaded();
    final song = map[songId];
    if (song == null) return null;
    final f = File(song.path);
    if (await f.exists()) return song.path;
    // 记录里有但文件不在，清理脏记录
    map.remove(songId);
    await _saveDownloaded(map);
    return null;
  }

  // ============================
  // 下载
  // ============================

  /// 将歌曲加入下载队列并自动开始下载（按并发槽位调度）
  Future<void> enqueue({
    required AudioSong song,
    required void Function(List<DownloadTask> tasks) onProgress,
  }) async {
    final tasks = await loadTasks();
    // 已存在未完成或已下载完成的同曲目则跳过，避免重复下载；
    // failed 状态不拦，保留重试语义
    if (tasks.any((t) =>
        t.songId == song.id &&
        (t.status == DownloadStatus.downloading ||
            t.status == DownloadStatus.waiting ||
            t.status == DownloadStatus.paused ||
            t.status == DownloadStatus.completed))) {
      return;
    }
    // 补查已下载索引：任务记录已被清理但索引残留、且文件仍在时，同样视为已下载跳过，
    // 避免脏数据场景下重复入队覆盖已落盘文件。
    final downloaded = await loadDownloaded();
    final existing = downloaded[song.id];
    if (existing != null && await File(existing.path).exists()) return;
    final dir = await _downloadsDir();
    final savedPath = '${dir.path}/${song.id}.audio';
    tasks.add(DownloadTask(
      songId: song.id,
      title: song.title,
      artist: song.artistDisplay,
      coverUrl: null,
      status: DownloadStatus.waiting,
      savedPath: savedPath,
      addedAt: DateTime.now(),
    ));
    await _saveTasks(tasks);
    onProgress(tasks);
    await _runQueue(onProgress);
  }

  bool _queueRunning = false;

  /// 最大并发下载数（可在设置调整，默认 2）
  int maxConcurrency = 2;

  /// 是否仅 WiFi 下载；注入网络状态判断回调。
  /// 返回 true 表示当前在 WiFi/有网络可下载，false 表示应暂停。
  bool Function()? canDownloadOnNetwork;

  /// 调度下载队列：同时最多跑 [maxConcurrency] 个任务
  Future<void> _runQueue(
      void Function(List<DownloadTask> tasks) onProgress) async {
    if (_queueRunning) return;
    _queueRunning = true;
    try {
    while (true) {
      final tasks = await loadTasks();
      // batch86-F1: failed 任务不进自动队列——失败原因（流地址失效/网络拒绝）
      // 不会自行恢复，放行会导致每 500ms 无限重试同一失败任务、队列永不退出；
      // 失败任务仅由 retry() 显式置回 waiting 后重新入队。
      final pending = tasks
          .where((t) =>
              t.status == DownloadStatus.waiting ||
              t.status == DownloadStatus.paused)
          .toList();
      if (pending.isEmpty) break;

      // 仅 WiFi 模式且当前不可下载：把待下载任务标记为 paused，不真正下
      if (canDownloadOnNetwork != null && !canDownloadOnNetwork!()) {
        for (final t in pending) {
          await _updateTask(t.copyWith(
            status: DownloadStatus.paused,
            errorMessage: '移动网络，已暂停',
          ));
        }
        onProgress(await loadTasks());
        break;
      }

      // 统计当前真正在下载的任务数
      final activeCount =
          tasks.where((t) => t.status == DownloadStatus.downloading).length;
      final slots = (maxConcurrency - activeCount).clamp(0, maxConcurrency);
      if (slots == 0) {
        // 没有空槽，等一秒再看
        await Future<void>.delayed(const Duration(seconds: 1));
        continue;
      }
      final toStart = pending.take(slots).toList();
      // 并发启动这些任务（不 await，让它们并行）
      for (final task in toStart) {
        final url = streamUrlResolver?.call(task.songId);
        unawaited(
            _downloadOne(task: task, streamUrl: url, onProgress: onProgress));
      }
      // 等待一小段，让下载任务进入 downloading 状态后再补槽
      await Future<void>.delayed(const Duration(milliseconds: 500));
    }
    } finally {
      // 主体异常也必须释放运行标志，否则后续 enqueue/retry 直接 return，
      // 队列会僵死在「运行中」而不再调度。
      _queueRunning = false;
    }
  }

  Future<void> _downloadOne({
    required DownloadTask task,
    required String? streamUrl,
    required void Function(List<DownloadTask> tasks) onProgress,
  }) async {
    if (streamUrl == null) {
      await _updateTask(task.copyWith(
        status: DownloadStatus.failed,
        errorMessage: '流地址不可用',
      ));
      onProgress(await loadTasks());
      return;
    }
    final cancelToken = CancelToken();
    _cancelTokens[task.songId] = cancelToken;
    try {
      await _updateTask(task.copyWith(status: DownloadStatus.downloading));
      onProgress(await loadTasks());

      await _dio.download(
        streamUrl,
        task.savedPath,
        cancelToken: cancelToken,
        onReceiveProgress: (got, total) async {
          final tasks = await loadTasks();
          final idx = tasks.indexWhere((e) => e.songId == task.songId);
          if (idx < 0) return; // 任务已被取消，忽略本次进度回调
          final t = tasks[idx];
          await _updateTask(t.copyWith(
            progress: total > 0 ? got / total : 0,
            downloadedBytes: got,
            totalBytes: total > 0 ? total : t.totalBytes,
          ));
          onProgress(await loadTasks());
        },
      );

      // 完成：先校验落地文件非空，避免对端返回空 body / 截断残片被记为可离线播放。
      // localPathFor 只校验文件存在、不校验大小，空文件若入索引会被当成可播曲目。
      final downloaded = await loadDownloaded();
      final file = File(task.savedPath!);
      final size = await file.exists() ? await file.length() : 0;
      if (!hasOfflineContent(size)) {
        await _safeDelete(task.savedPath);
        await _updateTask(task.copyWith(
          status: DownloadStatus.failed,
          errorMessage: '文件为空或下载不完整',
        ));
        AppLogger.warn('下载文件为空，已标记失败', data: {'song': task.title});
        return;
      }
      await _updateTask(task.copyWith(
        status: DownloadStatus.completed,
        progress: 1,
      ));
      downloaded[task.songId] = DownloadedSong(
        songId: task.songId,
        path: task.savedPath!,
        title: task.title,
        artist: task.artist,
        fileSize: size,
        downloadedAt: DateTime.now(),
      );
      await _saveDownloaded(downloaded);
      AppLogger.info('下载完成', data: {'song': task.title});
    } on DioException catch (e) {
      if (CancelToken.isCancel(e)) {
        // 用户取消：保留 partial 文件由 cancel 处理
        AppLogger.info('下载取消', data: {'song': task.title});
      } else {
        // 失败：删除未完成的残片，避免坏文件占用空间
        await _safeDelete(task.savedPath);
        await _updateTask(task.copyWith(
          status: DownloadStatus.failed,
          errorMessage: e.message ?? '下载失败',
        ));
        AppLogger.warn('下载失败', data: {'song': task.title, 'error': e.message});
      }
    } catch (e) {
      await _safeDelete(task.savedPath);
      await _updateTask(task.copyWith(
        status: DownloadStatus.failed,
        errorMessage: e.toString(),
      ));
    } finally {
      _cancelTokens.remove(task.songId);
      onProgress(await loadTasks());
    }
  }

  /// 下载落盘文件大小是否可接受为有效离线曲目（非空）
  static bool hasOfflineContent(int bytes) => bytes > 0;

  /// 安全删除指定路径文件（忽略不存在/删除失败）
  Future<void> _safeDelete(String? path) async {
    if (path == null) return;
    try {
      final f = File(path);
      if (await f.exists()) await f.delete();
    } catch (e) { AppLogger.warn('下载文件清理失败', data: {'error': e.toString()}); }
  }

  /// 任务写入串行链：所有 load-modify-save 排队执行，
  /// 避免并发下载时两个任务互相覆盖彼此的进度状态。
  Future<void> _updateChain = Future.value();

  Future<void> _updateTask(DownloadTask updated) async {
    _updateChain = _updateChain.then((_) async {
      final tasks = await loadTasks();
      final idx = tasks.indexWhere((t) => t.songId == updated.songId);
      if (idx < 0) return; // 任务已被取消/删除，丢弃这次更新
      tasks[idx] = updated;
      await _saveTasks(tasks);
    });
    return _updateChain;
  }

  /// 取消下载任务并删除已下载部分文件
  Future<void> cancel(String songId) async {
    _cancelTokens[songId]?.cancel('user canceled');
    final tasks = await loadTasks();
    final idx = tasks.indexWhere((t) => t.songId == songId);
    if (idx >= 0) {
      final path = tasks[idx].savedPath;
      if (path != null) {
        final f = File(path);
        if (await f.exists()) {
          try {
            await f.delete();
          } catch (e) { AppLogger.warn('下载文件清理失败', data: {'error': e.toString()}); }
        }
      }
      tasks.removeAt(idx);
      await _saveTasks(tasks);
    }
  }

  /// 重试失败的任务（重新排队）
  Future<void> retry(
      String songId, void Function(List<DownloadTask> tasks) onProgress) async {
    final tasks = await loadTasks();
    final idx = tasks.indexWhere((t) => t.songId == songId);
    if (idx < 0) return;
    tasks[idx] = tasks[idx].copyWith(
      status: DownloadStatus.waiting,
      progress: 0,
      errorMessage: null,
    );
    await _saveTasks(tasks);
    await _runQueue(onProgress);
  }

  /// 删除已下载歌曲（文件 + 索引 + 残留任务记录）
  Future<void> deleteDownloaded(String songId) async {
    final downloaded = await loadDownloaded();
    final song = downloaded.remove(songId);
    if (song != null) {
      final f = File(song.path);
      if (await f.exists()) {
        try {
          await f.delete();
        } catch (e) { AppLogger.warn('下载文件清理失败', data: {'error': e.toString()}); }
      }
    }
    await _saveDownloaded(downloaded);
    // 同步清除任务列表里同曲目的记录：否则完成态残留会让后续 enqueue
    // 去重误判为「已完成」而跳过，本地实际已无文件却无法重新入队。
    final tasks = await loadTasks();
    final hadTask = tasks.any((t) => t.songId == songId);
    tasks.removeWhere((t) => t.songId == songId);
    if (hadTask) {
      await _saveTasks(tasks);
    }
  }

  /// 已下载占用总字节
  Future<int> downloadedSizeBytes() async {
    final downloaded = await loadDownloaded();
    var total = 0;
    for (final s in downloaded.values) {
      final f = File(s.path);
      if (await f.exists()) {
        total += await f.length();
      }
    }
    return total;
  }
}
