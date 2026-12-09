// 最近播放记录（客户端本地持久化，PRD 首页核心模块）
//
// Audio Station 无服务端播放历史接口，播放记录必须客户端本地存储。
// 存储字段：mediaId、mediaType（song/album/playlist）、title、subtitle、
// coverUrl、lastPlayTime（毫秒时间戳）。最多保留 8 条，按最后播放时间倒序。
//
// 播放新内容时调用 add()，已存在则更新时间；超过 8 条淘汰最旧记录。
// 无记录时首页整个模块隐藏（不显示空状态）。

import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../utils/logger.dart';
import 'syno_accounts_provider.dart';

const String _kStorageKey = 'recent_playbacks_v1';
const int _kMaxRecords = 8;

/// 播放记录类型
enum RecentPlaybackType { song, album, playlist }

/// 单条最近播放记录
class RecentPlayback { // 毫秒时间戳

  const RecentPlayback({
    required this.mediaId,
    required this.mediaType,
    required this.title,
    this.subtitle = '',
    this.coverUrl,
    required this.lastPlayTime,
  });

  factory RecentPlayback.fromJson(Map<String, dynamic> json) {
    return RecentPlayback(
      mediaId: json['mediaId'] as String? ?? '',
      mediaType: RecentPlaybackType.values.firstWhere(
        (e) => e.name == json['mediaType'],
        orElse: () => RecentPlaybackType.song,
      ),
      title: json['title'] as String? ?? '',
      subtitle: json['subtitle'] as String? ?? '',
      coverUrl: json['coverUrl'] as String?,
      lastPlayTime: (json['lastPlayTime'] as num?)?.toInt() ?? 0,
    );
  }
  final String mediaId;
  final RecentPlaybackType mediaType;
  final String title;
  final String subtitle;
  final String? coverUrl;
  final int lastPlayTime;

  Map<String, dynamic> toJson() => {
        'mediaId': mediaId,
        'mediaType': mediaType.name,
        'title': title,
        'subtitle': subtitle,
        'coverUrl': coverUrl,
        'lastPlayTime': lastPlayTime,
      };
}

/// 最近播放记录 Provider
final recentPlaybacksProvider =
    StateNotifierProvider<RecentPlaybacksNotifier, List<RecentPlayback>>(
  (ref) => RecentPlaybacksNotifier(),
);

class RecentPlaybacksNotifier extends StateNotifier<List<RecentPlayback>> {
  RecentPlaybacksNotifier() : super(const []) {
    _load();
  }

  Future<void> _load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final key = await accountScopedKey(_kStorageKey);
      var raw = prefs.getString(key);
      // 迁移：老用户数据在无后缀旧 key，新 key 为空时回退读取并迁到新 key
      if ((raw == null || raw.isEmpty) && prefs.containsKey(_kStorageKey)) {
        raw = prefs.getString(_kStorageKey);
        if (raw != null && raw.isNotEmpty) {
          await prefs.setString(key, raw);
          await prefs.remove(_kStorageKey);
        }
      }
      if (raw == null || raw.isEmpty) return;
      final list = jsonDecode(raw) as List<dynamic>;
      state = list
          .map((e) => RecentPlayback.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      // 存储损坏时清空，不影响主流程
      state = const [];
    }
  }

  /// 切换账号后重新加载该账号的历史
  Future<void> reload() async {
    state = const [];
    await _load();
  }

  Future<void> _persist() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final key = await accountScopedKey(_kStorageKey);
      await prefs.setString(key, jsonEncode(state));
    } catch (e, st) {
      // 存储操作失败不影响主流程；记日志便于排障，与播放事件持久化对齐
      AppLogger.error('最近播放持久化失败', error: e, stackTrace: st);
    }
  }

  /// 添加或更新一条播放记录（已存在则更新时间，移到最前；空标识不入记录）
  Future<void> add(RecentPlayback record) async {
    // 空标识不入记录：避免多条无标识记录互相合并、污染最近播放列表
    if (record.mediaId.isEmpty) return;
    final now = DateTime.now().millisecondsSinceEpoch;
    final updated = RecentPlayback(
      mediaId: record.mediaId,
      mediaType: record.mediaType,
      title: record.title,
      subtitle: record.subtitle,
      coverUrl: record.coverUrl,
      lastPlayTime: now,
    );

    // 移除已存在的同 mediaId 记录
    final filtered = state
        .where((e) =>
            !(e.mediaId == updated.mediaId && e.mediaType == updated.mediaType))
        .toList();

    // 新记录插到最前，超过上限淘汰最旧
    final next = [updated, ...filtered].take(_kMaxRecords).toList();
    state = next;
    await _persist();
  }

  /// 移除一条记录（长按菜单「移除该记录」）
  Future<void> remove(String mediaId, RecentPlaybackType mediaType) async {
    state = state
        .where((e) => !(e.mediaId == mediaId && e.mediaType == mediaType))
        .toList();
    await _persist();
  }

  /// 清空全部记录
  Future<void> clear() async {
    state = const [];
    await _persist();
  }
}
