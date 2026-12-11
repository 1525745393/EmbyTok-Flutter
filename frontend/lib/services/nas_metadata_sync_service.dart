// NAS 元数据同步服务
//
// 歌手简介功能 V1.1
// 使用群晖 File Station API 将歌手元数据同步到 NAS，支持多设备共享。
//
// 元数据存储路径：/appdata/EmbTok/artist_metadata/<歌手名>.json
//
// File Station API 文档：
// - 上传：SYNO.FileStation.Upload (v2)
// - 下载：SYNO.FileStation.Download (v2)
// - 列出：SYNO.FileStation.List (v2)
// - 创建文件夹：SYNO.FileStation.CreateFolder (v2)

import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:dio/io.dart';

import '../models/artist_metadata.dart';
import '../utils/logger.dart';
import 'synology_audio_api.dart';

/// NAS 元数据同步服务
class NasMetadataSyncService {
  NasMetadataSyncService({Dio? dio})
      : _dio = dio ??
            Dio(BaseOptions(
              connectTimeout: const Duration(seconds: 15),
              receiveTimeout: const Duration(seconds: 30),
            )) {
    // 群晖 NAS 默认使用自签名证书，仅对私网/局域网地址放行证书校验
    if (dio == null) {
      _dio.httpClientAdapter = IOHttpClientAdapter(
        validateCertificate: (cert, host, port) {
          final h = host.toLowerCase();
          if (h == 'localhost' || h.startsWith('192.168.') || h.startsWith('10.') || h.startsWith('172.')) {
            return true;
          }
          return false;
        },
      );
    }
  }

  final Dio _dio;

  /// 元数据存储根目录
  static const String _metadataRootPath = '/appdata/EmbTok/artist_metadata';

  /// 会话级内存缓存：歌手名 → 元数据（避免重复下载）
  final Map<String, ArtistMetadata?> _downloadCache = {};

  /// 从 NAS 下载歌手元数据
  ///
  /// 返回 null 表示 NAS 上无此歌手的元数据或下载失败。
  Future<ArtistMetadata?> downloadMetadata(
    String artistName, {
    required SynologyAudioApi api,
  }) async {
    final key = artistName.trim();
    if (key.isEmpty) return null;
    if (_downloadCache.containsKey(key)) return _downloadCache[key];

    try {
      if (!api.isLoggedIn) {
        AppLogger.warn('NAS 元数据下载失败：未登录群晖', data: {'artist': key});
        return null;
      }

      final filePath = '$_metadataRootPath/${Uri.encodeComponent(key)}.json';
      final url = '${api.serverUrl}/webapi/entry.cgi';

      final response = await _dio.get<dynamic>(
        url,
        queryParameters: {
          'api': 'SYNO.FileStation.Download',
          'method': 'download',
          'version': '2',
          'path': filePath,
          '_sid': api.sid,
        },
        options: Options(
          responseType: ResponseType.bytes,
        ),
      );

      if (response.statusCode != 200) {
        // batch142-F1: 失败不缓存 null——会话级缓存若写入 null，
        // 未登录/404/网络瞬断后将整个会话无法重试，与字幕/lrclib
        // "失败不缓存可重试"的既定模式一致。
        return null;
      }

      final bytes = response.data as List<int>;
      final jsonStr = utf8.decode(bytes);
      final json = jsonDecode(jsonStr) as Map<String, dynamic>;

      final metadata = ArtistMetadata.fromJson(json);
      _downloadCache[key] = metadata;

      AppLogger.debug('NAS 元数据下载成功',
          data: {'artist': key, 'source': metadata.sourceDisplayName});
      return metadata;
    } catch (e) {
      AppLogger.warn('NAS 元数据下载失败',
          data: {'artist': key, 'error': e.toString()});
      // batch142-F1: 异常同样不缓存 null，保持可重试
      return null;
    }
  }

  /// 上传歌手元数据到 NAS
  ///
  /// 返回 true 表示上传成功，false 表示失败。
  Future<bool> uploadMetadata(
    ArtistMetadata metadata, {
    required SynologyAudioApi api,
  }) async {
    try {
      if (!api.isLoggedIn) {
        AppLogger.warn('NAS 元数据上传失败：未登录群晖', data: {'artist': metadata.name});
        return false;
      }

      // 确保目录存在
      await _ensureDirectoryExists(api);

      final fileName = '${Uri.encodeComponent(metadata.name)}.json';
      final url = '${api.serverUrl}/webapi/entry.cgi';

      final jsonStr = jsonEncode(metadata.toJson());
      final jsonBytes = utf8.encode(jsonStr);

      final formData = FormData.fromMap({
        'api': 'SYNO.FileStation.Upload',
        'method': 'upload',
        'version': '2',
        'path': _metadataRootPath,
        'create_parents': 'true',
        'overwrite': 'true',
        '_sid': api.sid,
        'file': MultipartFile.fromBytes(
          jsonBytes,
          filename: fileName,
          contentType: DioMediaType('application', 'json'),
        ),
      });

      final response = await _dio.post<dynamic>(url, data: formData);

      if (response.statusCode == 200) {
        final data = response.data;
        if (data is Map && data['success'] == true) {
          AppLogger.debug('NAS 元数据上传成功', data: {'artist': metadata.name});
          return true;
        }
      }

      AppLogger.warn('NAS 元数据上传失败',
          data: {'artist': metadata.name, 'response': response.data});
      return false;
    } catch (e) {
      AppLogger.warn('NAS 元数据上传失败',
          data: {'artist': metadata.name, 'error': e.toString()});
      return false;
    }
  }

