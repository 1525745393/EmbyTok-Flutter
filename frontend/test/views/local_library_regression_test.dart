/// 本地媒体库本轮修复回归测试
///
/// 覆盖：
/// 1. 扫描扩展名集合两类源共用（旧格式 rmvb/rm/mpg/mpeg/asf 收录，字幕/图片排除）
/// 2. 扫描失败错误状态外露：本地视频页顶部展示失败原因与重试入口
/// 3. 禁用文件源卡片灰显且不可点（onTap 为空）
library;

import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:photo_manager/photo_manager.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:embytok_flutter/models/file_source.dart';
import 'package:embytok_flutter/models/local_video_item.dart';
import 'package:embytok_flutter/providers/local_video_provider.dart';
import 'package:embytok_flutter/services/local_video_service.dart';
import 'package:embytok_flutter/utils/formatters.dart';
import 'package:embytok_flutter/views/local/local_video_view.dart';

class _FakeLocalVideoNotifier extends LocalVideoNotifier {
  _FakeLocalVideoNotifier(super.ref, List<LocalVideoItem> items, {String? error}) {
    state = LocalVideoState(
      items: items,
      permission: PermissionState.authorized,
      error: error,
    );
  }
}

/// 替身服务：删除恒成功，不触碰真实文件/媒体库
class _FakeDeleteService extends LocalVideoService {
  @override
  Future<bool> delete(LocalVideoItem item) async => true;
}

LocalVideoItem _item(String id, String name,
        {String sourceId = 'local_default', Duration? duration}) =>
    LocalVideoItem(
      id: id,
      name: name,
      path: '/sdcard/Movies/$name.mp4',
      sizeBytes: 1024,
      duration: duration ?? const Duration(minutes: 1),
      width: 1920,
      height: 1080,
      mimeType: 'video/mp4',
      modifiedAt: DateTime(2026),
      isAppDirFile: false,
      sourceId: sourceId,
    );

