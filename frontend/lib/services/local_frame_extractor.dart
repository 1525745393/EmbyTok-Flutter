// 本地视频首帧缩略图抽取
//
// 面向 localDir 文件夹扫入的本地视频：无 photo_manager assetId、又未参与刮削，
// 既没有系统图库封面也没有 TMDB 海报。这里复用已接入的 media_kit(libmpv) 引擎
// 打开本地文件、取起始附近一帧，缓存到内存与 App 沙箱，供列表/网格缩略图兜底。
//
// 设计约束：
// - 远程源（networkUrl）、系统相册资产（assetId 非空）不走本服务；
// - 抽取串行排队，避免网格滚动时同时拉起多个播放器；
// - 任何异常/超时/解码失败一律返回 null，由上层回退兜底图标，不抛错；
// - 沙箱缓存按 pathHash 落盘，meta 记录修改时间与大小，文件变更后自动失效重抽。
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:media_kit/media_kit.dart';
import 'package:media_kit_video/media_kit_video.dart';
import 'package:path_provider/path_provider.dart';

import '../models/local_video_item.dart';
import '../utils/logger.dart';

class LocalFrameExtractor {
  LocalFrameExtractor._();

  /// 内存缓存：pathHash → 帧字节（jpeg）
  static final Map<String, Uint8List> _mem = {};
  static const int _maxMemEntries = 200;

  /// 串行抽取队列：保证同一时刻只有一个后台播放器在抽帧
  static Future<dynamic> _chain = Future.value();

  /// 抽取超时（打开 + 出首帧 + 截图整体上限）
  static const Duration _extractionTimeout = Duration(seconds: 6);

  /// 沙箱帧缓存子目录（与 scrape_media 同级，独立命名便于清理）
  static const String _framesDir = 'scrape_media/frames';

  /// 是否需要为本条目抽帧：仅本地真实文件、无 assetId、非远程源。
  static bool _needsFrame(LocalVideoItem item) {
    if (item.assetId != null) return false; // 系统相册走图库封面
    if (item.networkUrl != null && item.networkUrl!.isNotEmpty) return false;
    final p = item.path;
    if (p.isEmpty) return false;
    // 仅处理本地文件路径；content:// 等特殊 URI 不直接交给 mpv 打开
    return p.startsWith('/');
  }

  /// 取首帧字节：命中缓存直接返回；否则排队抽取。失败返回 null。
  static Future<Uint8List?> snapshot(LocalVideoItem item) async {
    if (!_needsFrame(item)) return null;

    // 内存命中
    final mem = _mem[item.pathHash];
    if (mem != null) return mem;

    // 沙箱缓存命中（meta 与当前文件状态一致）
    final cached = await _readCache(item);
    if (cached != null) {
      _putMem(item.pathHash, cached);
      return cached;
    }

    // 串行排队执行抽取
    final completer = Completer<Uint8List?>();
    _chain = _chain.then((_) => _runExtraction(item, completer));
    return completer.future;
  }

  /// 队列节点：真正执行一次抽帧并回填 completer。
  static Future<void> _runExtraction(
      LocalVideoItem item, Completer<Uint8List?> completer) async {
    Uint8List? result;
    try {
      result = await _extractOnce(item).timeout(_extractionTimeout);
    } catch (e) {
      AppLogger.warn('本地视频首帧抽取失败',
          data: {'path': item.path, 'error': e.toString()});
      result = null;
    }
    if (result != null) {
      _putMem(item.pathHash, result);
      await _writeCache(item, result);
    }
    completer.complete(result);
  }

