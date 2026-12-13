/// 音乐库第十二轮回归测试
///
/// 背景（本轮只读排查发现）：
/// 1. 首页冷启动不预拉歌曲（首屏懒加载只拉 albums/playlists + 首页聚合），
///    点快捷入口「Random100」时歌曲池为空，原实现直接提示「暂无可播放的歌曲」，
///    库里有上万首却播不了。修复为池子为空时先补拉歌曲首屏再抽样。
/// 2. 首页下拉刷新只刷 `loadHomeData`，而「我的歌单」「精选专辑」来自
///    playlists/albums；NAS 上新增的歌单/专辑下拉后依然不出现。
///    修复为三个来源一并刷新。
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:embytok_flutter/models/audio_models.dart';
import 'package:embytok_flutter/providers/providers.dart';
import 'package:embytok_flutter/views/synology_music_view.dart';

class _FakeAuthNotifier extends SynologyAuthNotifier {
  _FakeAuthNotifier(super.ref) : super() {
    state = const SynologyAuthState(
      isLoggedIn: true,
      serverUrl: 'http://192.168.1.6:5000',
      account: 'round12',
      sid: 'mock-sid',
    );
  }
}

/// 记录 loadTab 调用（tab + force），并可模拟「歌曲首屏加载」后填充歌曲池。
class _RecordingMusicNotifier extends SynologyMusicNotifier {
  _RecordingMusicNotifier(super.ref) : super();

  final List<(SynologyMusicTab, bool)> loadTabCalls = [];
  int loadHomeCalls = 0;

  /// 是否在 loadTab(songs) 时填充歌曲池（模拟真实接口返回首屏歌曲）
  bool fillSongsOnLoad = false;

  @override
  Future<void> loadTab(SynologyMusicTab tab, {bool force = false}) async {
    loadTabCalls.add((tab, force));
    if (tab == SynologyMusicTab.songs && fillSongsOnLoad) {
      state = state.copyWith(
        songs: List.generate(
          120,
          (i) => AudioSong(id: 'song_$i', title: '歌曲$i'),
        ),
      );
    }
  }

  @override
  Future<void> loadHomeData({bool force = false}) async {
    loadHomeCalls++;
  }
}

class _RecordingPlaybackNotifier extends SynologyPlaybackNotifier {
  _RecordingPlaybackNotifier(super.ref) : super();

  final List<List<AudioSong>> playedQueues = [];

  @override
  Future<void> playQueue(List<AudioSong> queue, int index) async {
    playedQueues.add(List.of(queue));
  }
}

class _Harness {
  late _RecordingMusicNotifier music;
  late _RecordingPlaybackNotifier playback;

  Widget build({SynologyMusicTab initialTab = SynologyMusicTab.home}) {
    return ProviderScope(
      overrides: [
        synologyAuthProvider.overrideWith((ref) => _FakeAuthNotifier(ref)),
        synologyMusicProvider
            .overrideWith((ref) => music = _RecordingMusicNotifier(ref)),
        synologyPlaybackProvider
            .overrideWith((ref) => playback = _RecordingPlaybackNotifier(ref)),
      ],
      child: MaterialApp(home: SynologyMusicView(initialTab: initialTab)),
    );
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('Random100：歌曲池为空时先补拉歌曲首屏，再入队 100 首', (tester) async {
    final harness = _Harness();
    await tester.pumpWidget(harness.build());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    harness.music.fillSongsOnLoad = true;
    harness.music.loadTabCalls.clear();

    await tester.tap(find.text('Random100'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(
      harness.music.loadTabCalls.any((c) => c.$1 == SynologyMusicTab.songs),
      isTrue,
      reason: '歌曲池为空时应补拉歌曲首屏',
    );
    expect(harness.playback.playedQueues, hasLength(1));
    expect(harness.playback.playedQueues.single, hasLength(100));
    expect(find.text('暂无可播放的歌曲'), findsNothing);
  });

  testWidgets('Random100：补拉后仍为空才提示暂无歌曲', (tester) async {
    final harness = _Harness();
    await tester.pumpWidget(harness.build());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    harness.music.fillSongsOnLoad = false;
    await tester.tap(find.text('Random100'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(harness.playback.playedQueues, isEmpty);
    expect(find.text('暂无可播放的歌曲'), findsOneWidget);
  });

  testWidgets('首页下拉刷新：同时刷新首页聚合 + 专辑 + 歌单', (tester) async {
    final harness = _Harness();
    await tester.pumpWidget(harness.build());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    harness.music.loadTabCalls.clear();
    final indicator = tester.widget<RefreshIndicator>(
      find.byType(RefreshIndicator),
    );
    await indicator.onRefresh();
    await tester.pump();

    expect(harness.music.loadHomeCalls, 1, reason: '首页聚合数据必须刷新');
    final forcedTabs = harness.music.loadTabCalls
        .where((c) => c.$2)
        .map((c) => c.$1)
        .toSet();
    expect(
      forcedTabs,
      containsAll([SynologyMusicTab.albums, SynologyMusicTab.playlists]),
      reason: '精选专辑/我的歌单的数据源必须一起刷新',
    );
  });
}