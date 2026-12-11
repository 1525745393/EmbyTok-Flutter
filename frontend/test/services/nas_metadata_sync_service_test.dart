// NAS 元数据同步服务单元测试
//
// 覆盖 FileStation 列表解析：文件名解码必须只裁剪末尾的 `.json` 扩展名，
// 歌手名本身含 `.json` 片段时（如 "AC.json"）不能被连带裁掉。
// 上传时的文件名为 `Uri.encodeComponent(歌手名) + '.json'`，`.json.json`
// 这类双层后缀即由此产生，解码必须与编码严格互逆。

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http_mock_adapter/http_mock_adapter.dart';

import 'package:embytok_flutter/services/nas_metadata_sync_service.dart';
import 'package:embytok_flutter/services/synology_audio_api.dart';

void main() {
  const serverUrl = 'http://192.168.1.100:5000';
  const sid = 'test-sid-123';

  late Dio dio;
  late DioAdapter adapter;
  late SynologyAudioApi api;
  late NasMetadataSyncService service;

  setUp(() {
    dio = Dio(BaseOptions());
    adapter = DioAdapter(dio: dio);
    dio.httpClientAdapter = adapter;
    api = SynologyAudioApi(dio: dio);
    service = NasMetadataSyncService(dio: dio);
  });

  /// 建立已登录会话（isLoggedIn 需要 _sid 非空）
  Future<void> login() async {
    adapter.onPost(
      '$serverUrl/webapi/entry.cgi',
      (server) => server.reply(200, {
        'success': true,
        'data': {'sid': sid},
      }),
      data: {
        'api': 'SYNO.API.Auth',
        'version': 6,
        'method': 'login',
        'session': 'audiostation',
        'account': 'user',
        'passwd': 'pass',
        'format': 'sid',
        'enable_device_token': 'yes',
      },
    );
    await api.login(serverUrl: serverUrl, account: 'user', password: 'pass');
  }

  /// mock FileStation List 响应
  void mockList(List<Map<String, dynamic>> files) {
    adapter.onGet(
      '$serverUrl/webapi/entry.cgi',
      (server) => server.reply(200, {
        'success': true,
        'data': {'files': files},
      }),
      queryParameters: {
        'api': 'SYNO.FileStation.List',
        'method': 'list',
        'version': '2',
        'folder_path': '/appdata/EmbTok/artist_metadata',
        '_sid': sid,
      },
    );
  }

  group('listMetadataFiles', () {
    test('只裁剪末尾 .json，歌手名内的 .json 保留', () async {
      await login();
      mockList([
        {'name': '周杰伦.json', 'isdir': false},
        // 歌手名 "AC.json" 上传后文件名为 "AC.json.json"
        {'name': 'AC.json.json', 'isdir': false},
        {'name': 'readme.txt', 'isdir': false},
      ]);

      final artists = await service.listMetadataFiles(api: api);

      expect(artists, containsAll(<String>['周杰伦', 'AC.json']));
      expect(artists, isNot(contains('AC')));
      expect(artists, isNot(contains('readme.txt')));
      expect(artists.length, 2);
    });
  });
}