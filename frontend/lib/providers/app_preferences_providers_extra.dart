// 从 app_preferences_providers.dart 拆分（part 文件，无行为变化）

part of app_preferences_providers;

class RecommendNextUpSeriesCountNotifier extends StateNotifier<int> {
  RecommendNextUpSeriesCountNotifier() : super(5) {
    _load();
  }

  Future<void> _load() async {
    final prefs = await const AppPreferencesService().load();
    state = prefs.recommendNextUpSeriesCount;
  }

  Future<void> setCount(int count) async {
    final clamped = count.clamp(1, 10);
    state = clamped;
    final current = await const AppPreferencesService().load();
    await const AppPreferencesService()
        .save(current.copyWith(recommendNextUpSeriesCount: clamped));
  }
}

final recommendNextUpSeriesCountProvider =
    StateNotifierProvider<RecommendNextUpSeriesCountNotifier, int>(
  (ref) => RecommendNextUpSeriesCountNotifier(),
);

// 关注页 - 每演员视频数（默认 3，范围 [1,10]）
class FollowActorVideoCountNotifier extends StateNotifier<int> {
  FollowActorVideoCountNotifier() : super(3) {
    _load();
  }

  Future<void> _load() async {
    final prefs = await const AppPreferencesService().load();
    state = prefs.followActorVideoCount;
  }

  Future<void> setCount(int count) async {
    final clamped = count.clamp(1, 10);
    state = clamped;
    final current = await const AppPreferencesService().load();
    await const AppPreferencesService()
        .save(current.copyWith(followActorVideoCount: clamped));
  }
}

final followActorVideoCountProvider =
    StateNotifierProvider<FollowActorVideoCountNotifier, int>(
  (ref) => FollowActorVideoCountNotifier(),
);

// 关注页 - 只看未观看（默认 true）
class FollowOnlyUnwatchedNotifier extends StateNotifier<bool> {
  FollowOnlyUnwatchedNotifier() : super(true) {
    _load();
  }

  Future<void> _load() async {
    final prefs = await const AppPreferencesService().load();
    state = prefs.followOnlyUnwatched;
  }

  Future<void> setOnlyUnwatched(bool value) async {
    state = value;
    final current = await const AppPreferencesService().load();
    await const AppPreferencesService()
        .save(current.copyWith(followOnlyUnwatched: value));
  }
}

final followOnlyUnwatchedProvider =
    StateNotifierProvider<FollowOnlyUnwatchedNotifier, bool>(
  (ref) => FollowOnlyUnwatchedNotifier(),
);

// 关注页 - 收藏演员拉取上限（默认 200，范围 [10,500]）
class FollowMaxActorsNotifier extends StateNotifier<int> {
  FollowMaxActorsNotifier() : super(200) {
    _load();
  }

  Future<void> _load() async {
    final prefs = await const AppPreferencesService().load();
    state = prefs.followMaxActors;
  }

  Future<void> setMaxActors(int count) async {
    final clamped = count.clamp(10, 500);
    state = clamped;
    final current = await const AppPreferencesService().load();
    await const AppPreferencesService()
        .save(current.copyWith(followMaxActors: clamped));
  }
}

final followMaxActorsProvider =
    StateNotifierProvider<FollowMaxActorsNotifier, int>(
  (ref) => FollowMaxActorsNotifier(),
);

// 推荐标签数据源映射（label → source key，默认一对一，用户可自定义）
class RecommendTagSourceMappingNotifier
    extends StateNotifier<Map<String, String>> {
  RecommendTagSourceMappingNotifier()
      : super(const {
          '最新影片': 'latest',
          '继续观看': 'resume',
          '为你推荐': 'suggestions',
          '精选': 'nativeRecommendations',
          '相似': 'similar',
          '高分': 'recommendations',
          '移动客户端推荐': 'localRecommend',
        }) {
    _load();
  }

  Future<void> _load() async {
    final prefs = await const AppPreferencesService().load();
    state = prefs.recommendTagSourceMapping;
  }

  Future<void> setMapping(String label, String sourceKey) async {
    final updated = Map<String, String>.from(state)..[label] = sourceKey;
    state = updated;
    final current = await const AppPreferencesService().load();
    await const AppPreferencesService()
        .save(current.copyWith(recommendTagSourceMapping: updated));
  }

  Future<void> resetMapping() async {
    const defaults = <String, String>{
      '最新影片': 'latest',
      '继续观看': 'resume',
      '为你推荐': 'suggestions',
      '精选': 'nativeRecommendations',
      '相似': 'similar',
      '高分': 'recommendations',
      '移动客户端推荐': 'localRecommend',
    };
    state = defaults;
    final current = await const AppPreferencesService().load();
    await const AppPreferencesService()
        .save(current.copyWith(recommendTagSourceMapping: defaults));
  }
}

