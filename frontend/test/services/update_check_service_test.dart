/// 更新检查服务回归测试
///
/// 覆盖：APK 架构标签识别、按设备 ABI 选包、版本号/摘要解析、
/// semver 与预发布标签比较、检查结果 notFound 口径。
library;

import 'package:embytok_flutter/services/update_check_service.dart';
import 'package:flutter_test/flutter_test.dart';

ReleaseAsset _asset(String name, {int size = 1024}) => ReleaseAsset(
      name: name,
      downloadUrl: 'https://example.com/$name',
      size: size,
      contentType: 'application/vnd.android.package-archive',
    );

ReleaseInfo _release(String tag,
        {String body = '', List<ReleaseAsset> assets = const []}) =>
    ReleaseInfo(
      tagName: tag,
      name: tag,
      body: body,
      htmlUrl: '',
      publishedAt: DateTime.utc(2024, 1, 1),
      assets: assets,
    );

void main() {
  group('ReleaseAsset.abiTag', () {
    test('识别各 per-abi 架构标签', () {
      expect(_asset('app-arm64-v8a-release.apk').abiTag, 'arm64-v8a');
      expect(_asset('app-armeabi-v7a-release.apk').abiTag, 'armeabi-v7a');
      expect(_asset('app-x86_64-release.apk').abiTag, 'x86_64');
    });

    test('universal 包无架构标签', () {
      expect(_asset('app-release.apk').abiTag, isNull);
    });
  });

  group('UpdateCheckService.pickApkAsset', () {
    final service = UpdateCheckService();
    final arm64 = _asset('app-arm64-v8a-release.apk');
    final arm32 = _asset('app-armeabi-v7a-release.apk');
    final x64 = _asset('app-x86_64-release.apk');
    final universal = _asset('app-release.apk');

    test('按设备首选 ABI 匹配对应架构包', () {
      final picked = service.pickApkAsset(
        [arm32, arm64, x64],
        supportedAbis: const ['arm64-v8a', 'armeabi-v7a'],
      );
      expect(picked, same(arm64));
    });

    test('设备为 32 位时选 armeabi-v7a 包', () {
      final picked = service.pickApkAsset(
        [arm32, arm64, x64],
        supportedAbis: const ['armeabi-v7a'],
      );
      expect(picked, same(arm32));
    });

    test('设备 ABI 读取失败时优先 universal 包', () {
      final picked = service.pickApkAsset(
        [arm32, universal, arm64],
        supportedAbis: const [],
      );
      expect(picked, same(universal));
    });

    test('无 universal 且 ABI 不匹配时回退第一个附件', () {
      final picked = service.pickApkAsset(
        [arm32, arm64, x64],
        supportedAbis: const [],
      );
      expect(picked, same(arm32));
    });

    test('无 APK 附件返回 null', () {
      expect(service.pickApkAsset(const []), isNull);
    });
  });

  group('ReleaseInfo 解析', () {
    test('version 去掉 v 前缀与 buildNumber', () {
      expect(_release('v2.412.24+2107').version, '2.412.24');
      expect(_release('2.412.24-beta.1').version, '2.412.24-beta.1');
    });

    test('从正文解析 SHA256 摘要并转小写', () {
      final digest = 'A' * 64;
      final release = _release('v1.0.0', body: 'SHA256: $digest');
      expect(release.sha256Digest, digest.toLowerCase());
    });

    test('正文无摘要时返回 null', () {
      expect(_release('v1.0.0', body: '更新说明').sha256Digest, isNull);
    });
  });

  group('isNewerVersion', () {
    test('主版本段逐段比较', () {
      expect(isNewerVersion('2.0.0', '1.9.9'), isTrue);
      expect(isNewerVersion('1.9.0', '1.10.0'), isFalse);
      expect(isNewerVersion('1.10.0', '1.9.0'), isTrue);
    });

    test('相同版本不视为更新', () {
      expect(isNewerVersion('2.412.24', '2.412.24'), isFalse);
    });

    test('预发布版本低于正式版本', () {
      expect(isNewerVersion('1.0.0-beta', '1.0.0'), isFalse);
      expect(isNewerVersion('1.0.0', '1.0.0-beta'), isTrue);
    });

    test('预发布编号按数字段比较', () {
      expect(isNewerVersion('1.0.0-beta.2', '1.0.0-beta.1'), isTrue);
      expect(isNewerVersion('1.0.0-beta.1', '1.0.0-beta.2'), isFalse);
    });
  });

  group('comparePreRelease', () {
    test('数字段按数值比较', () {
      expect(comparePreRelease('beta.10', 'beta.2'), 1);
    });

    test('字母段按字典序比较', () {
      // rc 字典序大于 beta
      expect(comparePreRelease('rc', 'beta'), 1);
      expect(comparePreRelease('beta', 'rc'), -1);
    });

    test('数字标识符恒小于字母标识符', () {
      expect(comparePreRelease('1', 'beta'), -1);
    });
  });

  group('UpdateCheckResult 口径', () {
    test('默认 notFound 为 false', () {
      const result = UpdateCheckResult(hasUpdate: false, currentVersion: '1.0.0');
      expect(result.notFound, isFalse);
      expect(result.fromCache, isFalse);
    });

    test('可构造 notFound 标记（404 无 Release）', () {
      const result =
          UpdateCheckResult(hasUpdate: false, currentVersion: '1.0.0', notFound: true);
      expect(result.notFound, isTrue);
    });
  });
}
