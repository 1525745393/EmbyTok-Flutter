// #175 账号切换 sheet 群晖在线槽直切回归测试
//
// 固定行为：目标账号已有在线会话槽时，sheet 切换应直接 switchTo 命中槽，
// 不再读密码 / 调 login（免二次凭据与 OTP）；未在线才走密码登录路径。
//
// 覆盖「命中在线槽」分支：断言未触发 API 登录、当前槽切到目标槽、音乐库重载。

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:embytok_flutter/providers/auth_provider.dart'
    show secureStorageProvider;
import 'package:embytok_flutter/providers/server_registry_provider.dart';
import 'package:embytok_flutter/providers/service_mode_provider.dart';
import 'package:embytok_flutter/providers/syno_accounts_provider.dart';
import 'package:embytok_flutter/providers/synology_auth_provider.dart';
import 'package:embytok_flutter/providers/synology_music_provider.dart';
import 'package:embytok_flutter/providers/synology_playback_provider.dart';
import 'package:embytok_flutter/services/synology_audio_api.dart'
    show SynologyAudioApi;
import 'package:embytok_flutter/views/account_switch_sheet.dart';

import '../mocks/mock_secure_storage.dart';

/// fake API：记录 login 调用次数；restoreSession 仅回填字段，不触网。
class _FakeSynoApi implements SynologyAudioApi {
  int loginCalls = 0;
  String? lastRestoredUrl;
  String? lastRestoredAccount;

  @override
  bool get isLoggedIn => true;

  @override
  Future<String> login({
    required String serverUrl,
    required String account,
    required String password,
    String? otpCode,
    String? deviceId,
  }) async {
    loginCalls++;
    return 'sid-$account';
  }

  @override
  void restoreSession({
    required String serverUrl,
    required String sid,
    String? account,
    String? deviceId,
  }) {
    lastRestoredUrl = serverUrl;
    lastRestoredAccount = account;
  }

  @override
  Future<void> logout() async {}

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

/// 计数假音乐库 Notifier：记录 loadHomeData 调用，不触发网络。
class _CountingMusicNotifier extends SynologyMusicNotifier {
  _CountingMusicNotifier(super.ref);

  int loadHomeCalls = 0;

  @override
  Future<void> loadHomeData({bool force = false}) async {
    loadHomeCalls++;
  }
}

/// 假播放 Notifier：stop 不触碰平台音频会话。
class _NoopPlaybackNotifier extends SynologyPlaybackNotifier {
  _NoopPlaybackNotifier(super.ref);