final recommendTagSourceMappingProvider = StateNotifierProvider<
    RecommendTagSourceMappingNotifier, Map<String, String>>(
  (ref) => RecommendTagSourceMappingNotifier(),
);

// PR #88：最近展示过的 itemId 列表（用于反推荐疲劳）
// - Set<String> 表示 itemId（对外接口不变）
// - 内部维护 _shownAtMap: Map<String, int> 记录 itemId → shownAt 时间戳（秒）
// - 持久化格式：List<String>，每项 "itemId:timestamp"
// - 最多保留 500 个（按 shownAt 升序 FIFO 清理）
// - 兼容旧格式：不含 ":" 视为 shownAt=0（始终过期，下次 cleanExpired 时清除）
class RecentlyShownItemIdsNotifier extends StateNotifier<Set<String>> {
  RecentlyShownItemIdsNotifier() : super(<String>{}) {
    _load();
  }

  // itemId → (shownAt 时间戳, entryOrder 添加序号)；与 state.keys 保持同步
  // entryOrder 用于在 shownAt 相同（同一秒内批量添加）时仍保证严格 FIFO
  final Map<String, ({int ts, int order})> _shownAtMap =
      <String, ({int ts, int order})>{};
  int _nextOrder = 0;

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final list = prefs.getStringList(kStorageKeyRecentlyShownItemIds) ??
        const <String>[];
    _shownAtMap.clear();
    int order = 0;
    for (final raw in list) {
      // 兼容旧格式：不含 ":" 视为 shownAt=0（始终过期，下次 cleanExpired 清除）
      final colonIdx = raw.lastIndexOf(':');
      if (colonIdx < 0) {
        _shownAtMap[raw] = (ts: 0, order: order++);
        continue;
      }
      final itemId = raw.substring(0, colonIdx);
      final ts = int.tryParse(raw.substring(colonIdx + 1));
      if (itemId.isEmpty || ts == null) continue;
      _shownAtMap[itemId] = (ts: ts, order: order++);
    }
    _nextOrder = order;
    state = _shownAtMap.keys.toSet();
  }

  Future<void> addAll(Iterable<String> itemIds) async {
    if (itemIds.isEmpty) return;
    final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    for (final id in itemIds) {
      _shownAtMap[id] = (ts: now, order: _nextOrder++);
    }
    // 容量限制 500，超过则按 (shownAt 升序, entryOrder 升序) 删除最早的（严格 FIFO）
    const int maxCount = 500;
    if (_shownAtMap.length > maxCount) {
      final sortedEntries = _shownAtMap.entries.toList()
        ..sort((a, b) {
          final cmp = a.value.ts.compareTo(b.value.ts);
          if (cmp != 0) return cmp;
          return a.value.order.compareTo(b.value.order);
        });
      final removeCount = _shownAtMap.length - maxCount;
      for (int i = 0; i < removeCount; i++) {
        _shownAtMap.remove(sortedEntries[i].key);
      }
    }
    state = _shownAtMap.keys.toSet();
    await _persist();
  }

  Future<void> clear() async {
    _shownAtMap.clear();
    _nextOrder = 0;
    state = <String>{};
    await _persist();
  }

  // PR #88 Task 2：清理超过指定天数的展示记录
  // now - shownAt > days * 86400 即视为过期
  Future<void> cleanExpired(int days) async {
    if (days <= 0 || _shownAtMap.isEmpty) return;
    final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    final threshold = days * 86400;
    final expiredKeys = <String>[];
    _shownAtMap.forEach((key, value) {
      if (now - value.ts > threshold) {
        expiredKeys.add(key);
      }
    });
    if (expiredKeys.isEmpty) return;
    for (final key in expiredKeys) {
      _shownAtMap.remove(key);
    }
    state = _shownAtMap.keys.toSet();
    await _persist();
  }

  Future<void> _persist() async {
    final prefs = await SharedPreferences.getInstance();
    // 持久化时按 order 排序，保证加载后列表顺序与写入一致（去重后仍 FIFO）
    final list = _shownAtMap.entries.toList()
      ..sort((a, b) => a.value.order.compareTo(b.value.order));
    final persisted =
        list.map((e) => '${e.key}:${e.value.ts}').toList(growable: false);
    await prefs.setStringList(kStorageKeyRecentlyShownItemIds, persisted);
  }
}

