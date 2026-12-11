// 通知栏/锁屏按钮场景分发回归测试
//
// 缺陷背景：旧实现以「音乐队列里还有 currentSong」判断是否走音乐，
// 用户暂停音乐（state 保留 currentSong）后去播放视频，视频开始播放时
// MediaSession 已切到视频（mediaItem.id = 'current'），但通知栏暂停键
// 仍被判为音乐场景 → 暂停一个本已暂停的音乐播放器，视频暂停键失效。
//
// 修复口径：以 MediaSession 当前媒体项归属判定（最近一次开始播放的场景），
// 与通知栏实际显示的内容保持一致。

import 'package:flutter_test/flutter_test.dart';

import 'package:embytok_flutter/providers/embytok_audio_handler.dart';

void main() {
  group('EmbytokAudioHandler.routesToMusic 场景归属判定', () {
    test('音乐会话归属时路由到音乐', () {
      expect(
        EmbytokAudioHandler.routesToMusic(EmbytokAudioHandler.kMusicMediaItemId),
        isTrue,
      );
    });

    test('视频会话归属时不路由到音乐（音乐仅有残留 currentSong 也不抢）', () {
      expect(EmbytokAudioHandler.routesToMusic('current'), isFalse);
    });

    test('无会话归属时不路由到音乐', () {
      expect(EmbytokAudioHandler.routesToMusic(null), isFalse);
      expect(EmbytokAudioHandler.routesToMusic(''), isFalse);
    });

    test('未知会话标识不误判为音乐', () {
      expect(EmbytokAudioHandler.routesToMusic('synology-music-other'), isFalse);
    });
  });
}