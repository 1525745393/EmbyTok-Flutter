// 群晖会话多槽隔离测试（#170 批次 A1：内存多槽化）
//
// 固定视频侧对称模型的多会话隔离行为：
// - 登录第二台/第二账号不覆盖第一台内存会话，在线槽并存
// - switchTo 切回已在线槽，对外 state 与 API 单例回填目标槽 sid/url/account
// - logoutSession 仅移除目标槽，其他在线槽保留
// - 持久化旧单槽过渡契约不回退（login/restore 仍写旧单槽 key）

import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:embytok_flutter/providers/auth_provider.dart'
    show secureStorageProvider;
import 'package:embytok_flutter/providers/server_registry_provider.dart'
    show kStorageKeyServerRegistry;
import 'package:embytok_flutter/providers/syno_accounts_provider.dart';
import 'package:embytok_flutter/providers/synology_auth_provider.dart';
import 'package:embytok_flutter/services/synology_audio_api.dart';

import '../mocks/mock_secure_storage.dart';

String _normUrl(String u) => u.trim().replaceAll(RegExp(r'/+$'), '');
String _slotKey(String url, String account) => '${_normUrl(url)}::$account';
String _prefKey(String key) => 'syno_session_$key';
String _sidKey(String key) => 'syno_sid_secure_$key';

/// fake API：login 按账号返回不同 sid 与 did；记录最近一次 restoreSession 回填。
class _FakeSynoApi implements SynologyAudioApi {
  String? serverUrl;
  String? sid;
  String? account;
  String? lastRestoredSid;
  String? lastRestoredUrl;
  String? lastRestoredAccount;
  String? _deviceId;
  String? lastRestoredDeviceId;
  int logoutCount = 0;
  int loginCount = 0;
  bool failNextLogin = false;

  @override
  bool get isLoggedIn => sid != null && sid!.isNotEmpty;

  @override
  String? get deviceId => _deviceId;

  @override
  Future<String> login({
    required String serverUrl,
    required String account,
    required String password,
    String? otpCode,
    String? deviceId,
  }) async {
    if (failNextLogin) {
      failNextLogin = false;
      throw Exception('登录失败');
    }
    this.serverUrl = serverUrl;
    this.account = account;
    sid = 'sid-$account';
    _deviceId = 'did-$account';
    loginCount++;
    return sid!;
  }

  @override
  void restoreSession({
    required String serverUrl,
    required String sid,
    String? account,
    String? deviceId,
  }) {
    lastRestoredUrl = serverUrl;
    lastRestoredSid = sid;
    lastRestoredAccount = account;
    lastRestoredDeviceId = deviceId;
    this.serverUrl = serverUrl;
    this.sid = sid;
    this.account = account;
    _deviceId = deviceId;
  }