final recentlyShownItemIdsProvider =
    StateNotifierProvider<RecentlyShownItemIdsNotifier, Set<String>>(
  (ref) => RecentlyShownItemIdsNotifier(),
);

// PR #89：用户控制 - 用户评分加权开关
// - true（默认）：用户评分 < recommendUserRatingMin 的 item 跳过（除非收藏）
// - false：仅按 communityRating 过滤
class RecommendUserRatingEnabledNotifier extends StateNotifier<bool> {
  RecommendUserRatingEnabledNotifier() : super(true) {
    _load();
  }

  Future<void> _load() async {
    final prefs = await const AppPreferencesService().load();
    state = prefs.recommendUserRatingEnabled;
  }

  Future<void> setEnabled(bool value) async {
    state = value;
    final current = await const AppPreferencesService().load();
    await const AppPreferencesService().save(
      current.copyWith(recommendUserRatingEnabled: value),
    );
  }
}

final recommendUserRatingEnabledProvider =
    StateNotifierProvider<RecommendUserRatingEnabledNotifier, bool>(
  (ref) => RecommendUserRatingEnabledNotifier(),
);

// PR #89：用户控制 - 最低用户评分阈值（0-10，默认 4.0）
// - 范围 [0.0, 10.0]
// - 0 = 不过滤（仅按 communityRating）
class RecommendUserRatingMinNotifier extends StateNotifier<double> {
  RecommendUserRatingMinNotifier() : super(4.0) {
    _load();
  }

  Future<void> _load() async {
    final prefs = await const AppPreferencesService().load();
    state = prefs.recommendUserRatingMin;
  }

  Future<void> setMin(double value) async {
    // 范围 [0, 10]
    final clamped = value.clamp(0.0, 10.0);
    state = clamped;
    final current = await const AppPreferencesService().load();
    await const AppPreferencesService().save(
      current.copyWith(recommendUserRatingMin: clamped),
    );
  }
}

final recommendUserRatingMinProvider =
    StateNotifierProvider<RecommendUserRatingMinNotifier, double>(
  (ref) => RecommendUserRatingMinNotifier(),
);

// ==================== 收藏夹类型筛选 ====================

/// 收藏夹显示的媒体类型（Movie/Series/BoxSet/Person 的子集）
class FavoriteIncludeTypesNotifier extends StateNotifier<Set<String>> {
  FavoriteIncludeTypesNotifier()
      : super(const <String>{
          'Movie',
          'Series',
          'BoxSet',
          'Person',
        }) {
    _load();
  }

  Future<void> _load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final list = prefs.getStringList(kStorageKeyFavoriteIncludeTypes);
      if (list != null) {
        state = list.toSet();
      }
    } catch (e) { AppLogger.warn('读取偏好失败', data: {'error': e.toString()}); }
  }

  /// 切换某个类型
  Future<void> toggle(String type) async {
    final next = state.contains(type)
        ? (state.toSet()..remove(type))
        : (state.toSet()..add(type));
    // 至少保留一个类型
    if (next.isEmpty) {
      AppLogger.debug('收藏：类型偏好不能全空');
      return;
    }
    state = next;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(kStorageKeyFavoriteIncludeTypes, next.toList());
    } catch (e) { AppLogger.warn('读取偏好失败', data: {'error': e.toString()}); }
  }
}

final favoriteIncludeTypesProvider =
    StateNotifierProvider<FavoriteIncludeTypesNotifier, Set<String>>(
  (ref) => FavoriteIncludeTypesNotifier(),
);