void _mockSecureStorage() {
  TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
      .setMockMethodCallHandler(
    const MethodChannel('plugins.it_nomads.com/flutter_secure_storage'),
    (call) async => null,
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('扫描扩展名集合', () {
    test('旧格式视频扩展名被收录，字幕/图片被排除', () {
      expect(kLocalVideoExts.contains('.rmvb'), isTrue);
      expect(kLocalVideoExts.contains('.rm'), isTrue);
      expect(kLocalVideoExts.contains('.mpg'), isTrue);
      expect(kLocalVideoExts.contains('.mpeg'), isTrue);
      expect(kLocalVideoExts.contains('.asf'), isTrue);
      expect(kLocalVideoExts.contains('.srt'), isFalse);
      expect(kLocalVideoExts.contains('.jpg'), isFalse);
    });
  });

  group('状态筛选', () {
    test('recentItems 只保留仍在 items 中的最近播放项', () {
      final items = [_item('a', 'A'), _item('b', 'B')];
      final state = LocalVideoState(items: items, recentHashes: ['a', 'gone']);
      expect(state.recentItems.map((e) => e.id), ['a']);
    });

    test('关键词按名称过滤', () {
      final state = LocalVideoState(
        items: [_item('a', '电影A'), _item('b', '剧集B')],
        keyword: '电影',
      );
      expect(state.filtered.map((e) => e.id), ['a']);
    });
  });

  testWidgets('扫描失败：顶部外露错误原因并提供重试入口', (tester) async {
    SharedPreferences.setMockInitialValues({});
    _mockSecureStorage();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          localVideoProvider.overrideWith(
            (ref) => _FakeLocalVideoNotifier(ref, [], error: '扫描本地视频失败，请重试'),
          ),
        ],
        child: const MaterialApp(home: LocalVideoView()),
      ),
    );
    await tester.pump();

    expect(find.text('扫描本地视频失败，请重试'), findsOneWidget);
    expect(find.text('重试'), findsOneWidget);
  });

  testWidgets('禁用文件源卡片灰显且不可点', (tester) async {
    const disabled = FileSource(
      id: 'disabled_dir',
      type: FileSourceType.localDir,
      name: '已停用文件夹',
      enabled: false,
    );
    SharedPreferences.setMockInitialValues({
      'file_sources_v1': json.encode([disabled.toJson()]),
    });
    _mockSecureStorage();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          localVideoProvider.overrideWith(
            (ref) => _FakeLocalVideoNotifier(ref, [_item('a', 'A')]),
          ),
        ],
        child: const MaterialApp(home: LocalVideoView()),
      ),
    );
    await tester.pump();

    expect(find.text('已停用文件夹'), findsOneWidget);
    final card = find
        .ancestor(of: find.text('已停用文件夹'), matching: find.byType(GestureDetector))
        .first;
    final detector = tester.widget<GestureDetector>(card);
    expect(detector.onTap, isNull, reason: '禁用源卡片不可点，避免进入空列表');
  });

  group('FileSource 反序列化兜底', () {
    test('未知 type/status 退化为保守默认值，不抛 ArgumentError', () {
      final dirty = FileSource.fromJson({
        'id': 'dirty',
        'type': 'some_removed_type',
        'name': '脏数据源',
        'status': 'no_such_status',
      });
      expect(dirty.type, FileSourceType.localDir);
      expect(dirty.status, FileSourceStatus.idle);
    });

    test('合法枚举值正常解析', () {
      final ok = FileSource.fromJson({
        'id': 'ok',
        'type': 'smb',
        'status': 'connected',
      });
      expect(ok.type, FileSourceType.smb);
      expect(ok.status, FileSourceStatus.connected);
    });
  });

  test('migrateCachePath 把刮削/续播/时间/收藏一并迁到新路径', () async {
    SharedPreferences.setMockInitialValues({});
    final sp = await SharedPreferences.getInstance();
    const oldP = '/old/a.mp4';
    const newP = '/new/b.mp4';
    const oldHash = 'localdir:$oldP';
    const newHash = 'localdir:$newP';
    await sp.setString('scrape_$oldHash', '{"title":"A"}');
    await sp.setInt('local_resume_$oldHash', 12345);
    await sp.setInt('local_resume_time_$oldHash', 999);
    await sp.setBool('local_favorite_$oldHash', true);

    await LocalVideoService().migrateCachePath(oldP, newP);

    expect(sp.getString('scrape_$newHash'), '{"title":"A"}');
    expect(sp.getInt('local_resume_$newHash'), 12345);
    expect(sp.getInt('local_resume_time_$newHash'), 999);
    expect(sp.getBool('local_favorite_$newHash'), isTrue);
    expect(sp.containsKey('scrape_$oldHash'), isFalse);
    expect(sp.containsKey('local_resume_$oldHash'), isFalse);
    expect(sp.containsKey('local_resume_time_$oldHash'), isFalse);
    expect(sp.containsKey('local_favorite_$oldHash'), isFalse);
  });

  test('deleteByIds 删除后把缩减列表持久化，重启不把已删项带回', () async {
    SharedPreferences.setMockInitialValues({});
    _mockSecureStorage();
    final a = _item('a', 'A');
    final b = _item('b', 'B');
    // 预热缓存，避免 provider 异步 _init 读空覆盖初始 items
    final seed = await SharedPreferences.getInstance();
    await seed.setString(
      'local_video_cache_v1',
      jsonEncode([a.toJson(), b.toJson()]),
    );

    final container = ProviderContainer(overrides: [
      localVideoServiceProvider.overrideWith((_) => _FakeDeleteService()),
      localVideoProvider.overrideWith(
          (ref) => _FakeLocalVideoNotifier(ref, [a, b])),
    ]);
    addTearDown(container.dispose);

    final notifier = container.read(localVideoProvider.notifier);
    await notifier.deleteByIds({a.id});

    expect(container.read(localVideoProvider).items.map((e) => e.id), [b.id]);
    final sp = await SharedPreferences.getInstance();
    final persisted = (json.decode(sp.getString('local_video_cache_v1')!) as List)
        .map((e) => LocalVideoItem.fromJson(e as Map<String, dynamic>).id)
        .toList();
    expect(persisted, [b.id]);
  });

  group('最近播放时间戳', () {
    test('getRecentPlayTimes 读取 hash→时间戳，getRecentPlayHashes 按时间倒序',
        () async {
      SharedPreferences.setMockInitialValues({});
      final sp = await SharedPreferences.getInstance();
      await sp.setInt('local_resume_time_a', 1000);
      await sp.setInt('local_resume_time_b', 3000);
      await sp.setInt('local_resume_time_c', 2000);
      await sp.setInt('local_resume_time_zero', 0); // 非法时间戳被过滤
      await sp.setInt('local_resume_a', 500); // 位置键不参与时间映射

      final svc = LocalVideoService();
      final times = await svc.getRecentPlayTimes();
      expect(times, {'a': 1000, 'b': 3000, 'c': 2000});

      final hashes = await svc.getRecentPlayHashes();
      expect(hashes, ['b', 'c', 'a']);
    });

    test('state 透传 recentPlayTimes 并按 hash 取时间戳', () {
      final state = LocalVideoState(
        items: [_item('a', 'A')],
        recentPlayTimes: {'a': 1700000000000},
      );
      expect(state.recentPlayTime('a'), 1700000000000);
      expect(state.recentPlayTime('missing'), isNull);
    });
  });

  group('续看判定（记录只留未看完）', () {
    test('readResumePositions 只收录未完成进度，位置为 0/缺失不入表', () async {
      SharedPreferences.setMockInitialValues({});
      final sp = await SharedPreferences.getInstance();
      await sp.setInt('local_resume_a', 10000);
      await sp.setInt('local_resume_b', 0); // 已看完，位置清零
      await sp.setInt('local_resume_local_c', 5000); // 旧键兼容迁移

      final svc = LocalVideoService();
      final positions = await svc.readResumePositions(['a', 'b', 'c']);
      expect(positions, {'a': 10000, 'c': 5000});
    });

    test('isResumable：有未完成进度且剩余超过片尾阈值才算续看', () {
      final short = _item('s', '短', duration: const Duration(seconds: 60));
      final long = _item('l', '长', duration: const Duration(minutes: 5));
      final state = LocalVideoState(
        items: [short, long],
        resumePositions: {'s': 10000, 'l': 200000},
      );
      expect(state.isResumable(short), isTrue); // 10s/60s，剩余充足
      expect(state.isResumable(long), isTrue); // 200s/300s，剩余充足
    });

    test('位置缺失或接近片尾视为已看完，不计入续看', () {
      final nearEnd = _item('n', '近片尾', duration: const Duration(seconds: 60));
      final none = _item('x', '无进度', duration: const Duration(seconds: 60));
      final state = LocalVideoState(
        items: [nearEnd, none],
        resumePositions: {'n': 55000}, // 剩余 5s，不足 30s 阈值
      );
      expect(state.isResumable(nearEnd), isFalse);
      expect(state.isResumable(none), isFalse);
    });

    test('continueItems 仅保留续看条目，已看完从记录剔除且保持时间倒序', () {
      final a = _item('a', 'A', duration: const Duration(seconds: 60));
      final b = _item('b', 'B', duration: const Duration(seconds: 60));
      final c = _item('c', 'C', duration: const Duration(seconds: 60));
      final state = LocalVideoState(
        items: [a, b, c],
        recentHashes: ['a', 'b', 'c'],
        resumePositions: {'a': 10000, 'b': 55000, 'c': 0},
      );
      expect(state.continueItems.map((e) => e.id), ['a']);
    });
  });

  group('相对时间格式化', () {
    final now = DateTime.now();
    test('空/非法时间戳返回空串', () {
      expect(formatRelativeTime(null), '');
      expect(formatRelativeTime(0), '');
      expect(formatRelativeTime(-1), '');
    });

    test('刚刚 / 分钟前 / 小时前 / 天前', () {
      expect(formatRelativeTime(now.subtract(const Duration(seconds: 20)).millisecondsSinceEpoch), '刚刚');
      expect(formatRelativeTime(now.subtract(const Duration(minutes: 8)).millisecondsSinceEpoch), '8 分钟前');
      expect(formatRelativeTime(now.subtract(const Duration(hours: 3)).millisecondsSinceEpoch), '3 小时前');
      expect(formatRelativeTime(now.subtract(const Duration(days: 2)).millisecondsSinceEpoch), '2 天前');
    });

    test('超过 7 天展示 M月D日', () {
      final old = now.subtract(const Duration(days: 12));
      expect(formatRelativeTime(old.millisecondsSinceEpoch),
          '${old.month}月${old.day}日');
    });
  });

  group('重命名文件名清洗（服务层兜底）', () {
    test('合法文件名保留并去首尾空格', () {
      expect(LocalVideoService.sanitizeFileName(' 哪吒 (2019) '), '哪吒 (2019)');
      expect(LocalVideoService.sanitizeFileName('标题 S01E01'), '标题 S01E01');
    });

    test('剥离非法字符与路径分隔，不留下分隔符', () {
      expect(LocalVideoService.sanitizeFileName('A:B/C*D?E"F<G>H|I'), 'ABCDEFGHI');
      expect(LocalVideoService.sanitizeFileName('a\\b'), 'ab');
      expect(LocalVideoService.sanitizeFileName('../x'), '..x');
    });

    test('空名 / 当前目录 / 父目录 / 全非法返回 null', () {
      expect(LocalVideoService.sanitizeFileName(''), isNull);
      expect(LocalVideoService.sanitizeFileName('   '), isNull);
      expect(LocalVideoService.sanitizeFileName('.'), isNull);
      expect(LocalVideoService.sanitizeFileName('..'), isNull);
      expect(LocalVideoService.sanitizeFileName('///\\\\'), isNull);
    });
  });
}