  @override
  Future<void> logout() async {
    logoutCount++;
    sid = null;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late MockFlutterSecureStorage mockStorage;
  late _FakeSynoApi fakeApi;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    mockStorage = MockFlutterSecureStorage();
    fakeApi = _FakeSynoApi();
  });

  ProviderContainer buildContainer() => ProviderContainer(overrides: [
        secureStorageProvider.overrideWithValue(mockStorage),
        synologyAudioApiProvider.overrideWithValue(fakeApi),
      ]);

  group('群晖多槽隔离', () {
    test('登录两台/两账号：在线槽并存，state 指向最后登录者', () async {
      final container = buildContainer();
      addTearDown(container.dispose);
      final auth = container.read(synologyAuthProvider.notifier);

      await auth.login(
        serverUrl: 'http://192.168.1.6:5000',
        account: 'admin',
        password: 'pw',
      );
      await auth.login(
        serverUrl: 'http://10.0.0.8:5000',
        account: 'music',
        password: 'pw',
      );

      expect(auth.onlineSessionIds().length, 2);
      expect(auth.isSessionOnline(auth.onlineSessionIds().first), isTrue);
      final state = container.read(synologyAuthProvider);
      expect(state.account, 'music');
      expect(state.sid, 'sid-music');
    });

    test('switchTo 切回已在线槽：state 与 API 单例回填目标会话', () async {
      final container = buildContainer();
      addTearDown(container.dispose);
      final auth = container.read(synologyAuthProvider.notifier);

      await auth.login(
        serverUrl: 'http://192.168.1.6:5000',
        account: 'admin',
        password: 'pw',
      );
      await auth.login(
        serverUrl: 'http://10.0.0.8:5000',
        account: 'music',
        password: 'pw',
      );

      final firstKey = auth
          .onlineSessionIds()
          .firstWhere((k) => k.contains('192.168.1.6') || k.contains('admin'));
      auth.switchTo(firstKey);

      final state = container.read(synologyAuthProvider);
      expect(state.account, 'admin');
      expect(state.sid, 'sid-admin');
      expect(fakeApi.lastRestoredUrl, 'http://192.168.1.6:5000');
      expect(fakeApi.lastRestoredSid, 'sid-admin');
      expect(fakeApi.lastRestoredAccount, 'admin');
    });

    test('logoutSession 仅移除目标槽，其他在线槽保留', () async {
      final container = buildContainer();
      addTearDown(container.dispose);
      final auth = container.read(synologyAuthProvider.notifier);

      await auth.login(
        serverUrl: 'http://192.168.1.6:5000',
        account: 'admin',
        password: 'pw',
      );
      await auth.login(
        serverUrl: 'http://10.0.0.8:5000',
        account: 'music',
        password: 'pw',
      );
      final keys = auth.onlineSessionIds();
      final adminKey = keys
          .firstWhere((k) => k.contains('admin') || k.contains('192.168.1.6'));

      await auth.logoutSession(adminKey);

      expect(auth.onlineSessionIds().length, 1);
      expect(auth.isSessionOnline(adminKey), isFalse);
      // 当前激活槽（music）不受连带影响，仍处于登录态。
      expect(container.read(synologyAuthProvider).isLoggedIn, isTrue);
      expect(container.read(synologyAuthProvider).account, 'music');
    });

    test('restoreSession 落槽并按槽持久化', () async {
      final container = buildContainer();
      addTearDown(container.dispose);
      final auth = container.read(synologyAuthProvider.notifier);

      await auth.restoreSession(
        serverUrl: 'http://10.0.0.6:5000',
        account: 'guest',
        sid: 'sid-restored',
      );

      expect(auth.onlineSessionIds().length, 1);
      final prefs = await SharedPreferences.getInstance();
      final key = _slotKey('http://10.0.0.6:5000', 'guest');
      expect(prefs.containsKey(_prefKey(key)), isTrue);
      expect(await mockStorage.read(key: _sidKey(key)), 'sid-restored');
    });

    test('登录失败不覆盖已有在线槽', () async {
      final container = buildContainer();
      addTearDown(container.dispose);
      final auth = container.read(synologyAuthProvider.notifier);

      await auth.login(
        serverUrl: 'http://192.168.1.6:5000',
        account: 'admin',
        password: 'pw',
      );
      fakeApi.failNextLogin = true;

      await expectLater(
        () => auth.login(
          serverUrl: 'http://10.0.0.8:5000',
          account: 'music',
          password: 'bad',
        ),
        throwsA(isA<Exception>()),
      );

      expect(auth.onlineSessionIds().length, 1);
      expect(container.read(synologyAuthProvider).account, 'admin');
    });

    test('login 传 serverId：槽键落条目 id，按 id 命中在线', () async {
      final container = buildContainer();
      addTearDown(container.dispose);
      final auth = container.read(synologyAuthProvider.notifier);

      await auth.login(
        serverUrl: 'http://nas.local:5000',
        account: 'admin',
        password: 'pw',
        serverId: 'srv-x',
      );

      expect(auth.isSessionOnline('srv-x'), isTrue);
      expect(auth.onlineSessionIds(), ['srv-x']);
    });

    test('rekeySession：url 临时槽重挂 id 槽，旧桶删、新桶写', () async {
      final container = buildContainer();
      addTearDown(container.dispose);
      final auth = container.read(synologyAuthProvider.notifier);

      await auth.login(
        serverUrl: 'http://nas.local:5000',
        account: 'admin',
        password: 'pw',
      );
      final oldKey = auth.onlineSessionIds().single;

      await auth.rekeySession(oldKey, 'srv-x');

      expect(auth.isSessionOnline('srv-x'), isTrue);
      expect(auth.isSessionOnline(oldKey), isFalse);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.containsKey('syno_session_$oldKey'), isFalse);
      expect(prefs.containsKey('syno_session_srv-x'), isTrue);
      final rekeyedMap = json.decode(prefs.getString('syno_session_srv-x')!)
          as Map<String, dynamic>;
      expect(rekeyedMap['device_id'], 'did-admin',
          reason: 'rekey 迁移应随槽携带 deviceId');
    });

    test('renewSession 续期沿用当前槽键，不退化出 url 副本槽', () async {
      final container = buildContainer();
      addTearDown(container.dispose);
      final auth = container.read(synologyAuthProvider.notifier);

      await auth.login(
        serverUrl: 'http://nas.local:5000',
        account: 'admin',
        password: 'pw',
        serverId: 'srv-x',
      );

      final accounts = container.read(synoAccountsProvider.notifier);
      final account = await accounts.addAccount(
        serverUrl: 'http://nas.local:5000',
        username: 'admin',
        password: 'pw',
      );
      await accounts.setCurrent(account.accountId);

      final renewed = await auth.renewSession();

      expect(renewed, isTrue);
      expect(auth.onlineSessionIds(), ['srv-x'],
          reason: '续期不应把 id 槽退化成 url::account 副本');
      expect(auth.activeSessionId, 'srv-x');
    });

    test('按服务器地址 + 账号匹配在线槽：命中返回槽键，不符返回 null', () async {
      final container = buildContainer();
      addTearDown(container.dispose);
      final auth = container.read(synologyAuthProvider.notifier);

      await auth.login(
        serverUrl: 'http://192.168.1.6:5000/',
        account: 'admin',
        password: 'pw',
        serverId: 'srv-a',
      );

      expect(
        auth.findOnlineSession(
            serverUrl: 'http://192.168.1.6:5000', account: 'admin'),
        'srv-a',
        reason: '尾斜杠归一化后应匹配到在线槽',
      );
      expect(
        auth.findOnlineSession(
            serverUrl: 'http://192.168.1.6:5000', account: 'other'),
        isNull,
        reason: '账号不符不应命中',
      );
      expect(
        auth.findOnlineSession(
            serverUrl: 'http://192.168.1.9:5000', account: 'admin'),
        isNull,
        reason: '地址不符不应命中',
      );
    });

    test('findOnlineSession 跨协议（http/https）同 host+port 命中在线槽',
        () async {
      final container = buildContainer();
      addTearDown(container.dispose);
      final auth = container.read(synologyAuthProvider.notifier);

      await auth.login(
        serverUrl: 'http://192.168.1.6:5000/',
        account: 'admin',
        password: 'pw',
        serverId: 'srv-a',
      );

      expect(
        auth.findOnlineSession(
            serverUrl: 'https://192.168.1.6:5000', account: 'admin'),
        'srv-a',
        reason: '协议差异不影响 host+port 端点匹配，不应误走二次密码重登',
      );
    });

    test('deviceId 随槽归属：两槽 did 互不串，switchTo 回填目标槽 did', () async {
      final container = buildContainer();
      addTearDown(container.dispose);
      final auth = container.read(synologyAuthProvider.notifier);

      await auth.login(
        serverUrl: 'http://192.168.1.6:5000',
        account: 'admin',
        password: 'pw',
      );
      await auth.login(
        serverUrl: 'http://10.0.0.8:5000',
        account: 'music',
        password: 'pw',
      );

      // 当前激活槽为 music，API 单例 deviceId 跟随当前槽。
      expect(fakeApi.deviceId, 'did-music');

      final adminKey = auth
          .onlineSessionIds()
          .firstWhere((k) => k.contains('admin') || k.contains('192.168.1.6'));
      auth.switchTo(adminKey);
      expect(fakeApi.lastRestoredDeviceId, 'did-admin');
      expect(fakeApi.deviceId, 'did-admin');

      final musicKey = auth
          .onlineSessionIds()
          .firstWhere((k) => k.contains('music') || k.contains('10.0.0.8'));
      auth.switchTo(musicKey);
      expect(fakeApi.lastRestoredDeviceId, 'did-music');
      expect(fakeApi.deviceId, 'did-music');
    });

    test('登出一槽不影响另一槽 deviceId 归属', () async {
      final container = buildContainer();
      addTearDown(container.dispose);
      final auth = container.read(synologyAuthProvider.notifier);

      await auth.login(
        serverUrl: 'http://192.168.1.6:5000',
        account: 'admin',
        password: 'pw',
      );
      await auth.login(
        serverUrl: 'http://10.0.0.8:5000',
        account: 'music',
        password: 'pw',
      );
      final adminKey = auth
          .onlineSessionIds()
          .firstWhere((k) => k.contains('admin') || k.contains('192.168.1.6'));

      await auth.logoutSession(adminKey);

      // 剩余 music 槽仍是当前激活槽，deviceId 保持 did-music 不被连带清空。
      expect(fakeApi.deviceId, 'did-music');
    });

    test('登出当前槽后，剩余在线槽自动提升为当前并回填 API', () async {
      final container = buildContainer();
      addTearDown(container.dispose);
      final auth = container.read(synologyAuthProvider.notifier);

      await auth.login(
        serverUrl: 'http://192.168.1.6:5000',
        account: 'admin',
        password: 'pw',
      );
      await auth.login(
        serverUrl: 'http://10.0.0.8:5000',
        account: 'music',
        password: 'pw',
      );
      final musicKey = auth.onlineSessionIds().firstWhere(
          (k) => k.contains('music') || k.contains('10.0.0.8'));

      await auth.logoutSession(musicKey);

      expect(auth.onlineSessionIds().length, 1);
      final state = container.read(synologyAuthProvider);
      expect(state.isLoggedIn, isTrue,
          reason: '剩余在线槽存在时不应对外误报全退');
      expect(state.account, 'admin');
      expect(auth.activeSessionId, isNotNull);
      expect(fakeApi.lastRestoredAccount, 'admin',
          reason: '提升剩余槽应回填 API 单例');
    });

    test('续期跳过：当前槽与凭据 current 账号/端点不一致时不覆盖目标槽',
        () async {
      final container = buildContainer();
      addTearDown(container.dispose);
      final auth = container.read(synologyAuthProvider.notifier);

      await auth.login(
        serverUrl: 'http://192.168.1.6:5000',
        account: 'admin',
        password: 'pw',
      );
      await auth.login(
        serverUrl: 'http://10.0.0.8:5000',
        account: 'music',
        password: 'pw',
      );

      final accounts = container.read(synoAccountsProvider.notifier);
      final accAdmin = await accounts.addAccount(
          serverUrl: 'http://192.168.1.6:5000', username: 'admin', password: 'pw');
      await accounts.addAccount(
          serverUrl: 'http://10.0.0.8:5000', username: 'music', password: 'pw');
      await accounts.setCurrent(accAdmin.accountId);

      // 当前槽切到 music（B 台），与凭据 current（A 台 admin）错位。
      final musicKey = auth.onlineSessionIds().firstWhere(
          (k) => k.contains('music') || k.contains('10.0.0.8'));
      auth.switchTo(musicKey);

      final loginBefore = fakeApi.loginCount;
      final renewed = await auth.renewSession();

      expect(renewed, isFalse);
      expect(fakeApi.loginCount, loginBefore,
          reason: '槽与 current 错位时不应调用登录覆盖目标槽');
    });
  });

  group('群晖分桶持久化（A2）', () {
    test('login 写入分桶：prefs 元信息桶 + secure sid 桶', () async {
      final container = buildContainer();
      addTearDown(container.dispose);
      final auth = container.read(synologyAuthProvider.notifier);

      await auth.login(
        serverUrl: 'http://192.168.1.6:5000',
        account: 'admin',
        password: 'pw',
      );

      final prefs = await SharedPreferences.getInstance();
      final key = _slotKey('http://192.168.1.6:5000', 'admin');
      expect(prefs.containsKey(_prefKey(key)), isTrue);
      final map =
          json.decode(prefs.getString(_prefKey(key))!) as Map<String, dynamic>;
      expect(map['server_url'], 'http://192.168.1.6:5000');
      expect(map['account'], 'admin');
      expect(await mockStorage.read(key: _sidKey(key)), 'sid-admin');
    });

    test('预置两分桶：启动恢复为两个在线槽', () async {
      final k1 = _slotKey('http://192.168.1.6:5000', 'admin');
      final k2 = _slotKey('http://10.0.0.8:5000', 'music');
      SharedPreferences.setMockInitialValues({
        _prefKey(k1): json.encode({
          'server_url': 'http://192.168.1.6:5000',
          'account': 'admin',
        }),
        _prefKey(k2): json.encode({
          'server_url': 'http://10.0.0.8:5000',
          'account': 'music',
        }),
      });
      mockStorage.setValue(_sidKey(k1), 'sid-a');
      mockStorage.setValue(_sidKey(k2), 'sid-m');

      final container = buildContainer();
      addTearDown(container.dispose);
      await container.read(synologyAuthProvider.notifier).reloadSid();

      final auth = container.read(synologyAuthProvider.notifier);
      expect(auth.onlineSessionIds().length, 2);
      expect(auth.isSessionOnline(k1), isTrue);
      expect(auth.isSessionOnline(k2), isTrue);
    });

    test('凭据账号未匹配时兜底按注册表最近使用选槽', () async {
      final k1 = _slotKey('http://192.168.1.6:5000', 'admin');
      final k2 = _slotKey('http://10.0.0.8:5000', 'music');
      SharedPreferences.setMockInitialValues({
        _prefKey(k1): json.encode({
          'server_url': 'http://192.168.1.6:5000',
          'account': 'admin',
        }),
        _prefKey(k2): json.encode({
          'server_url': 'http://10.0.0.8:5000',
          'account': 'music',
        }),
        kStorageKeyServerRegistry: json.encode([
          {
            'id': k1,
            'url': 'http://192.168.1.6:5000',
            'username': 'admin',
            'lastUsed': '2026-01-01T00:00:00.000',
          },
          {
            'id': k2,
            'url': 'http://10.0.0.8:5000',
            'username': 'music',
            'lastUsed': '2026-03-01T00:00:00.000',
          },
        ]),
      });
      mockStorage.setValue(_sidKey(k1), 'sid-a');
      mockStorage.setValue(_sidKey(k2), 'sid-m');

      final container = buildContainer();
      addTearDown(container.dispose);
      await container.read(synologyAuthProvider.notifier).reloadSid();

      final auth = container.read(synologyAuthProvider.notifier);
      expect(auth.onlineSessionIds(), containsAll([k1, k2]));
      expect(auth.activeSessionId, k2, reason: '凭据未匹配时应选注册表最近使用的槽');
      expect(container.read(synologyAuthProvider).account, 'music');
    });

    test('logoutSession 删除目标分桶，其他分桶保留', () async {
      final container = buildContainer();
      addTearDown(container.dispose);
      final auth = container.read(synologyAuthProvider.notifier);

      await auth.login(
        serverUrl: 'http://192.168.1.6:5000',
        account: 'admin',
        password: 'pw',
      );
      await auth.login(
        serverUrl: 'http://10.0.0.8:5000',
        account: 'music',
        password: 'pw',
      );

      final prefs = await SharedPreferences.getInstance();
      final k1 = _slotKey('http://192.168.1.6:5000', 'admin');
      final k2 = _slotKey('http://10.0.0.8:5000', 'music');
      await auth.logoutSession(k1);

      expect(prefs.containsKey(_prefKey(k1)), isFalse);
      expect(await mockStorage.read(key: _sidKey(k1)), isNull);
      expect(prefs.containsKey(_prefKey(k2)), isTrue);
      expect(await mockStorage.read(key: _sidKey(k2)), 'sid-music');
    });

    test('全局 logout 防重入：并发触发只登出一次', () async {
      final container = buildContainer();
      addTearDown(container.dispose);
      final auth = container.read(synologyAuthProvider.notifier);

      await auth.login(
        serverUrl: 'http://nas.test:5000',
        account: 'admin',
        password: 'pw',
      );

      // 并发重复触发：第一次置位防重入标志，第二次直接返回，不重复调 API 登出
      await Future.wait([auth.logout(), auth.logout()]);

      expect(fakeApi.logoutCount, 1, reason: '并发重复 logout 只应调一次 API 登出');
      expect(container.read(synologyAuthProvider).isLoggedIn, isFalse);
    });

    test('clearInvalidSession 提升剩余槽后，凭据 current 对齐到新当前槽', () async {
      final container = buildContainer();
      addTearDown(container.dispose);
      final auth = container.read(synologyAuthProvider.notifier);
      // 先等构造期异步 `_load()` 落定，避免回填空 prefs 覆盖后续写入的 state。
      container.read(synoAccountsProvider);
      await Future.delayed(const Duration(milliseconds: 10));
      final accounts = container.read(synoAccountsProvider.notifier);

      final accountA = await accounts.addAccount(
        serverUrl: 'http://192.168.1.6:5000',
        username: 'admin',
        password: 'pw',
      );
      final accountB = await accounts.addAccount(
        serverUrl: 'http://10.0.0.8:5000',
        username: 'music',
        password: 'pw',
      );

      await auth.login(
        serverUrl: 'http://192.168.1.6:5000',
        account: 'admin',
        password: 'pw',
      );
      await auth.login(
        serverUrl: 'http://10.0.0.8:5000',
        account: 'music',
        password: 'pw',
      );

      // 当前槽切到 A，凭据 current 指向 A
      final aKey = auth
          .onlineSessionIds()
          .firstWhere((k) => k.contains('admin'));
      auth.switchTo(aKey);
      await accounts.setCurrent(accountA.accountId);
      expect(container.read(synoAccountsProvider).current?.accountId,
          accountA.accountId);

      // 清当前槽 A，提升剩余槽 B；凭据 current 应对齐到 B，不悬空指向 A
      await auth.clearInvalidSession();

      expect(container.read(synologyAuthProvider).account, 'music');
      expect(container.read(synoAccountsProvider).current?.accountId,
          accountB.accountId,
          reason: '提升剩余槽后凭据 current 应对齐到新当前槽');
    });

    test('device_id 随桶持久化：写入桶 JSON，恢复后回填 API 槽 did', () async {
      final container = buildContainer();
      addTearDown(container.dispose);
      final auth = container.read(synologyAuthProvider.notifier);

      await auth.login(
        serverUrl: 'http://192.168.1.6:5000',
        account: 'admin',
        password: 'pw',
      );

      final prefs = await SharedPreferences.getInstance();
      final key = _slotKey('http://192.168.1.6:5000', 'admin');
      final map =
          json.decode(prefs.getString(_prefKey(key))!) as Map<String, dynamic>;
      expect(map['device_id'], 'did-admin');

      // 新容器从分桶恢复：当前槽 API 回填持久化的 device_id。
      final container2 = buildContainer();
      addTearDown(container2.dispose);
      await container2.read(synologyAuthProvider.notifier).reloadSid();
      expect(fakeApi.lastRestoredDeviceId, 'did-admin');
      expect(fakeApi.deviceId, 'did-admin');
    });

    test('恢复选槽：同用户名不同端点按端点匹配，不挂错台', () async {
      const urlA = 'http://192.168.1.6:5000';
      const urlB = 'http://10.0.0.9:5000';
      final kA = _slotKey(urlA, 'admin');
      final kB = _slotKey(urlB, 'admin');
      SharedPreferences.setMockInitialValues({
        _prefKey(kA): json.encode({'server_url': urlA, 'account': 'admin'}),
        _prefKey(kB): json.encode({'server_url': urlB, 'account': 'admin'}),
      });
      mockStorage.setValue(_sidKey(kA), 'sid-a');
      mockStorage.setValue(_sidKey(kB), 'sid-b');

      final container = buildContainer();
      addTearDown(container.dispose);
      final accounts = container.read(synoAccountsProvider.notifier);
      final account = await accounts.addAccount(
          serverUrl: urlA, username: 'admin', password: 'pw');
      await accounts.setCurrent(account.accountId);

      await container.read(synologyAuthProvider.notifier).reloadSid();
      final auth = container.read(synologyAuthProvider.notifier);
      expect(auth.activeSessionId, kA,
          reason: 'current 端点与 A 一致，应挂 A 槽而非同用户名的 B 槽');
      expect(container.read(synologyAuthProvider).serverUrl, urlA);
    });
  });
}
