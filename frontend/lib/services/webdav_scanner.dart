import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../models/file_source.dart';
import '../models/local_video_item.dart';
import '../utils/logger.dart';

/// WebDAV 扫描服务（P1 第三批）
///
/// 用 PROPFIND 遍历目录，收集视频文件列表。
class WebdavScanner {
  /// 最多收集 5000 个视频，与本地目录扫描器口径一致，避免大库递归过久
  static const int maxFiles = 5000;

  /// 测试 WebDAV 连通性（与 [SmbScanner.testConnection] 口径对称）
  ///
  /// 发一次 PROPFIND 探测根目录：返回 null 表示连通（207/200），
  /// 否则返回面向用户的错误文案（认证失败 / 状态码 / 不可达 / 超时 / 地址格式）。
  static Future<String?> testConnection({
    required String url,
    String? username,
    String? password,
  }) async {
    final baseUrl = url.trim();
    if (baseUrl.isEmpty) return '请填写 WebDAV 地址';

    final auth =
        'Basic ${base64Encode(utf8.encode('${username ?? ''}:${password ?? ''}'))}';
    http.Client? client;
    try {
      final uri = Uri.parse(baseUrl);
      client = http.Client();
      final req = http.Request('PROPFIND', uri);
      req.headers.addAll({
        'Authorization': auth,
        'Depth': '1',
        'Content-Type': 'application/xml; charset=utf-8',
      });
      req.body = '<?xml version="1.0"?>'
          '<d:propfind xmlns:d="DAV:"><d:prop><d:displayname/></d:prop></d:propfind>';
      final streamed =
          await client.send(req).timeout(const Duration(seconds: 10));
      final resp = await http.Response.fromStream(streamed);

      if (resp.statusCode == 207 || resp.statusCode == 200) return null;
      if (resp.statusCode == 401 || resp.statusCode == 403) {
        return '认证失败（用户名或密码错误）';
      }
      return '服务器返回状态码 ${resp.statusCode}';
    } on SocketException catch (e) {
      return '无法连接 $baseUrl — ${e.message}';
    } on TimeoutException {
      return '连接超时，请检查地址与网络';
    } on FormatException catch (e) {
      return '地址格式错误: $e';
    } catch (e) {
      return '连接失败: $e';
    } finally {
      client?.close();
    }
  }

  /// 扫描 WebDAV 源，返回视频项列表
  Future<List<LocalVideoItem>> scan(FileSource source) async {
    final baseUrl = source.config['url'] ?? '';
    final user = source.config['username'] ?? '';
    final pass = source.config['password'] ?? '';
    if (baseUrl.isEmpty) return [];

    final auth = 'Basic ${base64Encode(utf8.encode('$user:$pass'))}';
    final items = <LocalVideoItem>[];

    await _walk(baseUrl, auth, source.id, items, depth: 0);
    return items;
  }

  Future<void> _walk(
    String url,
    String auth,
    String sourceId,
    List<LocalVideoItem> out, {
    int depth = 0,
  }) async {
    if (depth > 5) return; // 防递归过深
    if (out.length >= maxFiles) return; // 文件数量上限截断

    try {
      final client = http.Client();
      try {
        final req = http.Request('PROPFIND', Uri.parse(url));
        req.headers.addAll({
          'Authorization': auth,
          'Depth': '1',
          'Content-Type': 'application/xml; charset=utf-8',
        });
        req.body = '<?xml version="1.0"?>'
            '<d:propfind xmlns:d="DAV:">'
            '<d:prop><d:displayname/><d:resourcetype/>'
            '<d:getcontentlength/><d:getlastmodified/></d:prop>'
            '</d:propfind>';
        final streamed = await client.send(req).timeout(const Duration(seconds: 15));
        final resp = await http.Response.fromStream(streamed);

        if (resp.statusCode != 207) return;

        final xml = resp.body;
        // 简单解析 <response> 块
        final responses = RegExp(r'<response>(.*?)</response>', dotAll: true).allMatches(xml);
        for (final r in responses) {
          final block = r.group(1) ?? '';
          final href = RegExp(r'<href>(.*?)</href>', dotAll: true).firstMatch(block)?.group(1) ?? '';
          final isCollection = block.contains('<collection/>');
          final size = int.tryParse(RegExp(r'<getcontentlength>(.*?)</getcontentlength>').firstMatch(block)?.group(1) ?? '0') ?? 0;

          if (isCollection) {
            // batch65-F1：Depth:1 响应包含请求目录自身条目，服务器规范化 href
            // （如尾斜杠）与请求 URL 字符串不等，若直接递归会对同一目录反复 PROPFIND
            // 直到 depth 上限——规范化比较后跳过自身
            final childUrl = _joinUrl(url, href);
            final norm = (String u) => u.replaceFirst(RegExp(r'/+$'), '');
            if (norm(childUrl) == norm(url)) continue;
            await _walk(childUrl, auth, sourceId, out, depth: depth + 1);
          } else {
            // 从 href 路径取 basename 判断扩展名
            final basename = Uri.decodeComponent(href.split('/').last);
            final lower = basename.toLowerCase();
            if (kLocalVideoExts.any(lower.endsWith)) {
              final fileUrl = _joinUrl(url, href);
              // batch65-F2：解析 getlastmodified（RFC1123）回填修改时间——
              // 否则恒为扫描时刻，WebDAV 源"最近修改"排序失真且随扫描漂移
              final modifiedStr = RegExp(r'<getlastmodified>(.*?)</getlastmodified>')
                  .firstMatch(block)?.group(1) ?? '';
              final modified = DateTime.tryParse(modifiedStr) ?? DateTime.now();
              out.add(LocalVideoItem(
                id: '$sourceId:$href',
                name: basename.replaceAll(RegExp(r'\.[^.]+$'), ''),
                path: fileUrl,
                sizeBytes: size,
                duration: Duration.zero,
                width: 0,
                height: 0,
                mimeType: 'video/*',
                modifiedAt: modified,
                isAppDirFile: false,
                sourceId: sourceId,
                networkUrl: fileUrl,
                // 播放器需要 Basic Auth 头才能访问 WebDAV 文件
                networkHeaders: {
                  'Authorization': auth,
                  'Accept': 'video/*',
                },
              ));
              if (out.length >= maxFiles) return;
            }
          }
        }
      } finally {
        client.close();
      }
    } catch (e) {
      // 单个目录失败跳过，记录目录线索便于排查
      AppLogger.warn('WebDAV 目录扫描失败', data: {'url': url, 'error': e.toString()});
    }
  }

  String _joinUrl(String base, String href) {
    if (href.startsWith('http')) return href;
    // href 可能是 /dav/video.mp4 相对路径
    final baseUri = Uri.parse(base);
    return baseUri.resolve(href).toString();
  }
}
