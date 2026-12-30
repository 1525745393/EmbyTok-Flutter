// 音乐模式根页（MainView）系统返回拦截回归测试
//
// 覆盖 F-1：音乐模式首页此前缺 PopScope，根级返回手势/返回键会直接退出 APP，
// 与视频模式 HomeScaffold（弹退出确认）不对称。现 MainView 补对等拦截：
// - 非首页 Tab 按返回 → 切回首页 Tab，不弹退出框
// - 首页 Tab 按返回 → 弹退出确认（确认后才退出）
//
// 模拟返回范式与 back_navigation_test.dart 一致：先发 platform popRoute，
// 再 fallback maybePop（GoRouter 13.x 根路由 canPop=false 时 popRoute 可能跳过
// maybePop，导致 PopScope 回调不触发）。

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:embytok_flutter/app.dart';
import 'package:embytok_flutter/models/models.dart';
import 'package:embytok_flutter/providers/auth_provider.dart';
import 'package:embytok_flutter/providers/service_mode_provider.dart';
import 'package:embytok_flutter/providers/synology_auth_provider.dart';
import 'package:embytok_flutter/providers/synology_music_provider.dart';
import 'package:embytok_flutter/providers/synology_playback_provider.dart';
import 'package:embytok_flutter/views/main_view.dart';
import 'package:embytok_flutter/views/home_scaffold.dart';

class _FakeAuthNotifier extends AuthNotifier {
  _FakeAuthNotifier(super.ref, AuthState initialState) {
    state = initialState;
  }
}

class _FakeSynoAuthNotifier extends SynologyAuthNotifier {
  _FakeSynoAuthNotifier(super.ref) : super() {
    state = const SynologyAuthState(
      isLoggedIn: true,
      serverUrl: 'http://192.168.1.6:5000',
      account: 'tester',
      sid: 'mock-sid',
    );
  }
}

class _FakeMusicNotifier extends SynologyMusicNotifier {
  _FakeMusicNotifier(super.ref) : super();
}

class _FakePlaybackNotifier extends SynologyPlaybackNotifier {
  _FakePlaybackNotifier(super.ref) : super() {
    const song = AudioSong(
      id: 'music_1',
      title: '测试歌曲标题',
      tag: AudioSongTag(artist: '测试歌手'),
    );
    state = const SynologyPlaybackState(
      currentSong: song,
      queue: [song],
      currentIndex: 0,
      isPlaying: true,
      isLoading: false,
      position: Duration(seconds: 65),
      duration: Duration(minutes: 4, seconds: 20),
      coverUrl: null,
    );
  }
}

Widget _musicApp() {
  return ProviderScope(
    overrides: [
      authProvider.overrideWith(
        (ref) => _FakeAuthNotifier(
          ref,
          const AuthState(
            isAuthenticated: true,
            user: User(
              id: 'test-user',
              name: 'test',
              accessToken: 'test-token',
            ),
            embyServerUrl: 'http://emby.example.com',
            token: 'test-token',
          ),
        ),
      ),
      synologyAuthProvider.overrideWith((ref) => _FakeSynoAuthNotifier(ref)),
      synologyMusicProvider.overrideWith((ref) => _FakeMusicNotifier(ref)),
      synologyPlaybackProvider
          .overrideWith((ref) => _FakePlaybackNotifier(ref)),
    ],
    child: const EmbyTokApp(),
  );
}

Future<void> _simulateSystemBack(WidgetTester tester) async {
  await tester.binding.defaultBinaryMessenger.handlePlatformMessage(
    'flutter/platform',
    SystemChannels.platform.codec.encodeMethodCall(
      const MethodCall('popRoute'),
    ),
    (ByteData? data) {},
  );
  await tester.pump();
  final homeElement = find.byType(MainView).evaluate();
  if (homeElement.isNotEmpty) {
    await Navigator.of(homeElement.first).maybePop();
  }
  await tester.pumpAndSettle();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('音乐模式根页返回拦截', () {
    setUp(() {
      SharedPreferences.setMockInitialValues({});
    });

    testWidgets('首页按返回应弹退出确认，不直接退出', (tester) async {
      await tester.pumpWidget(_musicApp());
      await tester.pumpAndSettle();

      final container = ProviderScope.containerOf(
        tester.element(find.byType(HomeScaffold)),
      );
      await container
          .read(serviceModeProvider.notifier)
          .setMode(AppServiceMode.music);
      await tester.pumpAndSettle();

      expect(find.byType(MainView), findsOneWidget);

      await _simulateSystemBack(tester);

      // 关键断言：必须弹出退出确认框，而不是直接退出 APP
      expect(find.text('退出应用？'), findsOneWidget);
      expect(find.text('确定要退出吗？'), findsOneWidget);

      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 30));
      await tester.pump(const Duration(seconds: 30));
    });

    testWidgets('非首页 Tab 按返回先切回首页，不弹退出框', (tester) async {
      await tester.pumpWidget(_musicApp());
      await tester.pumpAndSettle();

      final container = ProviderScope.containerOf(
        tester.element(find.byType(HomeScaffold)),
      );
      await container
          .read(serviceModeProvider.notifier)
          .setMode(AppServiceMode.music);
      await tester.pumpAndSettle();

      // 切到「音乐库」Tab（底部导航第二项）
      await tester.tap(
        find.descendant(
          of: find.byType(NavigationBar),
          matching: find.byIcon(Icons.library_music_outlined),
        ),
      );
      await tester.pumpAndSettle();

      await _simulateSystemBack(tester);

      // 返回后仍在 MainView，且未弹退出确认框
      expect(find.byType(MainView), findsOneWidget);
      expect(find.text('退出应用？'), findsNothing);

      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 30));
      await tester.pump(const Duration(seconds: 30));
    });
  });
}