// ---------------- PIN 锁 ----------------

/// PIN 锁状态：存储 4 位数字 PIN（空字符串表示未设置）
/// batch44-F1：PIN 改为写入安全存储（FlutterSecureStorage），
/// 不再明文存 SharedPreferences；首次读取时把旧明文迁移到安全存储。
class PinLockNotifier extends StateNotifier<String> {
  PinLockNotifier(this._ref) : super('') {
    _secureStorage = _ref.read(secureStorageProvider);
    // batch46-F1：记录加载 future，供 GoRouter redirect await，
    // 避免冷启动时 PIN 未加载（state=''）被误判为"未设置"先放行主界面
    _loadFuture = _load();
  }

  final Ref _ref;
  late final FlutterSecureStorage _secureStorage;
  Future<void>? _loadFuture;

  // batch146-F1：加载完成标志。_load() 完成（含存储异常兜底）后置 true；
  // 平台通道无实现（如 widget test 环境）时 _load() 的 await 永不完成（挂起
  // 而非抛错），_loaded 保持 false → 路由守卫据此"未加载完成先放行"，
  // 不阻塞首帧渲染；加载完成后由 refreshListenable 重估并执行 PIN 拦截。
  bool _loaded = false;

  /// 是否已完成 PIN 存储加载（未完成 = 尚未加载，守卫应放行）
  bool get loaded => _loaded;

  /// 等待 PIN 加载完成（首次 await 后立即返回）
  Future<void> ensureLoaded() async {
    await _loadFuture;
  }

  /// 安全存储 key（FlutterSecureStorage）
  static const _key = 'app_pin_code';

  /// 旧版明文存储 key（SharedPreferences）——仅用于一次性迁移
  static const _legacyPrefsKey = 'app_pin_code';

  Future<void> _load() async {
    // batch145-F1：存储读取/迁移整体包 try/catch ——
    // widget test 环境无 flutter_secure_storage/SharedPreferences 原生插件，
    // _secureStorage.read 会抛 MissingPluginException；该异常若外泄到
    // _loadFuture，GoRouter redirect 中 ensureLoaded() await 会失败，
    // 首页路由（'/'）永远无法完成渲染（测试表现为 HomeScaffold 缺失、
    // 退出确认弹窗不出现；真机存储异常时则为启动白屏）。存储不可用
    // 一律视为"未设置 PIN"，保持空状态，不阻断主流程。
    try {
      // 1. 优先读安全存储（batch44-F1 之后的新写入路径）
      final pin = await _secureStorage.read(key: _key);
      if (pin != null && pin.isNotEmpty) {
        state = pin;
        return;
      }
      // 2. 一次性迁移：旧版本明文 PIN 存在 SharedPreferences
      final prefs = await SharedPreferences.getInstance();
      final legacy = prefs.getString(_legacyPrefsKey);
      if (legacy != null && legacy.isNotEmpty) {
        await _secureStorage.write(key: _key, value: legacy);
        await prefs.remove(_legacyPrefsKey);
        state = legacy;
      }
    } catch (e) {
      // 存储异常（MissingPluginException 等）按未设置 PIN 处理，仅记录
      AppLogger.warn('PIN 加载失败，按未设置处理', data: {'error': e.toString()});
    } finally {
      // batch146-F1：加载流程结束（成功或异常兜底）标记完成。
      // 注意：平台通道无实现时 await 永不完成，finally 不执行，
      // _loaded 保持 false —— 这正是守卫"未加载先放行"所需的状态。
      _loaded = true;
    }
  }

  Future<void> setPin(String pin) async {
    state = pin;
    if (pin.isEmpty) {
      await _secureStorage.delete(key: _key);
      // 同步清理旧明文残留（若曾以旧版本写入）
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_legacyPrefsKey);
    } else {
      await _secureStorage.write(key: _key, value: pin);
    }
  }

  bool get isEnabled => state.isNotEmpty;

  bool verify(String input) => input == state;
}

final pinLockProvider =
    StateNotifierProvider<PinLockNotifier, String>(
  (ref) => PinLockNotifier(ref),
);

/// PIN 是否已解锁（本次会话内）
final pinUnlockedProvider = StateProvider<bool>((ref) => false);

