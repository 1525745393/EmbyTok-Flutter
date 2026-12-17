// 群晖音乐库 Provider 单元测试
//
// 覆盖（v2.401.76 修复）：
// - loadAlbumSongs：getSongs 按专辑过滤默认单页 200，大专辑（>200 首）必须
//   按 offset 循环拉全量（旧实现只取一页，专辑弹层列表与「播放全部」截断，
//   与已修 artistSongsProvider 同族）
// - loadTab(playlists)：歌单列表无触底加载，必须一次循环拉全量
//   （旧实现只取单页 200，歌单超过 200 个时静默截断）
// - 未登录：直接返回空，不发请求
// - loadTab(songs) 单页 200 分页语义回归（不误伤触底加载）

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:embytok_flutter/models/audio_models.dart';
import 'package:embytok_flutter/providers/auth_provider.dart'
    show secureStorageProvider;
import 'package:embytok_flutter/providers/synology_auth_provider.dart';
import 'package:embytok_flutter/providers/syno_accounts_provider.dart';
import 'package:embytok_flutter/providers/synology_music_provider.dart';
import 'package:embytok_flutter/services/synology_audio_api.dart';

import '../mocks/mock_secure_storage.dart';

/// 最小 fake：仅实现认证与分页查询成员，其余走 noSuchMethod 兜底
class _FakeSynologyApi implements SynologyAudioApi {
  _FakeSynologyApi({
    required this.songPages,
    required this.playlistPages,
    this.throwError,
    this.failOnOffset = false,
    this.expireOnce = false,
  });

  /// 每个元素代表一页（limit=200 语义）
  final List<List<AudioSong>> songPages;
  final List<List<AudioPlaylist>> playlistPages;

  /// 非空时相关查询直接抛出该异常（模拟网络/会话失败）
  final Object? throwError;

  /// offset>0 的分页请求抛错（模拟触底加载更多失败）
  final bool failOnOffset;

  /// 首次查询抛 105 会话过期，续期后第二次成功（模拟自动续期重试）
  final bool expireOnce;

  final List<int> songOffsets = [];
  final List<int> playlistOffsets = [];
  int loginCount = 0;
  int searchCall = 0;
  bool _expiredOnce = false;

  @override
  String? serverUrl;
  @override
  String? sid;
  @override
  String? account;

  @override
  bool get isLoggedIn => sid != null && sid!.isNotEmpty;

  @override
  void restoreSession({
    required String serverUrl,
    required String sid,
    String? account,
    String? deviceId,
  }) {
    this.serverUrl = serverUrl;
    this.sid = sid;
    this.account = account;
  }

  @override
  Future<String> login({
    required String serverUrl,
    required String account,
    required String password,
    String? otpCode,
    String? deviceId,
  }) async {
    this.serverUrl = serverUrl;
    this.account = account;
    sid = 'sid-$account';
    loginCount++;
    return sid!;
  }

  @override
  Future<void> logout() async {
    sid = null;
  }

  /// 首次查询抛 105，续期重试后不再抛
  void _checkExpire() {
    if (expireOnce && !_expiredOnce) {
      _expiredOnce = true;
      throw SynologySessionExpiredException();
    }
  }

  @override
  Future<List<AudioSong>> getSongs({
    String? album,
    String? artist,
    String? genre,
    int offset = 0,
    int limit = 200,
  }) async {
    _checkExpire();
    if (throwError != null) throw throwError!;
    if (failOnOffset && offset > 0) throw Exception('分页请求失败');
    songOffsets.add(offset);
    final idx = offset ~/ limit;
    return idx < songPages.length ? songPages[idx] : const [];
  }

  @override
  Future<List<AudioSong>> getPlaylistSongs(String playlistId) async {
    _checkExpire();
    if (throwError != null) throw throwError!;
    return const [];
  }

