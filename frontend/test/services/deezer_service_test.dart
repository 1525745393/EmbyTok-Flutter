/// Deezer 服务测试
library;

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:embytok_flutter/services/deezer_service.dart';

/// 按顺序返回预置状态码/响应体的假 HttpClient（只实现 getUrl + close）
class _FakeHttpClient implements HttpClient {
  _FakeHttpClient(this.replies);

  /// (statusCode, body) 序列，超出长度时复用最后一项
  final List<(int, String)> replies;
  int calls = 0;

  @override
  Future<HttpClientRequest> getUrl(Uri url) async {
    final reply = replies[calls < replies.length ? calls : replies.length - 1];
    calls++;
    return _FakeRequest(reply.$1, reply.$2);
  }

  @override
  void close({bool force = false}) {}

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      super.noSuchMethod(invocation);
}

class _FakeRequest implements HttpClientRequest {
  _FakeRequest(this.statusCode, this.body);

  final int statusCode;
  final String body;

  @override
  Future<HttpClientResponse> close() async =>
      _FakeResponse(statusCode, body);

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      super.noSuchMethod(invocation);
}

class _FakeResponse extends Stream<List<int>> implements HttpClientResponse {
  _FakeResponse(this.statusCode, this.body);

  @override
  final int statusCode;
  final String body;

