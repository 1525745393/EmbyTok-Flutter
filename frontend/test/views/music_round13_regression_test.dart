/// 音乐库第十三轮回归测试
///
/// 固定本轮三条修复：
/// 1. 迷你播放栏「上一首」在随机模式下不应按 `currentIndex > 0` 禁用：
///    `previous()` 在 shuffle 下是「随机跳另一首」，与下标无关，队列首曲时
///    同样有效；列表/单曲循环模式仍按有无上一首禁用。
/// 2. `ArtistSearchTile` 的聚合信息 Future 必须缓存在 State 中：`get()` 是 async
///    函数，build 里现取现用会每次返回新 Future，父级任何重建都要重新走一遍
///    缓存/持久化解析并退回 waiting。修复后纯重建不应再触发 `get()`。
/// 3. 同名歌手选择器要区分「请求失败」和「确实没有」：Deezer 非 200 一律上抛
///    （不再内部吞成空列表），选择器两源都失败时提示「搜索失败」，只有真的
///    没有结果才提示「未找到匹配的歌手」。
library;

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:embytok_flutter/models/audio_models.dart';
import 'package:embytok_flutter/providers/artist_info_provider.dart';
import 'package:embytok_flutter/providers/providers.dart';
import 'package:embytok_flutter/services/deezer_service.dart';
import 'package:embytok_flutter/views/music/artist_search_picker.dart';
import 'package:embytok_flutter/views/music/mini_player_bar.dart';
import 'package:embytok_flutter/views/music/music_cover_widgets.dart';

// ============================
// 假对象
// ============================

/// 免网络的登录态（SongCover 取封面 URL 需要 api 实例）
class _FakeAuthNotifier extends SynologyAuthNotifier {
  _FakeAuthNotifier(super.ref) : super() {
    state = const SynologyAuthState(
      isLoggedIn: true,
      serverUrl: 'http://192.168.1.6:5000',
      account: 'tester',
      sid: 'mock-sid',
    );
  }
}

/// 固定播放状态、记录 previous() 调用的播放 Notifier
class _StubPlaybackNotifier extends SynologyPlaybackNotifier {
  _StubPlaybackNotifier(Ref ref, SynologyPlaybackState initial) : super(ref) {
    state = initial;
  }

  int previousCalls = 0;

  @override
  Future<void> previous() async {
    previousCalls++;
  }
}

/// 记录 get() 次数、由测试手动完成的歌手信息缓存
class _CountingCache extends ArtistInfoCache {
  _CountingCache(Ref ref) : super(ref);

  int calls = 0;
  final Map<String, Completer<ArtistInfoResult>> pending = {};

  @override
  Future<ArtistInfoResult> get(String artistName) {
    calls++;
    return (pending[artistName] ??= Completer<ArtistInfoResult>()).future;
  }
}

/// 按预置状态码/响应体应答的假 HttpClient（只实现 getUrl + close）
class _FakeHttpClient implements HttpClient {
  _FakeHttpClient(this.statusCode, this.body);

  final int statusCode;
  final String body;
  int calls = 0;

  @override
  Future<HttpClientRequest> getUrl(Uri url) async {
    calls++;
    return _FakeRequest(statusCode, body);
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
  Future<HttpClientResponse> close() async => _FakeResponse(statusCode, body);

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
    return Stream<List<int>>.value(statusCode == 200 ? utf8.encode(body) : <int>[])
        .listen(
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

/// 承载 ArtistSearchTile 的可重建父级（模拟列表滚动/主题变化导致的父级重建）
class _TileHost extends StatefulWidget {
  const _TileHost({super.key});

  @override
  State<_TileHost> createState() => _TileHostState();
}

class _TileHostState extends State<_TileHost> {
  String artistName = '歌手A';

  void touch() => setState(() {});

  void rename(String name) => setState(() => artistName = name);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        body: ArtistSearchTile(
          artist: AudioArtist(name: artistName),
          onTap: () {},
        ),
      ),
    );
  }
}

// ============================
// 工具
// ============================

const _songA = AudioSong(id: 'music_round13_a', title: '第一首');
const _songB = AudioSong(id: 'music_round13_b', title: '第二首');

Widget _miniPlayerApp(
  SynologyPlaybackState initial,
  void Function(_StubPlaybackNotifier) onReady,
) {
  return ProviderScope(
    overrides: [
      synologyAuthProvider.overrideWith((ref) => _FakeAuthNotifier(ref)),
      synologyPlaybackProvider.overrideWith((ref) {
        final notifier = _StubPlaybackNotifier(ref, initial);
        onReady(notifier);
        return notifier;
      }),
    ],
    child: const MaterialApp(home: Scaffold(body: MiniPlayerBar())),
  );
}