  @override
  Future<List<AudioPlaylist>> getPlaylists({
    int offset = 0,
    int limit = 200,
    String? type,
  }) async {
    playlistOffsets.add(offset);
    final idx = offset ~/ limit;
    return idx < playlistPages.length ? playlistPages[idx] : const [];
  }

  @override
  Future<AudioSearchResult> search(String keyword) async {
    _checkExpire();
    searchCall++;
    return AudioSearchResult(songs: [_song(1)]);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

AudioSong _song(int id) => AudioSong(id: 'song-$id', title: '歌曲 $id');

AudioAlbum _album(int id) => AudioAlbum(name: '专辑 $id', albumArtist: '周杰伦');

AudioPlaylist _playlist(int id) =>
    AudioPlaylist(id: 'playlist_personal_normal/$id', name: '歌单 $id');

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late MockFlutterSecureStorage mockStorage;
  late _FakeSynologyApi fakeApi;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    mockStorage = MockFlutterSecureStorage();
  });

  ProviderContainer buildContainer() {
    return ProviderContainer(overrides: [
      secureStorageProvider.overrideWithValue(mockStorage),
      synologyAudioApiProvider.overrideWithValue(fakeApi),
    ]);
  }

  /// 通过真实认证链路恢复会话（走 restoreSession，不触发网络）
  Future<void> login(ProviderContainer container) async {
    await container.read(synologyAuthProvider.notifier).restoreSession(
          serverUrl: 'http://192.168.1.100:5000',
          account: 'music',
          sid: 'sid-paged',
        );
    expect(container.read(synologyAuthProvider).isLoggedIn, isTrue);
  }

  group('loadAlbumSongs 分页', () {
    test('专辑歌曲 ≤ 单页上限：只发一次请求', () async {
      fakeApi = _FakeSynologyApi(
        songPages: [List.generate(150, (i) => _song(i))],
        playlistPages: const [],
      );
      final container = buildContainer();
      addTearDown(container.dispose);
      await login(container);

      final songs = await container
          .read(synologyMusicProvider.notifier)
          .loadAlbumSongs(_album(1));

      expect(songs, hasLength(150));
      expect(fakeApi.songOffsets, [0], reason: '一页足够不应翻页');
    });

    test('专辑歌曲超过 200 首：按 offset 循环拉全量，不截断', () async {
      fakeApi = _FakeSynologyApi(
        songPages: [
          List.generate(200, (i) => _song(i)),
          List.generate(200, (i) => _song(200 + i)),
          List.generate(37, (i) => _song(400 + i)),
        ],
        playlistPages: const [],
      );
      final container = buildContainer();
      addTearDown(container.dispose);
      await login(container);

      final songs = await container
          .read(synologyMusicProvider.notifier)
          .loadAlbumSongs(_album(1));

      expect(songs, hasLength(437), reason: '200+200+37 全部拉取');
      expect(fakeApi.songOffsets, [0, 200, 400], reason: 'offset 应按页递增');
      expect(fakeApi.songOffsets, hasLength(3), reason: '尾页不满 200 即停止，不发多余请求');
    });

    test('未登录：直接返回空列表，不发请求', () async {
      fakeApi = _FakeSynologyApi(songPages: const [], playlistPages: const []);
      final container = buildContainer();
      addTearDown(container.dispose);

      final songs = await container
          .read(synologyMusicProvider.notifier)
          .loadAlbumSongs(_album(1));

      expect(songs, isEmpty);
      expect(fakeApi.songOffsets, isEmpty);
    });
  });

  group('loadTab(playlists) 拉全量', () {
    test('歌单超过单页 200：一次循环拉全量，不截断', () async {
      fakeApi = _FakeSynologyApi(
        songPages: const [],
        playlistPages: [
          List.generate(200, (i) => _playlist(i)),
          List.generate(200, (i) => _playlist(200 + i)),
          List.generate(30, (i) => _playlist(400 + i)),
        ],
      );
      final container = buildContainer();
      addTearDown(container.dispose);
      await login(container);

      await container
          .read(synologyMusicProvider.notifier)
          .loadTab(SynologyMusicTab.playlists);

      final state = container.read(synologyMusicProvider);
      expect(state.playlists, hasLength(430), reason: '200+200+30 全部拉取');
      expect(fakeApi.playlistOffsets, [0, 200, 400], reason: 'offset 应按页递增');
      expect(fakeApi.playlistOffsets, hasLength(3), reason: '尾页不满 200 即停止');
    });

    test('歌单 ≤ 单页：只发一次请求', () async {
      fakeApi = _FakeSynologyApi(
        songPages: const [],
        playlistPages: [List.generate(120, (i) => _playlist(i))],
      );
      final container = buildContainer();
      addTearDown(container.dispose);
      await login(container);

      await container
          .read(synologyMusicProvider.notifier)
          .loadTab(SynologyMusicTab.playlists);

      expect(container.read(synologyMusicProvider).playlists, hasLength(120));
      expect(fakeApi.playlistOffsets, [0], reason: '一页足够不应翻页');
    });

    test('未登录：直接返回空列表，不发请求', () async {
      fakeApi = _FakeSynologyApi(songPages: const [], playlistPages: const []);
      final container = buildContainer();
      addTearDown(container.dispose);

      await container
          .read(synologyMusicProvider.notifier)
          .loadTab(SynologyMusicTab.playlists);

      expect(container.read(synologyMusicProvider).playlists, isEmpty);
      expect(fakeApi.playlistOffsets, isEmpty);
    });
  });

  group('loadTab(songs) 分页语义回归', () {
    test('单页 200：hasMoreSongs 为 true，不多发请求', () async {
      fakeApi = _FakeSynologyApi(
        songPages: [List.generate(200, (i) => _song(i))],
        playlistPages: const [],
      );
      final container = buildContainer();
      addTearDown(container.dispose);
      await login(container);

      await container
          .read(synologyMusicProvider.notifier)
          .loadTab(SynologyMusicTab.songs);

      final state = container.read(synologyMusicProvider);
      expect(state.songs, hasLength(200));
      expect(state.hasMoreSongs, isTrue, reason: '满页应允许触底加载更多');
      expect(fakeApi.songOffsets, [0], reason: '首屏只应请求一次');
    });
  });

  group('加载失败异常上抛（M-2）', () {
    test('专辑歌曲加载失败：异常上抛，不吞成空列表', () async {
      fakeApi = _FakeSynologyApi(
        songPages: const [],
        playlistPages: const [],
        throwError: Exception('网络错误'),
      );
      final container = buildContainer();
      addTearDown(container.dispose);
      await login(container);

      expect(
        () => container
            .read(synologyMusicProvider.notifier)
            .loadAlbumSongs(_album(1)),
        throwsA(isA<Exception>()),
      );
    });

    test('歌单歌曲加载失败：异常上抛，不吞成空列表', () async {
      fakeApi = _FakeSynologyApi(
        songPages: const [],
        playlistPages: const [],
        throwError: Exception('网络错误'),
      );
      final container = buildContainer();
      addTearDown(container.dispose);
      await login(container);

      expect(
        () => container
            .read(synologyMusicProvider.notifier)
            .loadPlaylistSongs('playlist_personal_normal/1'),
        throwsA(isA<Exception>()),
      );
    });

    test('流派歌曲加载失败：异常上抛，不吞成空列表', () async {
      fakeApi = _FakeSynologyApi(
        songPages: const [],
        playlistPages: const [],
        throwError: Exception('网络错误'),
      );
      final container = buildContainer();
      addTearDown(container.dispose);
      await login(container);

      expect(
        () => container
            .read(synologyMusicProvider.notifier)
            .loadGenreSongs('流行'),
        throwsA(isA<Exception>()),
      );
    });
  });

  group('loadGenreSongs 流派拉全量（M-3）', () {
    test('流派歌曲超过单页：按 offset 循环拉全量，不截断', () async {
      fakeApi = _FakeSynologyApi(
        songPages: [
          List.generate(200, (i) => _song(i)),
          List.generate(120, (i) => _song(200 + i)),
        ],
        playlistPages: const [],
      );
      final container = buildContainer();
      addTearDown(container.dispose);
      await login(container);

      final songs = await container
          .read(synologyMusicProvider.notifier)
          .loadGenreSongs('流行');

      expect(songs, hasLength(320), reason: '200+120 全部拉取');
      expect(fakeApi.songOffsets, [0, 200], reason: 'offset 应按页递增');
    });

    test('未登录：直接返回空列表，不发请求', () async {
      fakeApi = _FakeSynologyApi(songPages: const [], playlistPages: const []);
      final container = buildContainer();
      addTearDown(container.dispose);

      final songs = await container
          .read(synologyMusicProvider.notifier)
          .loadGenreSongs('流行');

      expect(songs, isEmpty);
      expect(fakeApi.songOffsets, isEmpty);
    });
  });

  group('在途并发守卫（M-5）', () {
    test('同一分类在途并发：复用同一请求，不重复拉取', () async {
      fakeApi = _FakeSynologyApi(
        songPages: [List.generate(150, (i) => _song(i))],
        playlistPages: const [],
      );
      final container = buildContainer();
      addTearDown(container.dispose);
      await login(container);

      final notifier = container.read(synologyMusicProvider.notifier);
      final f1 = notifier.loadTab(SynologyMusicTab.songs);
      final f2 = notifier.loadTab(SynologyMusicTab.songs);
      await Future.wait([f1, f2]);

      expect(fakeApi.songOffsets, [0], reason: '并发两次只应发一次请求');
      expect(container.read(synologyMusicProvider).songs, hasLength(150));
    });

    test('force 刷新不复用在途请求，强制重新拉取', () async {
      fakeApi = _FakeSynologyApi(
        songPages: [List.generate(150, (i) => _song(i))],
        playlistPages: const [],
      );
      final container = buildContainer();
      addTearDown(container.dispose);
      await login(container);

      final notifier = container.read(synologyMusicProvider.notifier);
      await notifier.loadTab(SynologyMusicTab.songs);
      await notifier.loadTab(SynologyMusicTab.songs, force: true);

      expect(fakeApi.songOffsets, [0, 0], reason: 'force 应发起第二次请求');
    });
  });

  group('reset 清空内存状态（M-4）', () {
    test('reset 后列表/搜索态清空，已加载标记复位可重新请求', () async {
      fakeApi = _FakeSynologyApi(
        songPages: [List.generate(150, (i) => _song(i))],
        playlistPages: const [],
      );
      final container = buildContainer();
      addTearDown(container.dispose);
      await login(container);

      final notifier = container.read(synologyMusicProvider.notifier);
      await notifier.loadTab(SynologyMusicTab.songs);
      expect(container.read(synologyMusicProvider).songs, hasLength(150));

      notifier.reset();
      final state = container.read(synologyMusicProvider);
      expect(state.songs, isEmpty);
      expect(state.albums, isEmpty);
      expect(state.artists, isEmpty);
      expect(state.playlists, isEmpty);
      expect(state.isSearching, isFalse);
      expect(state.searchResult, isNull);

      // _loaded 已复位，再次加载应重新发请求
      await notifier.loadTab(SynologyMusicTab.songs);
      expect(fakeApi.songOffsets, [0, 0]);
      expect(container.read(synologyMusicProvider).songs, hasLength(150));
    });
  });

  group('分页失败状态一致性（M-7）', () {
    test('触底加载更多失败：保留旧列表，写入 error，结束加载态', () async {
      fakeApi = _FakeSynologyApi(
        songPages: [List.generate(200, (i) => _song(i))],
        playlistPages: const [],
        failOnOffset: true,
      );
      final container = buildContainer();
      addTearDown(container.dispose);
      await login(container);

      final notifier = container.read(synologyMusicProvider.notifier);
      await notifier.loadTab(SynologyMusicTab.songs);
      expect(container.read(synologyMusicProvider).songs, hasLength(200));
      expect(container.read(synologyMusicProvider).hasMoreSongs, isTrue);

      await notifier.loadMoreSongs();

      final state = container.read(synologyMusicProvider);
      expect(state.songs, hasLength(200), reason: '失败时旧列表不被清空');
      expect(state.isLoadingMoreSongs, isFalse);
      expect(state.error, isNotNull, reason: '失败应写入 error 便于诊断');
      expect(state.loadMoreFailedSongs, isTrue,
          reason: '失败应置位歌曲分页失败标记，供底部重试槽位渲染');
    });

    test('重拉成功后分页失败标记复位，不再展示重试槽位', () async {
      fakeApi = _FakeSynologyApi(
        songPages: [List.generate(200, (i) => _song(i))],
        playlistPages: const [],
        failOnOffset: true,
      );
      final container = buildContainer();
      addTearDown(container.dispose);
      await login(container);

      final notifier = container.read(synologyMusicProvider.notifier);
      await notifier.loadTab(SynologyMusicTab.songs);
      await notifier.loadMoreSongs();
      expect(container.read(synologyMusicProvider).loadMoreFailedSongs, isTrue);

      // 整列表 force 重拉（offset=0 不受 failOnOffset 影响）成功后复位
      await notifier.loadTab(SynologyMusicTab.songs, force: true);
      final state = container.read(synologyMusicProvider);
      expect(state.loadMoreFailedSongs, isFalse);
      expect(state.songs, hasLength(200));
    });
  });

  /// 给当前在线槽配保存凭据，使 renewSession 可凭密码重登成功
  Future<void> bindCredentials(ProviderContainer container) async {
    final accounts = container.read(synoAccountsProvider.notifier);
    final account = await accounts.addAccount(
      serverUrl: 'http://192.168.1.100:5000',
      username: 'music',
      password: 'pw',
    );
    await accounts.setCurrent(account.accountId);
  }

  group('二级页面自动续期重试（105）', () {
    test('专辑歌曲首次过期：自动续期一次后重试成功', () async {
      fakeApi = _FakeSynologyApi(
        songPages: [List.generate(2, (i) => _song(i))],
        playlistPages: const [],
        expireOnce: true,
      );
      final container = buildContainer();
      addTearDown(container.dispose);
      await login(container);
      await bindCredentials(container);

      final songs = await container
          .read(synologyMusicProvider.notifier)
          .loadAlbumSongs(_album(1));

      expect(songs, hasLength(2));
      expect(fakeApi.loginCount, 1, reason: '续期重登一次');
      expect(fakeApi.songOffsets, [0]);
    });

    test('搜索首次过期：自动续期一次后重试成功', () async {
      fakeApi = _FakeSynologyApi(
        songPages: const [],
        playlistPages: const [],
        expireOnce: true,
      );
      final container = buildContainer();
      addTearDown(container.dispose);
      await login(container);
      await bindCredentials(container);

      await container.read(synologyMusicProvider.notifier).search('周杰伦');
      final state = container.read(synologyMusicProvider);
      expect(state.searchResult?.songs, hasLength(1));
      expect(fakeApi.loginCount, 1);
      expect(fakeApi.searchCall, 1);
    });

    test('续期失败：105 异常原样上抛，不吞成空列表', () async {
      fakeApi = _FakeSynologyApi(
        songPages: [List.generate(2, (i) => _song(i))],
        playlistPages: const [],
        expireOnce: true,
      );
      final container = buildContainer();
      addTearDown(container.dispose);
      await login(container);
      // 不配凭据：renewSession 返回 false，105 原样上抛

      expect(
        () => container
            .read(synologyMusicProvider.notifier)
            .loadAlbumSongs(_album(1)),
        throwsA(isA<SynologySessionExpiredException>()),
      );
      expect(fakeApi.loginCount, 0, reason: '无凭据不发起重登');
    });
  });
}
