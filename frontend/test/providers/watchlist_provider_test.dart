// Watchlist Provider 分页回归测试：验证循环分页合并与页数/条数兜底
// 避免服务端重复满页或 totalCount 异常导致死循环。

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';

import 'package:embytok_flutter/models/models.dart';
import 'package:embytok_flutter/providers/auth_provider.dart';
import 'package:embytok_flutter/providers/embytok_service_provider.dart';
import 'package:embytok_flutter/providers/watchlist_provider.dart';

import '../mocks/mock_services.dart';

class _TestAuthNotifier extends AuthNotifier {
  _TestAuthNotifier(super.ref, AuthState initialState) {
    state = initialState;
  }
}

void main() {
  group('watchlistProvider 分页', () {
    late MockEmbytokService mockService;
    late ProviderContainer container;

    setUp(() {
      mockService = MockEmbytokService();
      final authState = const AuthState(
        isAuthenticated: true,
        user: User(id: 'user-1', name: 'test', accessToken: 'test-token'),
        embyServerUrl: 'http://emby.example.com',
        token: 'test-token',
      );
      container = ProviderContainer(
        overrides: [
          embytokServiceProvider.overrideWithValue(mockService),
          authProvider.overrideWith((ref) => _TestAuthNotifier(ref, authState)),
        ],
      );
    });

    tearDown(() => container.dispose());

    List<MediaItem> _buildItems(int n) => List.generate(
          n,
          (i) => MediaItem(id: 'w-$i', title: 'Watch $i', type: 'Movie'),
        );

    test('多页结果合并：满页后再取尾页，按 totalCount 提前结束', () async {
      when(mockService.getWatchlist(
        limit: anyNamed('limit'),
        offset: anyNamed('offset'),
        userId: anyNamed('userId'),
        serverUrl: anyNamed('serverUrl'),
        token: anyNamed('token'),
      )).thenAnswer((inv) async {
        final offset = inv.namedArguments[#offset] as int? ?? 0;
        if (offset == 0) {
          return FavoritesPageResult(items: _buildItems(100), totalCount: 130);
        }
        return FavoritesPageResult(items: _buildItems(30), totalCount: 130);
      });

      final result = await container.read(watchlistProvider(100).future);

      expect(result.length, 130);
      verify(mockService.getWatchlist(
        limit: 100,
        offset: 0,
        userId: anyNamed('userId'),
        serverUrl: anyNamed('serverUrl'),
        token: anyNamed('token'),
      )).called(1);
      verify(mockService.getWatchlist(
        limit: 100,
        offset: 100,
        userId: anyNamed('userId'),
        serverUrl: anyNamed('serverUrl'),
        token: anyNamed('token'),
      )).called(1);
    });

    test('服务端持续返回满页且 totalCount 虚高：按 maxPages 兜底停止，不死循环', () async {
      // 每页恒返回 100 条、totalCount 虚高，正常分页条件无法退出
      when(mockService.getWatchlist(
        limit: anyNamed('limit'),
        offset: anyNamed('offset'),
        userId: anyNamed('userId'),
        serverUrl: anyNamed('serverUrl'),
        token: anyNamed('token'),
      )).thenAnswer((_) async =>
          FavoritesPageResult(items: _buildItems(100), totalCount: 20000));

      final result = await container.read(watchlistProvider(100).future);

      // maxPages=20，每页 100，兜底 2000 条
      expect(result.length, 2000);
      verify(mockService.getWatchlist(
        limit: anyNamed('limit'),
        offset: anyNamed('offset'),
        userId: anyNamed('userId'),
        serverUrl: anyNamed('serverUrl'),
        token: anyNamed('token'),
      )).called(20);
    });

    test('空首页直接结束，不发起第二页请求', () async {
      when(mockService.getWatchlist(
        limit: anyNamed('limit'),
        offset: anyNamed('offset'),
        userId: anyNamed('userId'),
        serverUrl: anyNamed('serverUrl'),
        token: anyNamed('token'),
      )).thenAnswer((_) async =>
          const FavoritesPageResult(items: [], totalCount: 0));

      final result = await container.read(watchlistProvider(100).future);

      expect(result, isEmpty);
      verify(mockService.getWatchlist(
        limit: anyNamed('limit'),
        offset: anyNamed('offset'),
        userId: anyNamed('userId'),
        serverUrl: anyNamed('serverUrl'),
        token: anyNamed('token'),
      )).called(1);
    });
  });
}