IconButton _previousButton(WidgetTester tester) {
  return tester.widget<IconButton>(
    find.widgetWithIcon(IconButton, Icons.skip_previous),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => SharedPreferences.setMockInitialValues({}));

  group('迷你播放栏「上一首」可用性', () {
    testWidgets('随机模式下列表首曲仍可点（previous 是随机跳曲）', (tester) async {
      late _StubPlaybackNotifier notifier;
      await tester.pumpWidget(_miniPlayerApp(
        const SynologyPlaybackState(
          currentSong: _songA,
          queue: [_songA, _songB],
          currentIndex: 0,
          mode: SynologyPlaybackMode.shuffle,
        ),
        (n) => notifier = n,
      ));
      await tester.pump();

      // 修复前：currentIndex == 0 时 onPressed 为 null，随机模式下按钮被误禁用
      expect(_previousButton(tester).onPressed, isNotNull);
      expect(notifier.previousCalls, 0);

      _previousButton(tester).onPressed!();
      expect(notifier.previousCalls, 1);
    });

    testWidgets('列表循环模式仍按有无上一首禁用/启用', (tester) async {
      late _StubPlaybackNotifier notifier;
      await tester.pumpWidget(_miniPlayerApp(
        const SynologyPlaybackState(
          currentSong: _songA,
          queue: [_songA, _songB],
          currentIndex: 0,
          mode: SynologyPlaybackMode.listLoop,
        ),
        (n) => notifier = n,
      ));
      await tester.pump();
      // 列表循环下 previous() 在 idx < 0 时直接 return，禁用是正确的
      expect(_previousButton(tester).onPressed, isNull);
      expect(notifier.previousCalls, 0);
    });
  });

  group('ArtistSearchTile 聚合信息 Future 缓存', () {
    testWidgets('父级重建不再重复调用 get()，换歌手才重取', (tester) async {
      late _CountingCache cache;
      final hostKey = GlobalKey<_TileHostState>();

      await tester.pumpWidget(ProviderScope(
        overrides: [
          artistInfoCacheProvider
              .overrideWith((ref) => cache = _CountingCache(ref)),
        ],
        child: _TileHost(key: hostKey),
      ));
      await tester.pump();

      // 头像 + 条目各取一次（同一 future 由缓存 pending 保证只发一次请求）
      final initialCalls = cache.calls;
      expect(initialCalls, 2);

      cache.pending['歌手A']!.complete(const ArtistInfoResult(bio: '聚合简介正文'));
      await tester.pump();
      await tester.pump();
      expect(find.text('聚合简介正文'), findsOneWidget);

      // 纯重建：修复前 build 里现取 Future，这里会 +1
      hostKey.currentState!.touch();
      await tester.pump();
      expect(cache.calls, initialCalls);
      expect(find.text('聚合简介正文'), findsOneWidget);

      // 换歌手：didUpdateWidget 必须重取，避免复用上一歌手的简介
      hostKey.currentState!.rename('歌手B');
      await tester.pump();
      expect(cache.calls, initialCalls + 2);
      expect(cache.pending.containsKey('歌手B'), isTrue);
    });
  });

  group('同名歌手选择器的失败与无结果区分', () {
    Future<void> pumpPicker(WidgetTester tester, DeezerService service) async {
      await tester.pumpWidget(ProviderScope(
        child: MaterialApp(
          home: Scaffold(
            body: ArtistSearchPicker(
              searchQuery: '周杰伦',
              deezerService: service,
            ),
          ),
        ),
      ));
      await tester.pumpAndSettle();
    }

    testWidgets('Deezer 500 应提示搜索失败，而不是「未找到匹配的歌手」', (tester) async {
      final client = _FakeHttpClient(500, '');
      await pumpPicker(tester, DeezerService(client: client));

      expect(client.calls, 1);
      expect(find.text('搜索失败，请检查网络后重试'), findsOneWidget);
      expect(find.text('未找到匹配的歌手'), findsNothing);
    });

    testWidgets('Deezer 返回空数据仍提示「未找到匹配的歌手」', (tester) async {
      await pumpPicker(
        tester,
        DeezerService(client: _FakeHttpClient(200, '{"data":[]}')),
      );

      expect(find.text('未找到匹配的歌手'), findsOneWidget);
      expect(find.text('搜索失败，请检查网络后重试'), findsNothing);
    });
  });

  group('DeezerService.searchArtists 异常传递', () {
    test('非 200 上抛，不把失败伪装成空结果', () async {
      final service = DeezerService(client: _FakeHttpClient(503, ''));
      await expectLater(
        service.searchArtists('周杰伦'),
        throwsA(isA<HttpException>()),
      );
    });

    test('200 但无数据返回空列表（明确无记录）', () async {
      final service =
          DeezerService(client: _FakeHttpClient(200, '{"data":[]}'));
      expect(await service.searchArtists('周杰伦'), isEmpty);
    });
  });
}