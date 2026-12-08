// 下载服务单元测试
//
// 覆盖：
// - deleteDownloaded：删除已下载歌曲时，除清理已下载索引外，任务列表里
//   残留的同曲目完成记录必须一并清除；否则再次加入下载队列会被去重逻辑
//   误判为「已完成」而跳过，本地实际已无文件却无法重新入队。

import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:embytok_flutter/services/synology_download_service.dart';

void main() {
  final svc = SynologyDownloadService.instance;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('删除已下载歌曲后，残留的完成任务记录一并清除', () async {
    final prefs = await SharedPreferences.getInstance();

    const task = <String, dynamic>{
      'songId': 's1',
      'title': '曲目',
      'artist': '歌手',
      'coverUrl': null,
      'status': 'completed',
      'progress': 1.0,
      'downloadedBytes': 0,
      'totalBytes': 0,
      'savedPath': null,
      'addedAtMs': 0,
      'errorMessage': null,
    };
    const downloaded = <String, dynamic>{
      's1': <String, dynamic>{
        'path': '/nonexistent/offline.audio',
        'title': '曲目',
        'artist': '歌手',
        'fileSize': 0,
        'ts': 0,
      },
    };

    await prefs.setString('download_tasks_v1', jsonEncode([task]));
    await prefs.setString('downloaded_songs_v1', jsonEncode(downloaded));

    await svc.deleteDownloaded('s1');

    final tasks = await svc.loadTasks();
    final result = await svc.loadDownloaded();
    expect(tasks, isEmpty, reason: '完成任务记录应随已下载歌曲一并清除');
    expect(result, isEmpty);
  });
}
