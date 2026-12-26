// 服务器注册表测试
//
// 覆盖：
// - CRUD：添加 / 更新 / 删除（含密码清理）
// - 默认服务器唯一性 / 激活状态持久化
// - resolveUrl 网络模式解析（auto 内网优先 / internal / external）
// - 持久化：重启后恢复列表与激活 id
// - 密码与 sid 写入安全存储（不落 SharedPreferences）

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:embytok_flutter/providers/auth_provider.dart'
    show secureStorageProvider;
import 'package:embytok_flutter/providers/server_registry_provider.dart';
import 'package:embytok_flutter/providers/service_mode_provider.dart';

import '../mocks/mock_secure_storage.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late MockFlutterSecureStorage mockStorage;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    mockStorage = MockFlutterSecureStorage();
  });

  ServerProfile profile({
    String id = 'srv_1',
    ServerKind kind = ServerKind.emby,
    String name = '家里的 Emby',
    String url = 'http://192.168.1.10:8096',
    String? internalUrl,
    String? externalUrl,
    String username = 'user',
    NetworkMode networkMode = NetworkMode.auto,
    bool isDefault = false,
    List<String> libraryIds = const <String>[],
    AppServiceMode? service,
  }) {
    return ServerProfile(
      id: id,
      kind: kind,
      name: name,
      url: url,
      internalUrl: internalUrl,
      externalUrl: externalUrl,
      username: username,
      networkMode: networkMode,
      isDefault: isDefault,
      lastUsed: DateTime(2026, 1, 1),
      libraryIds: libraryIds,
      service: service ?? AppServiceMode.video,
    );
  }

  ProviderContainer buildContainer() {
    return ProviderContainer(overrides: [
      secureStorageProvider.overrideWithValue(mockStorage),
    ]);
  }

  group('ServerProfile.resolveUrl', () {
    test('auto：内网地址优先，无内网地址用主地址', () {
      expect(
        profile(internalUrl: 'http://192.168.1.10:5000').resolveUrl(),
        'http://192.168.1.10:5000',
      );
      expect(profile().resolveUrl(), 'http://192.168.1.10:8096');
    });

    test('internal / external 模式取对应地址，缺失回退主地址', () {
      expect(
        profile(
          internalUrl: 'http://10.0.0.5:8096',
          networkMode: NetworkMode.internal,
        ).resolveUrl(),
        'http://10.0.0.5:8096',
      );
      expect(
        profile(
          externalUrl: 'https://emby.example.com',
          networkMode: NetworkMode.external,
        ).resolveUrl(),
        'https://emby.example.com',
      );
      // internal 模式但无内网地址 → 主地址
      expect(profile(networkMode: NetworkMode.internal).resolveUrl(),
          'http://192.168.1.10:8096');
    });

    test('resolveUrl：无协议地址自动补 http://，有协议不重复补', () {
      // 纯 IP（无协议无端口）→ 补 http://
      expect(
        profile(url: '192.168.1.6', networkMode: NetworkMode.internal)
            .resolveUrl(),
        'http://192.168.1.6',
      );
      // IP:端口（无协议）→ 补 http://
      expect(
        profile(internalUrl: '192.168.1.6:5000').resolveUrl(),
        'http://192.168.1.6:5000',
      );
      // 已有 https → 不重复补
      expect(
        profile(url: 'https://emby.example.com').resolveUrl(),
        'https://emby.example.com',
      );
      // 已有 http → 不重复补
      expect(
        profile(internalUrl: 'http://10.0.0.5:5000').resolveUrl(),
        'http://10.0.0.5:5000',
      );
    });

    test('isValidAddress：合法主机名/IP 通过，纯端口/空白不通过', () {
      expect(ServerProfile.isValidAddress('192.168.1.6'), isTrue);
      expect(ServerProfile.isValidAddress('http://nas.local:5000'), isTrue);
      expect(ServerProfile.isValidAddress('https://emby.example.com'), isTrue);
      expect(ServerProfile.isValidAddress(':5000'), isFalse);
      expect(ServerProfile.isValidAddress(''), isFalse);
      expect(ServerProfile.isValidAddress('   '), isFalse);
    });

    test('matchesAccountIdentity：账号 + 端点同身份判定', () {
      // 同账号、host+端口一致，协议/尾斜杠差异归一化后命中
      expect(
        matchesAccountIdentity('admin', 'http://nas:5000', 'admin',
            'https://nas:5000/'),
        isTrue,
      );
      // 账号不同不命中
      expect(
        matchesAccountIdentity(
            'admin', 'http://nas:5000', 'guest', 'http://nas:5000'),
        isFalse,
      );
      // 端口不同不命中
      expect(
        matchesAccountIdentity(
            'admin', 'http://nas:5000', 'admin', 'http://nas:5001'),
        isFalse,
      );
      // 账号为空/null 不命中
      expect(
        matchesAccountIdentity('', 'http://nas:5000', 'admin', 'http://nas:5000'),
        isFalse,
      );
      expect(
        matchesAccountIdentity(null, 'http://nas:5000', null, 'http://nas:5000'),
        isFalse,
      );
    });
  });

  group('ServerRegistryNotifier', () {
    test('添加服务器并持久化，密码写入安全存储', () async {
      final container = buildContainer();
      addTearDown(container.dispose);
      final notifier = container.read(serverRegistryProvider.notifier);

      await notifier.add(
        profile(),
        password: 'secret-pw',
      );
      expect(container.read(serverRegistryProvider), hasLength(1));

      // 密码进安全存储，SharedPreferences 无密码明文
      final stored = await mockStorage.read(key: 'server_password_srv_1');
      expect(stored, 'secret-pw');
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString('server_registry_v1')!;
      expect(raw.contains('secret-pw'), isFalse);
      expect(raw.contains('srv_1'), isTrue);
    });

    test('更新服务器保留 id，密码可选更新', () async {
      final container = buildContainer();
      addTearDown(container.dispose);
      final notifier = container.read(serverRegistryProvider.notifier);
      await notifier.add(profile(), password: 'old');

      await notifier.update(
        profile(name: '新名字', url: 'http://10.0.0.9:8096'),
        password: 'new-pw',
      );
      final servers = container.read(serverRegistryProvider);
      expect(servers.single.name, '新名字');
      expect(servers.single.url, 'http://10.0.0.9:8096');
      expect(servers.single.id, 'srv_1');
      expect(await mockStorage.read(key: 'server_password_srv_1'), 'new-pw');
    });

    test('更新时 clearSynoSid 清除残留会话 sid', () async {
      final container = buildContainer();
      addTearDown(container.dispose);
      final notifier = container.read(serverRegistryProvider.notifier);
      await notifier.add(profile(), synoSid: 'sid-old');

      await notifier.update(
        profile(name: '改名改端点'),
        clearSynoSid: true,
      );

      expect(await mockStorage.read(key: 'server_syno_sid_srv_1'), isNull,
          reason: '身份/端点变化后旧 sid 不应残留');
    });

    test('删除服务器清理密码、sid 与激活状态', () async {
      final container = buildContainer();
      addTearDown(container.dispose);
      final notifier = container.read(serverRegistryProvider.notifier);
      await notifier.add(profile(), password: 'pw', synoSid: 'sid-1');
      await container
          .read(activeServerIdProvider.notifier)
          .setActive('srv_1');

      await notifier.remove('srv_1');
      expect(container.read(serverRegistryProvider), isEmpty);
      expect(await mockStorage.read(key: 'server_password_srv_1'), isNull);
      expect(await mockStorage.read(key: 'server_syno_sid_srv_1'), isNull);
      expect(container.read(activeServerIdProvider), isNull);
    });

    test('findExisting 按类型+用户名+端点查重，任一不符返回 null', () async {
      final container = buildContainer();
      addTearDown(container.dispose);
      final notifier = container.read(serverRegistryProvider.notifier);
      await notifier.add(profile());

      final hit = notifier.findExisting(
        kind: ServerKind.emby,
        username: 'user',
        url: 'http://192.168.1.10:8096/',
      );
      expect(hit?.id, 'srv_1', reason: '尾斜杠归一化后应命中');
      expect(
        notifier.findExisting(
            kind: ServerKind.emby, username: 'other', url: 'http://192.168.1.10:8096'),
        isNull,
        reason: '用户名不符不应命中',
      );
      expect(
        notifier.findExisting(
            kind: ServerKind.emby, username: 'user', url: 'http://192.168.1.11:8096'),
        isNull,
        reason: '端点不符不应命中',
      );
      expect(
        notifier.findExisting(
            kind: ServerKind.synology, username: 'user', url: 'http://192.168.1.10:8096'),
        isNull,
        reason: '类型不符不应命中',
      );
    });

    test('findExisting 按归属维度区分：同类型/用户名/端点但归属不同不命中', () async {
      final container = buildContainer();
      addTearDown(container.dispose);
      final notifier = container.read(serverRegistryProvider.notifier);
      await notifier.add(profile(service: AppServiceMode.video));

      expect(
        notifier.findExisting(
            kind: ServerKind.emby,
            username: 'user',
            url: 'http://192.168.1.10:8096',
            service: AppServiceMode.video),
        isNotNull,
        reason: '归属一致应命中',
      );
      expect(
        notifier.findExisting(
            kind: ServerKind.emby,
            username: 'user',
            url: 'http://192.168.1.10:8096',
            service: AppServiceMode.music),
        isNull,
        reason: '归属不同不应命中',
      );
      expect(
        notifier.findExisting(
            kind: ServerKind.emby, username: 'user', url: 'http://192.168.1.10:8096'),
        isNotNull,
        reason: '不传归属时保持向后兼容、不做归属匹配',
      );
    });

    test('setDefault 保证唯一默认', () async {
      final container = buildContainer();
      addTearDown(container.dispose);
      final notifier = container.read(serverRegistryProvider.notifier);
      await notifier.add(profile());
      await notifier.add(profile(
          id: 'srv_2', name: '二', url: 'http://10.0.0.2:8096'));
      await notifier.add(profile(
          id: 'srv_3', name: '三', url: 'http://10.0.0.3:8096'));

      await notifier.setDefault('srv_2');
      final defaults =
          container.read(serverRegistryProvider).where((s) => s.isDefault);
      expect(defaults.single.id, 'srv_2');

      await notifier.setDefault('srv_3');
      final defaults2 =
          container.read(serverRegistryProvider).where((s) => s.isDefault);
      expect(defaults2.single.id, 'srv_3');
    });

    test('激活 id 持久化：重启后恢复', () async {
      final container = buildContainer();
      await container.read(serverRegistryProvider.notifier).add(profile());
      await container
          .read(activeServerIdProvider.notifier)
          .setActive('srv_1');
      container.dispose();

      final restarted = buildContainer();
      addTearDown(restarted.dispose);
      await restarted.read(serverRegistryProvider.notifier).reload();
      await restarted.read(activeServerIdProvider.notifier).reload();      expect(restarted.read(serverRegistryProvider), hasLength(1));
      expect(restarted.read(activeServerIdProvider), 'srv_1');
      expect(restarted.read(activeServerProvider)?.name, '家里的 Emby');
    });

    test('activeServerProvider：未激活或 id 不存在时返回 null', () async {
      final container = buildContainer();
      addTearDown(container.dispose);
      expect(container.read(activeServerProvider), isNull);
      await container.read(serverRegistryProvider.notifier).add(profile());
      expect(container.read(activeServerProvider), isNull);
      await container
          .read(activeServerIdProvider.notifier)
          .setActive('not-exist');
      expect(container.read(activeServerProvider), isNull);
    });
  });

  group('Jellyfin 与媒体库记忆（每服务器记忆）', () {
    test('ServerKind.jellyfin JSON roundtrip', () {
      final p = profile(kind: ServerKind.jellyfin);
      final restored = ServerProfile.fromJson(p.toJson());
      expect(restored.kind, ServerKind.jellyfin);
      expect(ServerKind.fromStorage('jellyfin'), ServerKind.jellyfin);
      expect(restored.url, p.url);
    });

    test('ServerProfile.libraryIds roundtrip 与缺省空列表', () {
      final p = profile(libraryIds: <String>['libA', 'libB']);
      final restored = ServerProfile.fromJson(p.toJson());
      expect(restored.libraryIds, <String>['libA', 'libB']);
      expect(ServerProfile.fromJson(profile().toJson()).libraryIds, isEmpty,
          reason: '老配置无 libraryIds 字段时应缺省为空');
    });

    test('setLibraryIds 持久化：重启后恢复', () async {
      final container = buildContainer();
      addTearDown(container.dispose);
      final registry = container.read(serverRegistryProvider.notifier);
      final p = profile();
      await registry.add(p);
      await registry.setLibraryIds(p.id, <String>['libA', 'libB']);
      await registry.reload(); // 模拟重启：从 prefs 重新加载
      final restored = container.read(serverRegistryProvider).single;
      expect(restored.libraryIds, <String>['libA', 'libB']);
    });
  });

  group('服务归属（service 字段）', () {
    test('旧 JSON 无 service 字段：按类型兜底（群晖→音乐，其余→视频）', () {
      final legacySyno = {
        'id': 's1',
        'kind': 'synology',
        'name': 'NAS',
        'url': 'http://192.168.1.6:5000',
        'username': 'u',
        'lastUsed': '2026-01-01T00:00:00',
      };
      expect(ServerProfile.fromJson(legacySyno).service, AppServiceMode.music);

      final legacyEmby = {
        'id': 's2',
        'kind': 'emby',
        'name': 'E',
        'url': 'http://192.168.1.10:8096',
        'username': 'u',
        'lastUsed': '2026-01-01T00:00:00',
      };
      expect(ServerProfile.fromJson(legacyEmby).service, AppServiceMode.video);
    });

    test('JSON 指定 service 正确读取，非法值回退类型兜底', () {
      final json = {
        'id': 's1',
        'kind': 'emby',
        'name': 'E',
        'url': 'http://192.168.1.10:8096',
        'username': 'u',
        'lastUsed': '2026-01-01T00:00:00',
        'service': 'music',
      };
      expect(ServerProfile.fromJson(json).service, AppServiceMode.music);

      final bad = {...json, 'service': 'weird'};
      expect(ServerProfile.fromJson(bad).service, AppServiceMode.video);
    });

    test('service roundtrip 与 copyWith 可改', () {
      final p = profile(service: AppServiceMode.music);
      expect(ServerProfile.fromJson(p.toJson()).service, AppServiceMode.music);
      expect(p.copyWith().service, AppServiceMode.music);
      expect(p.copyWith(service: AppServiceMode.video).service,
          AppServiceMode.video);
    });
  });
}