  /// 列出 NAS 上所有歌手元数据文件
  Future<List<String>> listMetadataFiles({
    required SynologyAudioApi api,
  }) async {
    try {
      if (!api.isLoggedIn) return [];

      final url = '${api.serverUrl}/webapi/entry.cgi';
      final response = await _dio.get<dynamic>(
        url,
        queryParameters: {
          'api': 'SYNO.FileStation.List',
          'method': 'list',
          'version': '2',
          'folder_path': _metadataRootPath,
          '_sid': api.sid,
        },
      );

      if (response.statusCode != 200) return [];

      final data = response.data;
      if (data is! Map || data['success'] != true) return [];

      final files = data['data']?['files'] as List<dynamic>?;
      if (files == null) return [];

      return files
          .whereType<Map>()
          .map((f) => f['name']?.toString() ?? '')
          // 只裁掉末尾的 `.json` 扩展名：歌手名本身含 `.json` 时
          // （如 "AC.json" 上传后为 "AC.json.json"）用 replaceAll 会连
          // 名内片段一起删掉，解码结果与上传前的名字不一致。
          .where((name) => name.endsWith(_jsonSuffix))
          .map((name) => name.substring(0, name.length - _jsonSuffix.length))
          .map(_decodeFileName)
          .toList();
    } catch (e) {
      AppLogger.warn('NAS 元数据列表获取失败', data: {'error': e.toString()});
      return [];
    }
  }

  /// 元数据文件名后缀
  static const String _jsonSuffix = '.json';

  /// 解码文件名中的百分号转义
  ///
  /// 上传时用 `Uri.encodeComponent` 编码歌手名，下载列表需还原。但
  /// `Uri.decodeComponent` 对未转义的非 ASCII 字符（中文歌手名就是这种
  /// 情况——encodeComponent 只转义特殊字符，中文会原样保留）会抛
  /// "Illegal percent encoding in URI"，一旦抛在 map 里整张列表就变空，
  /// 故仅在确实含 `%` 时尝试解码，失败则原样返回。
  static String _decodeFileName(String name) {
    if (!name.contains('%')) return name;
    try {
      return Uri.decodeComponent(name);
    } catch (_) {
      return name;
    }
  }

  /// 确保元数据目录存在
  Future<void> _ensureDirectoryExists(SynologyAudioApi api) async {
    try {
      final url = '${api.serverUrl}/webapi/entry.cgi';

      // 先检查目录是否存在
      final checkResponse = await _dio.get<dynamic>(
        url,
        queryParameters: {
          'api': 'SYNO.FileStation.List',
          'method': 'list',
          'version': '2',
          'folder_path': _metadataRootPath,
          '_sid': api.sid,
        },
      );

      if (checkResponse.statusCode == 200) {
        final data = checkResponse.data;
        if (data is Map && data['success'] == true) {
          return; // 目录已存在
        }
      }

      // 创建目录（仅一级：父目录须已存在，不存在时由下方日志暴露）
      final parentPath =
          _metadataRootPath.substring(0, _metadataRootPath.lastIndexOf('/'));
      final dirName =
          _metadataRootPath.substring(_metadataRootPath.lastIndexOf('/') + 1);

      final createResponse = await _dio.get<dynamic>(
        url,
        queryParameters: {
          'api': 'SYNO.FileStation.CreateFolder',
          'method': 'create',
          'version': '2',
          'folder_path': parentPath,
          'name': dirName,
          '_sid': api.sid,
        },
      );

      // 必须校验响应：创建失败（如 /appdata/EmbTok 父目录不存在）时
      // 后续上传必然失败，此前无条件打印“创建成功”会把排障线索掩盖掉。
      final createData = createResponse.data;
      if (createData is Map && createData['success'] == true) {
        AppLogger.debug('NAS 元数据目录创建成功', data: {'path': _metadataRootPath});
      } else {
        AppLogger.warn('NAS 元数据目录创建失败', data: {
          'path': _metadataRootPath,
          'parent': parentPath,
          'response': createData,
        });
      }
    } catch (e) {
      AppLogger.warn('NAS 元数据目录创建失败',
          data: {'path': _metadataRootPath, 'error': e.toString()});
    }
  }