  /// 单次抽帧：打开本地文件 → 等出帧 → 略作 seek 避开黑场 → 截图 → 释放播放器。
  static Future<Uint8List?> _extractOnce(LocalVideoItem item) async {
    final file = File(item.path);
    if (!await file.exists() || await file.length() == 0) return null;

    Player? player;
    try {
      player = Player(
        configuration: const PlayerConfiguration(
          title: 'thumb',
          logLevel: MPVLogLevel.error,
        ),
      );
      // 挂载视频输出（vo），保证解码出帧；无需持有控制器引用。
      VideoController(player);

      await player.open(Media(item.path), play: false);

      // 等待视频流出帧（width 就绪），最多等 3 秒；超时也继续尝试截图。
      await _waitForVideo(player, const Duration(seconds: 3));

      // 跳到起始后一小段，避开片头黑场/渐变。
      await player.seek(const Duration(milliseconds: 200));
      await Future<void>.delayed(const Duration(milliseconds: 300));

      final shot = await player.screenshot(format: 'image/jpeg');
      if (shot == null || shot.isEmpty) return null;
      return shot;
    } finally {
      player?.dispose();
    }
  }

  /// 等待视频流就绪（width 出现），超时不视为失败。
  static Future<void> _waitForVideo(Player player, Duration timeout) {
    final ready = player.stream.width.firstWhere((w) => w != null && w > 0);
    return ready.timeout(timeout, onTimeout: () => null);
  }

  static void _putMem(String key, Uint8List bytes) {
    if (_mem.length >= _maxMemEntries) {
      _mem.remove(_mem.keys.first); // 淘汰最旧
    }
    _mem[key] = bytes;
  }

  // ---- 沙箱缓存 ----

  static String _safeName(String pathHash) =>
      md5.convert(utf8.encode(pathHash)).toString();

  static Future<Directory> _framesDirectory() async {
    final docs = await getApplicationDocumentsDirectory();
    final dir = Directory('${docs.path}/$_framesDir');
    if (!await dir.exists()) await dir.create(recursive: true);
    return dir;
  }

  /// 读取沙箱缓存；meta 与当前修改时间/大小不一致则视为失效。
  static Future<Uint8List?> _readCache(LocalVideoItem item) async {
    try {
      final dir = await _framesDirectory();
      final base = _safeName(item.pathHash);
      final meta = File('${dir.path}/$base.meta');
      final img = File('${dir.path}/$base.jpg');
      if (!await meta.exists() || !await img.exists()) return null;

      final parts = (await meta.readAsString()).split('|');
      if (parts.length != 2) return null;
      final mtime = int.tryParse(parts[0]);
      final size = int.tryParse(parts[1]);
      if (mtime != item.modifiedAt.millisecondsSinceEpoch ||
          size != item.sizeBytes) {
        return null; // 文件已变更，缓存失效
      }
      final bytes = await img.readAsBytes();
      return bytes.isEmpty ? null : bytes;
    } catch (e) {
      // 沙箱不可用（如测试环境无 path_provider）时静默回退到内存/重抽
      return null;
    }
  }

  static Future<void> _writeCache(LocalVideoItem item, Uint8List bytes) async {
    try {
      final dir = await _framesDirectory();
      final base = _safeName(item.pathHash);
      final img = File('${dir.path}/$base.jpg');
      final meta = File('${dir.path}/$base.meta');
      await img.writeAsBytes(bytes, flush: false);
      await meta.writeAsString(
          '${item.modifiedAt.millisecondsSinceEpoch}|${item.sizeBytes}');
    } catch (e) {
      AppLogger.debug('首帧沙箱缓存写入失败', data: {'error': e.toString()});
    }
  }

  /// 移除指定条目首帧缓存（内存 + 沙箱 jpg/meta）；条目删除/换源时调用，避免孤儿残留
  static Future<void> remove(String pathHash) async {
    _mem.remove(pathHash);
    try {
      final dir = await _framesDirectory();
      final base = _safeName(pathHash);
      for (final f in ['$base.jpg', '$base.meta']) {
        final file = File('${dir.path}/$f');
        if (await file.exists()) await file.delete();
      }
    } catch (e) {
      AppLogger.debug('首帧缓存移除失败',
          data: {'pathHash': pathHash, 'error': e.toString()});
    }
  }

  /// 清空全部首帧缓存（内存 + 沙箱目录）；与清除刮削缓存链路对齐
  static Future<void> clearAll() async {
    _mem.clear();
    try {
      final dir = await _framesDirectory();
      if (await dir.exists()) await dir.delete(recursive: true);
    } catch (e) {
      AppLogger.debug('首帧缓存清空失败', data: {'error': e.toString()});
    }
  }
}