  @override
  Future<void> stop() async {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('命中在线槽：直切 switchTo，不调 login，重载音乐库', (tester) async {
    SharedPreferences.setMockInitialValues({});

    final fakeApi = _FakeSynoApi();
    late SynologyAuthNotifier auth;
    late _CountingMusicNotifier music;
    late WidgetRef capturedRef;

    await tester.pumpWidget(ProviderScope(
      overrides: [
        secureStorageProvider.overrideWithValue(MockFlutterSecureStorage()),
        synologyAudioApiProvider.overrideWithValue(fakeApi),
        synologyAuthProvider.overrideWith((ref) {
          auth = SynologyAuthNotifier(ref);
          return auth;
        }),
        synologyMusicProvider.overrideWith((ref) {
          music = _CountingMusicNotifier(ref);
          return music;
        }),
        synologyPlaybackProvider
            .overrideWith((ref) => _NoopPlaybackNotifier(ref)),
      ],
      child: MaterialApp(
        theme: ThemeData(splashFactory: InkRipple.splashFactory),
        home: Scaffold(
          body: Consumer(
            builder: (context, ref, _) {
              capturedRef = ref;
              return ElevatedButton(
                onPressed: () => showAccountSwitchSheet(context, ref),
                child: const Text('open'),
              );
            },
          ),
        ),
      ),
    ));
    await tester.pumpAndSettle();

    // 先触发 auth 初始化（override 闭包惰性执行），再预置 a2 在线槽。
    capturedRef.read(synologyAuthProvider);
    await tester.pump(const Duration(milliseconds: 10));

    final accounts = capturedRef.read(synoAccountsProvider.notifier);
    final a1 = await accounts.addAccount(
        serverUrl: 'http://nas1.test:5000', username: 'alice', password: 'p1');
    final a2 = await accounts.addAccount(
        serverUrl: 'http://nas2.test:5000', username: 'bob', password: 'p2');
    await accounts.setCurrent(a1.accountId);

    // 注册表预置 a2 对应条目（固定初始时间，便于断言在线直切刷新 lastUsed）。
    final registry = capturedRef.read(serverRegistryProvider.notifier);
    await registry.add(ServerProfile(
      id: 'reg-a2',
      kind: ServerKind.synology,
      name: 'nas2',
      url: a2.serverUrl,
      username: a2.username,
      service: AppServiceMode.music,
      lastUsed: DateTime(2026, 1, 1),
    ));

    // 预置 a2 已有在线会话槽（按注册表 id 入槽）。
    await auth.restoreSession(
      serverUrl: a2.serverUrl,
      account: a2.username,
      sid: 'sid-bob',
      serverId: 'sid-a2',
    );
    expect(fakeApi.loginCalls, 0, reason: '预置槽走 restoreSession，不应触发 login');

    // 打开 sheet → 点非当前账号 bob → 确认切换。
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('bob'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('切换'));
    await tester.pumpAndSettle();

    expect(fakeApi.loginCalls, 0, reason: '命中在线槽应直切，不再读密码 / 二次登录');
    expect(auth.activeSessionId, 'sid-a2', reason: '当前槽应切到 a2 在线槽');
    expect(music.loadHomeCalls, greaterThan(0), reason: '切换后应重载音乐库');
    final regEntry = capturedRef
        .read(serverRegistryProvider)
        .firstWhere((s) => s.id == 'reg-a2');
    expect(regEntry.lastUsed.isAfter(DateTime(2026, 1, 1)), isTrue,
        reason: '在线直切也应刷新注册表 lastUsed，避免重启兜底选槽选中旧台');
    expect(capturedRef.read(activeServerIdProvider), 'reg-a2',
        reason: '在线直切后应同步激活指针到目标条目，与注册表切换编排口径一致');
  });

  testWidgets('未在线：回退保存密码登录，落目标账号槽', (tester) async {
    SharedPreferences.setMockInitialValues({});

    final fakeApi = _FakeSynoApi();
    late SynologyAuthNotifier auth;
    late _CountingMusicNotifier music;
    late WidgetRef capturedRef;

    await tester.pumpWidget(ProviderScope(
      overrides: [
        secureStorageProvider.overrideWithValue(MockFlutterSecureStorage()),
        synologyAudioApiProvider.overrideWithValue(fakeApi),
        synologyAuthProvider.overrideWith((ref) {
          auth = SynologyAuthNotifier(ref);
          return auth;
        }),
        synologyMusicProvider.overrideWith((ref) {
          music = _CountingMusicNotifier(ref);
          return music;
        }),
        synologyPlaybackProvider
            .overrideWith((ref) => _NoopPlaybackNotifier(ref)),
      ],
      child: MaterialApp(
        theme: ThemeData(splashFactory: InkRipple.splashFactory),
        home: Scaffold(
          body: Consumer(
            builder: (context, ref, _) {
              capturedRef = ref;
              return ElevatedButton(
                onPressed: () => showAccountSwitchSheet(context, ref),
                child: const Text('open'),
              );
            },
          ),
        ),
      ),
    ));
    await tester.pumpAndSettle();

    capturedRef.read(synologyAuthProvider);
    await tester.pump(const Duration(milliseconds: 10));

    final accounts = capturedRef.read(synoAccountsProvider.notifier);
    final a1 = await accounts.addAccount(
        serverUrl: 'http://nas1.test:5000', username: 'alice', password: 'p1');
    final a2 = await accounts.addAccount(
        serverUrl: 'http://nas2.test:5000', username: 'bob', password: 'p2');
    await accounts.setCurrent(a1.accountId);

    // 不预置任何在线槽：切 a2 应回退保存密码登录。
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('bob'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('切换'));
    await tester.pumpAndSettle();

    expect(fakeApi.loginCalls, greaterThan(0), reason: '未在线应读保存密码走登录');
    expect(auth.state.account, a2.username, reason: '当前会话应落到目标账号');
    expect(music.loadHomeCalls, greaterThan(0), reason: '切换后应重载音乐库');
    final activeId = capturedRef.read(activeServerIdProvider);
    expect(activeId, isNotNull,
        reason: '密码登录落定条目后应同步激活指针');
    expect(
      capturedRef.read(serverRegistryProvider).any((s) => s.id == activeId),
      isTrue,
      reason: '激活指针应指向落定的注册表条目',
    );
  });

  testWidgets('添加账号：地址/用户名/密码为空时前置拦截，不发起登录', (tester) async {
    SharedPreferences.setMockInitialValues({});

    final fakeApi = _FakeSynoApi();
    late WidgetRef capturedRef;

    await tester.pumpWidget(ProviderScope(
      overrides: [
        secureStorageProvider.overrideWithValue(MockFlutterSecureStorage()),
        synologyAudioApiProvider.overrideWithValue(fakeApi),
        synologyMusicProvider.overrideWith((ref) => _CountingMusicNotifier(ref)),
        synologyPlaybackProvider
            .overrideWith((ref) => _NoopPlaybackNotifier(ref)),
      ],
      child: MaterialApp(
        theme: ThemeData(splashFactory: InkRipple.splashFactory),
        home: Scaffold(
          body: Consumer(
            builder: (context, ref, _) {
              capturedRef = ref;
              return ElevatedButton(
                onPressed: () => showAccountSwitchSheet(context, ref),
                child: const Text('open'),
              );
            },
          ),
        ),
      ),
    ));
    await tester.pumpAndSettle();

    // 打开 sheet → 添加账号 → 空表单直接点「登录并保存」。
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('添加账号'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('登录并保存'));
    await tester.pumpAndSettle();

    expect(fakeApi.loginCalls, 0, reason: '必填项为空不应发起登录请求');
    expect(capturedRef.read(synoAccountsProvider).accounts, isEmpty,
        reason: '拦截后不应新增凭据账号');
  });
}