  /// 清除下载缓存
  void clearCache() {
    _downloadCache.clear();
  }

  /// 上传歌手收藏列表到 NAS
  Future<bool> uploadFavorites(
    List<String> favorites, {
    required SynologyAudioApi api,
  }) async {
    try {
      if (!api.isLoggedIn) return false;

      const favoritesPath = '/appdata/EmbTok/favorites';
      final url = '${api.serverUrl}/webapi/entry.cgi';

      // 确保收藏目录存在
      await _ensureFavoritesDirectoryExists(api);

      final jsonStr = jsonEncode({'artists': favorites});
      final jsonBytes = utf8.encode(jsonStr);

      final formData = FormData.fromMap({
        'api': 'SYNO.FileStation.Upload',
        'method': 'upload',
        'version': '2',
        'path': favoritesPath,
        'create_parents': 'true',
        'overwrite': 'true',
        '_sid': api.sid,
        'file': MultipartFile.fromBytes(
          jsonBytes,
          filename: 'artists.json',
          contentType: DioMediaType('application', 'json'),
        ),
      });

      final response = await _dio.post<dynamic>(url, data: formData);

      if (response.statusCode == 200) {
        final data = response.data;
        if (data is Map && data['success'] == true) {
          AppLogger.debug('NAS 歌手收藏上传成功', data: {'count': favorites.length});
          return true;
        }
      }

      // 与 uploadMetadata 对齐：失败留日志，否则收藏同步失败无从排查
      AppLogger.warn('NAS 歌手收藏上传失败', data: {
        'count': favorites.length,
        'response': response.data,
      });
      return false;
    } catch (e) {
      AppLogger.warn('NAS 歌手收藏上传失败', data: {'error': e.toString()});
      return false;
    }
  }

  /// 从 NAS 下载歌手收藏列表
  Future<List<String>?> downloadFavorites({
    required SynologyAudioApi api,
  }) async {
    try {
      if (!api.isLoggedIn) return null;

      const favoritesFilePath = '/appdata/EmbTok/favorites/artists.json';
      final url = '${api.serverUrl}/webapi/entry.cgi';

      final response = await _dio.get<dynamic>(
        url,
        queryParameters: {
          'api': 'SYNO.FileStation.Download',
          'method': 'download',
          'version': '2',
          'path': favoritesFilePath,
          '_sid': api.sid,
        },
        options: Options(responseType: ResponseType.bytes),
      );

      if (response.statusCode != 200) return null;

      final bytes = response.data as List<int>?;
      if (bytes == null || bytes.isEmpty) return null;

      final jsonStr = utf8.decode(bytes);
      final Map<String, dynamic> data =
          jsonDecode(jsonStr) as Map<String, dynamic>;
      final List<dynamic> artists = data['artists'] as List<dynamic>? ?? [];

      return artists.map((e) => e.toString()).toList();
    } catch (e) {
      AppLogger.warn('NAS 歌手收藏下载失败', data: {'error': e.toString()});
      return null;
    }
  }

  /// 确保收藏目录存在
  Future<void> _ensureFavoritesDirectoryExists(SynologyAudioApi api) async {
    try {
      const favoritesPath = '/appdata/EmbTok/favorites';
      final url = '${api.serverUrl}/webapi/entry.cgi';

      final checkResponse = await _dio.get<dynamic>(
        url,
        queryParameters: {
          'api': 'SYNO.FileStation.List',
          'method': 'list',
          'version': '2',
          'folder_path': '/appdata/EmbTok',
          '_sid': api.sid,
        },
      );

      if (checkResponse.statusCode == 200) {
        final data = checkResponse.data;
        if (data is Map && data['success'] == true) {
          final files = data['data']?['files'] as List<dynamic>?;
          final exists = files?.any((f) =>
                  f is Map && f['name'] == 'favorites' && f['isdir'] == true) ??
              false;
          if (exists) return;
        }
      }

      // 创建目录
      final createResponse = await _dio.get<dynamic>(
        url,
        queryParameters: {
          'api': 'SYNO.FileStation.CreateFolder',
          'method': 'create',
          'version': '2',
          'folder_path': '/appdata/EmbTok',
          'name': 'favorites',
          '_sid': api.sid,
        },
      );

      // 同 _ensureDirectoryExists：创建失败必须如实告警，否则后续上传
      // 只看到一句“失败”而无从判断目录问题。
      final createData = createResponse.data;
      if (createData is Map && createData['success'] == true) {
        AppLogger.debug('NAS 收藏目录创建成功', data: {'path': favoritesPath});
      } else {
        AppLogger.warn('NAS 收藏目录创建失败', data: {
          'path': favoritesPath,
          'response': createData,
        });
      }
    } catch (e) {
      AppLogger.warn('NAS 收藏目录创建失败',
          data: {'path': '/appdata/EmbTok/favorites', 'error': e.toString()});
    }
  }

  /// 释放资源
  void dispose() {
    _dio.close();
  }
}