// ---------------- 音频延迟微调 ----------------

/// 音频延迟偏移（毫秒），正值=音频延迟播放，负值=音频提前
class AudioOffsetNotifier extends StateNotifier<int> {
  AudioOffsetNotifier() : super(0) {
    _load();
  }

  static const _key = 'audio_offset_ms';

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    state = prefs.getInt(_key) ?? 0;
  }

  Future<void> setOffset(int ms) async {
    // 写入侧按常量范围钳制，与对话框滑块口径一致
    final clamped = ms.clamp(kAudioOffsetMin, kAudioOffsetMax);
    state = clamped;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_key, clamped);
  }
}

final audioOffsetProvider =
    StateNotifierProvider<AudioOffsetNotifier, int>(
  (ref) => AudioOffsetNotifier(),
);

// ---------------- 画面缩放模式 ----------------

/// 画面缩放模式
enum VideoFitMode {
  fit,         // 适应（contain，黑边）
  fill,        // 填充（cover，裁剪）
  stretch,      // 拉伸（fill，变形）
  sixteenNine, // 16:9 固定比例
  fourThree,   // 4:3 固定比例
}

class VideoFitModeNotifier extends StateNotifier<VideoFitMode> {
  VideoFitModeNotifier() : super(VideoFitMode.fit) {
    _load();
  }

  static const _key = 'video_fit_mode';

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final idx = prefs.getInt(_key) ?? 0;
    state = VideoFitMode.values[idx.clamp(0, VideoFitMode.values.length - 1)];
  }

  Future<void> setMode(VideoFitMode mode) async {
    state = mode;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_key, mode.index);
  }
}

final videoFitModeProvider =
    StateNotifierProvider<VideoFitModeNotifier, VideoFitMode>(
  (ref) => VideoFitModeNotifier(),
);

/// 自动连播下一集：播放结束后自动切到下一个视频
class AutoPlayNextNotifier extends StateNotifier<bool> {
  AutoPlayNextNotifier() : super(false) {
    _load();
  }

  static const _key = 'auto_play_next';

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    state = prefs.getBool(_key) ?? false;
  }

  Future<void> setEnabled(bool value) async {
    state = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_key, value);
  }
}

final autoPlayNextProvider =
    StateNotifierProvider<AutoPlayNextNotifier, bool>(
  (ref) => AutoPlayNextNotifier(),
);

/// 自动连播事件触发器：播放结束时自增，外层监听后切到下一页
final autoPlayNextTriggerProvider = StateProvider<int>((ref) => 0);

/// 弹幕开关（默认关闭）
/// batch41-F3：由内存 StateProvider 改为持久化 Notifier（key `danmaku_enabled`），
/// 设置后重启不丢，与 autoPlayNextProvider 等其余开关行为一致。
class DanmakuEnabledNotifier extends StateNotifier<bool> {
  DanmakuEnabledNotifier() : super(false) {
    _load();
  }

  static const _key = 'danmaku_enabled';

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    state = prefs.getBool(_key) ?? false;
  }

  Future<void> setEnabled(bool value) async {
    state = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_key, value);
  }
}

final danmakuEnabledProvider =
    StateNotifierProvider<DanmakuEnabledNotifier, bool>(
  (ref) => DanmakuEnabledNotifier(),
);

/// 全屏播放页上下滑动切换视频（默认关闭）
///
/// 开启后，全屏页内垂直拖拽用于上滑下一个 / 下滑上一个，原垂直亮度/音量
/// 手势让位；关闭时全屏垂直拖拽维持亮度/音量。feed 流 PageView 始终可滑动，
/// 不受本开关影响。
class SwipeSwitchVideoNotifier extends StateNotifier<bool> {
  SwipeSwitchVideoNotifier() : super(false) {
    _load();
  }

  static const _key = 'swipe_switch_video';

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    state = prefs.getBool(_key) ?? false;
  }

  Future<void> setEnabled(bool value) async {
    state = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_key, value);
  }
}

final swipeSwitchVideoProvider =
    StateNotifierProvider<SwipeSwitchVideoNotifier, bool>(
  (ref) => SwipeSwitchVideoNotifier(),
);