  @override
  StreamSubscription<List<int>> listen(
    void Function(List<int>)? onData, {
    Function? onError,
    void Function()? onDone,
    bool? cancelOnError,
  }) {
    return Stream<List<int>>.value(utf8.encode(body)).listen(
      onData,
      onError: onError,
      onDone: onDone,
      cancelOnError: cancelOnError,
    );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      super.noSuchMethod(invocation);
}

void main() {
  group('DeezerService 负缓存', () {
    test('搜索接口 500 不写负缓存：第二次查询会重试并成功', () async {
      final client = _FakeHttpClient([
        (500, ''),
        (
          200,
          jsonEncode({
            'data': [
              {'id': 1, 'name': '王菲'}
            ],
          })
        ),
        (
          200,
          jsonEncode({
            'id': 1,
            'name': '王菲',
            'picture_xl': 'https://deezer.example/wangfei.jpg',
          })
        ),
      ]);
      final service = DeezerService(client: client);

      expect(await service.fetchArtistInfo('王菲'), isNull);

      final retried = await service.fetchArtistInfo('王菲');
      expect(client.calls, 3, reason: '失败不应被缓存为「无记录」');
      expect(retried, isNotNull);
      expect(retried!.bestImageUrl, 'https://deezer.example/wangfei.jpg');
    });

    test('搜索无结果属于明确无记录，写负缓存避免重复请求', () async {
      final client = _FakeHttpClient([
        (200, jsonEncode({'data': []})),
      ]);
      final service = DeezerService(client: client);

      expect(await service.fetchArtistInfo('不存在歌手XYZ'), isNull);
      expect(await service.fetchArtistInfo('不存在歌手XYZ'), isNull);
      expect(client.calls, 1);
    });

    test('详情接口 429 不写负缓存', () async {
      final client = _FakeHttpClient([
        (
          200,
          jsonEncode({
            'data': [
              {'id': 7, 'name': '陈奕迅'}
            ],
          })
        ),
        (429, ''),
        // 重试：搜索 + 详情各一次
        (
          200,
          jsonEncode({
            'data': [
              {'id': 7, 'name': '陈奕迅'}
            ],
          })
        ),
        (
          200,
          jsonEncode({'id': 7, 'name': '陈奕迅', 'description': '香港歌手'})
        ),
      ]);
      final service = DeezerService(client: client);

      expect(await service.fetchArtistInfo('陈奕迅'), isNull);

      final retried = await service.fetchArtistInfo('陈奕迅');
      expect(retried, isNotNull);
      expect(retried!.description, '香港歌手');
    });
  });

  group('DeezerArtistInfo', () {
    group('fromJson', () {
      test('正确解析完整 JSON', () {
        final json = {
          'id': '12345',
          'name': 'Taylor Swift',
          'picture_small': 'https://api.deezer.com/artist/123/56.jpg',
          'picture_medium': 'https://api.deezer.com/artist/123/250.jpg',
          'picture_big': 'https://api.deezer.com/artist/123/500.jpg',
          'picture_xl': 'https://api.deezer.com/artist/123/1000.jpg',
          'nb_album': 20,
          'nb_fan': 50000000,
          'description': 'Taylor Swift is an American singer-songwriter.',
        };
        final info = DeezerArtistInfo.fromJson(json);
        expect(info.name, 'Taylor Swift');
        expect(info.pictureSmall, 'https://api.deezer.com/artist/123/56.jpg');
        expect(info.pictureMedium, 'https://api.deezer.com/artist/123/250.jpg');
        expect(info.pictureBig, 'https://api.deezer.com/artist/123/500.jpg');
        expect(info.pictureXl, 'https://api.deezer.com/artist/123/1000.jpg');
        expect(info.nbAlbum, 20);
        expect(info.nbFan, 50000000);
        expect(info.description, 'Taylor Swift is an American singer-songwriter.');
      });

      test('空 JSON 使用默认值', () {
        final info = DeezerArtistInfo.fromJson(<String, dynamic>{});
        expect(info.name, '');
        expect(info.pictureSmall, isNull);
        expect(info.pictureMedium, isNull);
        expect(info.pictureBig, isNull);
        expect(info.pictureXl, isNull);
        expect(info.nbAlbum, isNull);
        expect(info.nbFan, isNull);
        expect(info.description, isNull);
      });

      test('缺失 name 字段时使用空字符串', () {
        final info = DeezerArtistInfo.fromJson(<String, dynamic>{
          'nb_fan': 1000,
        });
        expect(info.name, '');
        expect(info.nbFan, 1000);
      });
    });

    group('bestImageUrl', () {
      test('优先使用 XL 尺寸头像', () {
        const info = DeezerArtistInfo(
          name: 'Test',
          pictureSmall: 'small.jpg',
          pictureMedium: 'medium.jpg',
          pictureBig: 'big.jpg',
          pictureXl: 'xl.jpg',
        );
        expect(info.bestImageUrl, 'xl.jpg');
      });

      test('无 XL 时使用 Big 尺寸', () {
        const info = DeezerArtistInfo(
          name: 'Test',
          pictureSmall: 'small.jpg',
          pictureMedium: 'medium.jpg',
          pictureBig: 'big.jpg',
        );
        expect(info.bestImageUrl, 'big.jpg');
      });

      test('无 XL/Big 时使用 Medium 尺寸', () {
        const info = DeezerArtistInfo(
          name: 'Test',
          pictureSmall: 'small.jpg',
          pictureMedium: 'medium.jpg',
        );
        expect(info.bestImageUrl, 'medium.jpg');
      });

      test('仅 Small 尺寸时使用 Small', () {
        const info = DeezerArtistInfo(
          name: 'Test',
          pictureSmall: 'small.jpg',
        );
        expect(info.bestImageUrl, 'small.jpg');
      });

      test('无头像时返回 null', () {
        const info = DeezerArtistInfo(name: 'Test');
        expect(info.bestImageUrl, isNull);
      });
    });

    group('hasImage', () {
      test('有头像时返回 true', () {
        const info = DeezerArtistInfo(
          name: 'Test',
          pictureXl: 'xl.jpg',
        );
        expect(info.hasImage, true);
      });

      test('无头像时返回 false', () {
        const info = DeezerArtistInfo(name: 'Test');
        expect(info.hasImage, false);
      });

      test('空头像 URL 时返回 false', () {
        const info = DeezerArtistInfo(
          name: 'Test',
          pictureXl: '',
        );
        expect(info.hasImage, false);
      });
    });

    group('hasBio', () {
      test('有简介时返回 true', () {
        const info = DeezerArtistInfo(
          name: 'Test',
          description: 'This is a description.',
        );
        expect(info.hasBio, true);
      });

      test('无简介时返回 false', () {
        const info = DeezerArtistInfo(name: 'Test');
        expect(info.hasBio, false);
      });

      test('空简介时返回 false', () {
        const info = DeezerArtistInfo(
          name: 'Test',
          description: '',
        );
        expect(info.hasBio, false);
      });
    });
  });
}
