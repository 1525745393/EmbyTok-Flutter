// 从 settings_view.dart 拆分（part 文件，无行为变化）

part of '../settings_view.dart';

// ==================== _SettingsBuilders ====================

extension _SettingsBuilders on SettingsView {
  Widget _buildAutoPlayTile(BuildContext context, WidgetRef ref) {
    final isAutoPlay = ref.watch(isAutoPlayProvider);
    return settingsSwitchTile(
      icon: Icons.play_circle_outline,
      iconColor: Colors.green,
      title: _kTitleAutoPlay,
      subtitle: _kSubtitleAutoPlay,
      value: isAutoPlay,
      onChanged: (value) {
        ref.read(isAutoPlayProvider.notifier).setEnabled(value);
      },
      helpText:
          '开启后，视频播放完成会自动播放下一个推荐视频。\n\n· 开启 → 连续播放，适合刷视频场景\n· 关闭 → 播完停止，返回视频信息页\n\n在视频流的「自动连播」体验与手动浏览之间切换。',
    );
  }

  Widget _buildAutoResumeAfterInterruptionTile(
      BuildContext context, WidgetRef ref) {
    final autoResume = ref.watch(autoResumeAfterInterruptionProvider);
    return settingsSwitchTile(
      icon: Icons.phone_in_talk_outlined,
      iconColor: Colors.green,
      title: '焦点恢复自动续播',
      subtitle: '来电结束后自动恢复播放',
      value: autoResume,
      onChanged: (value) {
        ref.read(autoResumeAfterInterruptionProvider.notifier).set(value);
      },
      helpText:
          '开启后，播放因来电、通知、切后台等中断时，回到 App 会自动恢复到中断位置继续播放。\n\n关闭则中断后回到视频开头。\n\n与「播放位置记忆」配合使用，中断恢复更流畅。',
    );
  }

  Widget _buildFullscreenGestureBackTile(BuildContext context, WidgetRef ref) {
    final exclude = ref.watch(fullscreenGestureBackExcludedProvider);
    return settingsSwitchTile(
      icon: Icons.swipe_outlined,
      iconColor: Colors.indigo,
      title: '全屏禁用手势返回',
      subtitle: '全屏时禁用系统边缘返回手势，避免拖进度误退全屏',
      value: exclude,
      onChanged: (value) {
        ref.read(fullscreenGestureBackExcludedProvider.notifier).set(value);
      },
      helpText:
          '开启后，全屏播放时排除系统边缘返回手势，拖动进度不会被系统返回打断。\n\n· 开启 → 拖动进度/手势拖动更稳，不会误退出全屏\n· 关闭 → 保留系统边缘返回手势，可从边缘滑出全屏\n\n拖进度时容易误退全屏时建议开启。',
    );
  }

  Widget _buildPlaybackRateTile(BuildContext context, WidgetRef ref) {
    final rate = ref.watch(defaultPlaybackRateProvider);
    return settingsTapTile(
      icon: Icons.speed_outlined,
      iconColor: Colors.orange,
      title: _kTitlePlaybackRate,
      subtitle: '${rate.toStringAsFixed(1)}x',
      onTap: () => _showPlaybackRateDialog(context, ref, rate),
      helpText: '设置视频默认播放倍速。\n\n支持 0.5x–3.0x。播放器播放时会使用该倍速，播放中也可临时调整。',
    );
  }

  Widget _buildGestureControlTile(BuildContext context, WidgetRef ref) {
    return settingsTapTile(
      icon: Icons.touch_app_outlined,
      iconColor: Colors.purple,
      title: _kTitleGestureControl,
      subtitle: _kSubtitleGestureControl,
      onTap: () => _showGestureControlDialog(context),
      helpText:
          '查看视频播放页支持的手势操作：单击切换控制栏、双击左右快进快退/双击中间点赞、长按 2 倍速、上下滑动调亮度/音量、左右滑动拖动进度。',
    );
  }

  Widget _buildSubtitleLanguageTile(BuildContext context, WidgetRef ref) {
    final lang = ref.watch(subtitleSettingsProvider).language;
    return settingsTapTile(
      icon: Icons.closed_caption_outlined,
      iconColor: Colors.teal,
      title: '默认字幕语言',
      subtitle: lang.isEmpty ? '关闭' : _getLanguageName(lang),
      onTap: () => _showSubtitleDialog(context, ref, lang),
      helpText:
          '选择默认字幕语言。\n\n当视频含多语言字幕时，优先加载该语言字幕。\n\n· 跟随系统 → 使用设备语言\n· 指定语言 → 始终加载指定字幕\n\n如果服务器没有该语言字幕则回退到默认字幕。',
    );
  }

  Widget _buildSubtitleSizeTile(BuildContext context, WidgetRef ref) {
    final size = ref.watch(subtitleSettingsProvider).size;
    return settingsTapTile(
      icon: Icons.format_size_outlined,
      iconColor: Colors.teal,
      title: '字幕大小',
      subtitle: _subtitleSizeLabel(size),
      onTap: () => _showSubtitleSizeDialog(context, ref, size),
      helpText: '调节字幕显示大小。\n\n· 偏小 → 画面更干净\n· 偏大 → 字幕更清晰\n\n实时预览，无需重启。',
    );
  }

  Widget _buildSubtitleColorTile(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(subtitleSettingsProvider);
    final colorLabel = settings.color == 'yellow' ? '黄色' : '白色';
    return settingsTapTile(
      icon: Icons.color_lens_outlined,
      iconColor: Colors.teal,
      title: '字幕颜色',
      subtitle: colorLabel,
      onTap: () => _showSubtitleColorDialog(context, ref, settings.color),
      helpText: '选择字幕文字颜色。\n\n· 白色 → 最通用\n· 黄色 → 在浅色画面上更清晰',
    );
  }

  Widget _buildSubtitlePositionTile(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(subtitleSettingsProvider);
    final posLabel = switch (settings.position) {
      'center' => '屏幕中间',
      'lower' => '偏下',
      _ => '底部',
    };
    return settingsTapTile(
      icon: Icons.vertical_align_bottom_outlined,
      iconColor: Colors.teal,
      title: '字幕位置',
      subtitle: posLabel,
      onTap: () => _showSubtitlePositionDialog(context, ref, settings.position),
      helpText: '调整字幕在屏幕上的垂直位置。\n\n· 底部 → 默认\n· 偏下 → 避开播放器控制条\n· 中间 → 适合遮挡Logo',
    );
  }

  Widget _buildSubtitleShadowTile(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(subtitleSettingsProvider);
    return SwitchListTile(
      secondary: const Icon(Icons.blur_on_outlined, color: Colors.teal),
      title: const Text('字幕阴影'),
      subtitle: Text(settings.shadowEnabled ? '已启用' : '已关闭'),
      value: settings.shadowEnabled,
      onChanged: (v) =>
          ref.read(subtitleSettingsProvider.notifier).setShadowEnabled(v),
    );
  }

  Widget _buildSubtitleTimeOffsetTile(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(subtitleSettingsProvider);
    final offsetLabel = settings.timeOffset == 0
        ? '无偏移'
        : '${settings.timeOffset > 0 ? '+' : ''}${settings.timeOffset}ms';
    return settingsTapTile(
      icon: Icons.timer_outlined,
      iconColor: Colors.teal,
      title: '字幕时间偏移',
      subtitle: offsetLabel,
      onTap: () =>
          _showSubtitleTimeOffsetDialog(context, ref, settings.timeOffset),
      helpText: '微调字幕与音频的同步。\n\n· 正数 → 字幕延迟出现\n· 负数 → 字幕提前出现\n\n用于修复字幕不同步问题。',
    );
  }

  void _showSubtitleColorDialog(
      BuildContext context, WidgetRef ref, String current) {
    showDialog<Widget>(context: context,
      builder: (context) => AlertDialog(
        title: const Text('字幕颜色'),
        content: RadioGroup<String>(
          groupValue: current,
          onChanged: (v) {
            Navigator.pop(context);
            ref.read(subtitleSettingsProvider.notifier).setColor(v!);
          },
          child: const Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              RadioListTile<String>(
                title: Text('白色'),
                value: 'white',
              ),
              RadioListTile<String>(
                title: Text('黄色'),
                value: 'yellow',
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showSubtitlePositionDialog(
      BuildContext context, WidgetRef ref, String current) {
    showDialog<Widget>(context: context,
      builder: (context) => AlertDialog(
        title: const Text('字幕位置'),
        content: RadioGroup<String>(
          groupValue: current,
          onChanged: (v) {
            Navigator.pop(context);
            ref.read(subtitleSettingsProvider.notifier).setPosition(v!);
          },
          child: const Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              RadioListTile<String>(
                title: Text('底部'),
                value: 'bottom',
              ),
              RadioListTile<String>(
                title: Text('偏下'),
                value: 'lower',
              ),
              RadioListTile<String>(
                title: Text('屏幕中间'),
                value: 'center',
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showSubtitleTimeOffsetDialog(
      BuildContext context, WidgetRef ref, int current) {
    // 范围对齐常量 kSubtitleTimeOffsetMin/Max（与音频偏移对话框一致）：
    // 消费端 timeOffsetDuration 会钳到该范围，滑块越界会导致 UI 显示值与实际生效不一致。
    int temp = current.clamp(kSubtitleTimeOffsetMin, kSubtitleTimeOffsetMax);
    showDialog<Widget>(context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('字幕时间偏移'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('${temp > 0 ? '+' : ''}$temp ms'),
              Slider(
                min: kSubtitleTimeOffsetMin.toDouble(),
                max: kSubtitleTimeOffsetMax.toDouble(),
                divisions: 20,
                value: temp.toDouble(),
                label: '${temp > 0 ? '+' : ''}$temp ms',
                onChanged: (v) => setState(() => temp = v.round()),
              ),
            ],
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('取消')),
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                ref.read(subtitleSettingsProvider.notifier).setTimeOffset(temp);
              },
              child: const Text('确定'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildThemeTile(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);
    return settingsTapTile(
      icon: Icons.dark_mode_outlined,
      iconColor: Colors.indigo,
      title: _kTitleTheme,
      subtitle: _themeLabel(themeMode),
      onTap: () => _showThemeDialog(context, ref, themeMode),
      helpText:
          '选择 App 主题：跟随系统 / 浅色 / 深色。\n\n· 跟随系统 → 随设备深色模式自动切换\n· 深色 → 夜间观看更舒适\n\n设置后立即生效。',
    );
  }

  // 外观 - 语言
  // batch41-F1：原实现 groupValue 硬编码 'system'、onChanged 仅弹提示不保存，
  // 且 app.dart locale 恒 null——语言选择从未生效。已提取为 _LanguageTile
  // （settings_widgets.dart）：读取当前语言、选择后 AppLocale.save/clear 持久化，
  // 由 app.dart 的 MaterialApp.locale 消费。
  Widget _buildLanguageTile(BuildContext context, WidgetRef ref) {
    return const _LanguageTile();
  }

  Widget _buildOrientationTile(BuildContext context, WidgetRef ref) {
    final orientationMode = ref.watch(orientationModeProvider);
    return settingsTapTile(
      icon: Icons.screen_rotation_outlined,
      iconColor: Colors.indigo,
      title: '视频方向',
      subtitle: orientationMode.zhLabel,
      onTap: () => _showOrientationDialog(context, ref, orientationMode),
      helpText:
          '设置视频播放时的屏幕方向。\n\n· 跟随系统 → 横竖屏自由旋转\n· 横屏 → 播放强制横屏（适合大屏观影）\n· 竖屏 → 保持竖屏浏览',
    );
  }

  Widget _buildCacheTile(BuildContext context, WidgetRef ref) {
    final cacheSize = ref.watch(cacheSizeProvider);
    return settingsTapTile(
      icon: Icons.cleaning_services_outlined,
      iconColor: Colors.blueGrey,
      title: '清除缓存',
      subtitle: formatBytes(cacheSize),
      onTap: () => _showClearCacheDialog(context, ref),
      helpText:
          '管理图片/视频封面缓存。\n\n· 查看当前缓存占用\n· 一键清理缓存释放存储空间\n\n封面缓存用于加速列表加载；清理后需重新下载，但不会丢失任何数据。',
    );
  }

  // 存储 - 歌手元数据缓存管理（V1.1）
  // 查看歌手简介/头像缓存大小，支持单独清除
  // batch41-F5：原 FutureBuilder 在 build 中重建 future（每次 rebuild 闪回 + 重复 IO），
  // 已提取为 _ArtistMetadataCacheTile（settings_widgets.dart），future 在 initState 创建一次。
  Widget _buildArtistMetadataCacheTile(BuildContext context, WidgetRef ref) {
    return const _ArtistMetadataCacheTile();
  }

  Widget _buildBatchScanTile(BuildContext context, WidgetRef ref) {
    return settingsTapTile(
      icon: Icons.auto_fix_high,
      iconColor: Colors.teal,
      title: _kTitleBatchScan,
      subtitle: '扫描音乐库中所有歌手，批量获取缺失的头像和简介',
      onTap: () => _startBatchScan(context, ref),
      helpText:
          '批量扫描音乐库中的所有歌手，自动补全缺失的头像和简介。\n\n'
          '· 需要先登录群晖 Audio Station\n'
          '· 仅补全缺失的数据，已完整的歌手会自动跳过\n'
          '· 歌手较多时扫描较耗时，可在对话框中查看进度',
    );
  }

  Future<void> _startBatchScan(BuildContext context, WidgetRef ref) async {
    // 检查是否已登录群晖
    final authState = ref.read(synologyAuthProvider);
    if (!authState.isLoggedIn) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: const Text(_kHintLoginFirst),
          duration: Duration(seconds: _kSnackBarDurationShort),
        ),
      );
      return;
    }

    // 获取音乐库中所有歌手
    try {
      final api = ref.read(synologyAuthProvider.notifier).api;
      // 批次B-F1：分页遍历全库歌曲可能耗时数秒，期间原实现 UI 无任何变化。
      // 先弹提示让点击有即时反馈，遍历完成后的「扫描完成/失败」SnackBar 会覆盖它。
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('正在获取歌手列表…'),
          duration: Duration(seconds: 30),
        ),
      );
      // 分页遍历所有歌曲，只收集歌手名，不保留整首歌对象，避免大库 OOM
      final artistSet = <String>{};
      int offset = 0;
      const int limit = 200;
      while (true) {
        final batch = await api.getSongs(offset: offset, limit: limit);
        if (batch.isEmpty) break;
        for (final s in batch) {
          final name = s.artistDisplay;
          if (name.isNotEmpty) artistSet.add(name);
        }
        if (batch.length < limit) break;
        offset += limit;
      }
      final artistNames = artistSet.toList();

      if (!context.mounted) return; // 修复：异步后检查 context.mounted
      if (artistNames.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: const Text(_kHintNoArtists),
            duration: Duration(seconds: _kSnackBarDurationShort),
          ),
        );
        return;
      }

      // 显示批量扫描对话框
      if (context.mounted) {
        final result = await showDialog<BatchScanResult>(
          context: context,
          barrierDismissible: false,
          builder: (context) => ArtistBatchScanDialog(
            artistNames: artistNames,
          ),
        );

        if (result != null && context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('扫描完成：${result.summary}'),
              duration: const Duration(seconds: 3),
            ),
          );
        }
      }
    } catch (e) {
      if (!context.mounted) return; // 修复：异步后检查 context.mounted
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('获取歌手列表失败：${e.toString()}'),
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  // 清除歌手元数据缓存对话框已提升为库顶层函数（batch41-F5 配套）：
  // 返回 bool（清除成功 true），供 _ArtistMetadataCacheTileState 刷新缓存大小。

  Widget _buildResetSettingsTile(BuildContext context, WidgetRef ref) {
    return settingsTapTile(
      icon: Icons.restore,
      iconColor: Colors.deepOrange,
      title: '重置设置',
      subtitle: '恢复所有偏好为默认值（不影响登录/历史/收藏）',
      onTap: () => _showResetSettingsDialog(context, ref),
      helpText:
          '将所有设置恢复为默认值。\n\n不影响：登录的服务器、观看历史、收藏数据。\n\n'
          // batch41-F6：重置范围已由 batch40-F1 扩大到全部设置类 key（含家长控制、
          // PIN 锁、服务模式、自签名证书、下载镜像等非本页可见项），文案同步修正。
          '重置范围覆盖全部设置项（含家长控制、PIN 锁、服务模式等），'
          '不影响登录、观看历史与收藏。操作不可撤销，建议先确认当前配置。',
    );
  }

  Widget _buildExportLogsTile(BuildContext context, WidgetRef ref) {
    return settingsTapTile(
      icon: Icons.file_download_outlined,
      iconColor: Colors.blueGrey,
      title: '导出日志',
      subtitle: '导出最近 500 条 WARN/ERROR 日志用于排查',
      onTap: () => _exportLogs(context),
      helpText:
          '将最近 500 条 WARN/ERROR 日志导出为文本文件，并复制文件路径到剪贴板。\n\n用于排查崩溃、加载失败等异常，提交反馈时可附带该日志。',
    );
  }

  Widget _buildClearLogsTile(BuildContext context, WidgetRef ref) {
    return settingsTapTile(
      icon: Icons.delete_outline,
      iconColor: Colors.red,
      title: '清除日志',
      subtitle: '删除本地保存的日志文件',
      onTap: () => _showClearLogsDialog(context),
      helpText: '删除本地保存的日志文件（内存缓冲区 + 磁盘文件）。\n\n清除后无法恢复；排查问题时建议先导出再清除。',
    );
  }

  Widget _buildWatchStatsTile(BuildContext context, WidgetRef ref) {
    final stats = ref.watch(watchStatsProvider);
    final avg = (stats.avgCompletion * 100).toStringAsFixed(0);
    return settingsTapTile(
      icon: Icons.analytics_outlined,
      iconColor: Colors.deepPurple,
      title: '观看统计',
      subtitle: stats.totalCount == 0
          ? '暂无数据'
          : '总 ${stats.totalCount} 次 · 平均完播率 $avg%',
      onTap: () => _showWatchStatsDialog(context, ref),
      helpText: '查看本机观看统计：总播放次数、平均完播率。\n\n点击可查看详情并支持清空统计。\n\n数据仅保存在本机，不会上传。',
    );
  }

  /// 默认播放器引擎选择
  Widget _buildPlayerEngineTile(BuildContext context, WidgetRef ref) {
    final engine = ref.watch(playerEngineSettingsProvider
        .select((s) => s.defaultEngine));
    final names = {
      PlayerEngine.auto: '自动选择',
      PlayerEngine.exo: 'EXO（默认）',
      PlayerEngine.mpv: 'MPV（深度定制）',
      PlayerEngine.vlc: 'VLC（兼容兜底）',
    };
    return settingsTapTile(
      icon: Icons.movie_outlined,
      iconColor: Colors.orange,
      title: '默认播放器',
      subtitle: names[engine] ?? '自动选择',
      onTap: () => _showPlayerEnginePicker(context, ref, engine),
      helpText: '选择默认视频播放引擎。\n\n'
          '· 自动选择 → 根据视频编码和设备能力自动匹配\n'
          '· EXO → 默认引擎，兼容性最好\n'
          '· MPV → 支持软硬解切换、缓存定制、ASS 字幕样式\n'
          '· VLC → 网络流兼容性最好\n\n'
          '切换后新打开的视频使用新引擎。',
    );
  }

  /// 第三方播放器兜底开关
  Widget _buildThirdPartyFallbackTile(BuildContext context, WidgetRef ref) {
    final enabled = ref.watch(
        playerEngineSettingsProvider.select((s) => s.thirdPartyFallback));
    return SwitchListTile(
      secondary: const Icon(Icons.open_in_new, color: Colors.deepOrange),
      title: const Text('第三方播放器兜底'),
      subtitle: const Text('内置播放器无法解码时，唤起外部播放器'),
      value: enabled,
      onChanged: (v) =>
          ref.read(playerEngineSettingsProvider.notifier).setThirdPartyFallback(v),
    );
  }

  /// MPV 解码方式选择（仅 MPV 引擎生效）
  Widget _buildMpvHwDecTile(BuildContext context, WidgetRef ref) {
    final hwDec = ref.watch(
        playerEngineSettingsProvider.select((s) => s.mpvHwDec));
    const names = {
      MpvHwDec.auto: '自动（推荐）',
      MpvHwDec.hard: '强制硬解',
      MpvHwDec.soft: '强制软解',
    };
    return settingsTapTile(
      icon: Icons.hardware_outlined,
      iconColor: Colors.purple,
      title: 'MPV 解码方式',
      subtitle: names[hwDec],
      helpText: '仅默认播放器选择 MPV 时生效。\n\n'
          'mpv 默认使用 auto-safe 硬解（优先硬解，失败自动回退软解），\n'
          '当前 media_kit 版本自动管理解码，此选项预留供未来扩展。',
      onTap: () => _showMpvHwDecDialog(context, ref, hwDec),
    );
  }

  /// MPV 解码方式选择对话框（tile 与设置搜索索引共用同一入口）
  Future<void> _showMpvHwDecDialog(
      BuildContext context, WidgetRef ref, MpvHwDec current) async {
    const names = {
      MpvHwDec.auto: '自动（推荐）',
      MpvHwDec.hard: '强制硬解',
      MpvHwDec.soft: '强制软解',
    };
    final selected = await showDialog<MpvHwDec>(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: const Text('MPV 解码方式'),
        children: [
          RadioGroup<MpvHwDec>(
            groupValue: current,
            onChanged: (v) => Navigator.pop(ctx, v),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: MpvHwDec.values.map((m) {
                return RadioListTile<MpvHwDec>(
                  value: m,
                  title: Text(names[m] ?? ''),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
    if (selected != null) {
      ref.read(playerEngineSettingsProvider.notifier).setMpvHwDec(selected);
    }
  }

  /// MPV 网络缓存大小
  Widget _buildMpvCacheTile(BuildContext context, WidgetRef ref) {
    final cacheMb = ref.watch(
        playerEngineSettingsProvider.select((s) => s.mpvCacheSizeMb));
    return settingsTapTile(
      icon: Icons.storage_outlined,
      iconColor: Colors.blueGrey,
      title: 'MPV 网络缓存',
      subtitle: '$cacheMb MB',
      helpText: '视频流预缓存大小。\n\n'
          '· 网络好：8-16 MB 足够，起播快\n'
          '· 网络差：32-64 MB，减少卡顿\n'
          '· 过大增加内存占用和首帧延迟',
      onTap: () => _showMpvCacheDialog(context, ref, cacheMb),
    );
  }

  /// MPV 网络缓存选择对话框（tile 与设置搜索索引共用同一入口）
  Future<void> _showMpvCacheDialog(
      BuildContext context, WidgetRef ref, int current) async {
    final selected = await showDialog<int>(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: const Text('MPV 网络缓存 (MB)'),
        children: [
          RadioGroup<int>(
            groupValue: current,
            onChanged: (v) => Navigator.pop(ctx, v),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [8, 16, 32, 64].map((mb) {
                return RadioListTile<int>(
                  value: mb,
                  title: Text('$mb MB'),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
    if (selected != null) {
      ref.read(playerEngineSettingsProvider.notifier).setMpvCacheSizeMb(selected);
    }
  }

  /// MPV 强制 ASS 字幕样式
  Widget _buildMpvAssStyleTile(BuildContext context, WidgetRef ref) {
    final enabled = ref.watch(
        playerEngineSettingsProvider.select((s) => s.mpvForceAssStyle));
    return SwitchListTile(
      secondary: const Icon(Icons.subtitles_outlined, color: Colors.teal),
      title: const Text('MPV 强制统一字幕样式'),
      subtitle: const Text('覆盖 ASS 字幕内嵌字体，统一显示'),
      value: enabled,
      onChanged: (v) =>
          ref.read(playerEngineSettingsProvider.notifier).setMpvForceAssStyle(v),
    );
  }

  /// 播放信息 OSD 开关（多播放器 PRD 第二轮 P1）
  /// 在视频流左上角半透明显示当前引擎/编码/分辨率/HDR 格式
  Widget _buildPlaybackInfoOsdTile(BuildContext context, WidgetRef ref) {
    final enabled = ref.watch(playbackInfoOsdProvider);
    return SwitchListTile(
      secondary: const Icon(Icons.info_outline, color: Colors.blueGrey),
      title: const Text('播放信息浮层'),
      subtitle: const Text('视频左上角显示引擎/编码/分辨率/HDR'),
      value: enabled,
      // batch41-F3：由内存 StateProvider 改为持久化 Notifier，走 setEnabled 写 prefs
      onChanged: (v) => ref.read(playbackInfoOsdProvider.notifier).setEnabled(v),
    );
  }

  Widget _buildAudioOffsetTile(BuildContext context, WidgetRef ref) {
    final offset = ref.watch(audioOffsetProvider);
    return ListTile(
      leading: const Icon(Icons.graphic_eq, color: Colors.purple),
      title: const Text('音频延迟微调'),
      subtitle: Text(
          offset == 0 ? '关闭（音画不同步时可手动微调）' : '${offset > 0 ? '+' : ''}${offset}ms'),
      onTap: () => _showAudioOffsetDialog(context, ref, offset),
    );
  }

  void _showAudioOffsetDialog(
      BuildContext context, WidgetRef ref, int current) {
    int temp = current;
    showDialog<Widget>(context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: const Text('音频延迟微调'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '${temp > 0 ? '+' : ''}$temp ms',
                style: const TextStyle(
                    fontSize: 32, fontWeight: FontWeight.bold),
              ),
              Slider(
                min: kAudioOffsetMin.toDouble(),
                max: kAudioOffsetMax.toDouble(),
                divisions: 20,
                value: temp.toDouble(),
                label: '${temp}ms',
                onChanged: (v) => setState(() => temp = v.round()),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('取消'),
            ),
            TextButton(
              onPressed: () {
                ref.read(audioOffsetProvider.notifier).setOffset(0);
                Navigator.pop(ctx);
              },
              child: const Text('重置'),
            ),
            TextButton(
              onPressed: () {
                ref.read(audioOffsetProvider.notifier).setOffset(temp);
                Navigator.pop(ctx);
              },
              child: const Text('确定'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildVideoFitTile(BuildContext context, WidgetRef ref) {
    final mode = ref.watch(videoFitModeProvider);
    final names = {
      VideoFitMode.fit: '自适应（推荐）',
      VideoFitMode.fill: '填充（裁剪）',
      VideoFitMode.stretch: '拉伸（变形）',
      VideoFitMode.sixteenNine: '16:9 固定比例',
      VideoFitMode.fourThree: '4:3 固定比例',
    };
    return ListTile(
      leading: const Icon(Icons.aspect_ratio, color: Colors.teal),
      title: const Text('画面缩放模式'),
      subtitle: Text(names[mode] ?? ''),
      onTap: () => _showVideoFitPicker(context, ref, mode),
    );
  }

  Widget _buildAutoPlayNextTile(BuildContext context, WidgetRef ref) {
    final enabled = ref.watch(autoPlayNextProvider);
    return SwitchListTile(
      secondary: const Icon(Icons.playlist_play, color: Colors.green),
      title: const Text('自动连播下一集'),
      subtitle: const Text('视频播放结束后自动切到下一个视频'),
      value: enabled,
      onChanged: (v) => ref.read(autoPlayNextProvider.notifier).setEnabled(v),
    );
  }

  Widget _buildSwipeSwitchVideoTile(BuildContext context, WidgetRef ref) {
    final enabled = ref.watch(swipeSwitchVideoProvider);
    return SwitchListTile(
      secondary: const Icon(Icons.swap_vert, color: Colors.blue),
      title: const Text('滑动切换视频'),
      subtitle: const Text('全屏播放时上下滑动切换上一个/下一个视频'),
      value: enabled,
      onChanged: (v) =>
          ref.read(swipeSwitchVideoProvider.notifier).setEnabled(v),
    );
  }

  Widget _buildDanmakuTile(BuildContext context, WidgetRef ref) {
    final enabled = ref.watch(danmakuEnabledProvider);
    return SwitchListTile(
      secondary: const Icon(Icons.subtitles, color: Colors.pink),
      title: const Text('弹幕'),
      subtitle: const Text('在视频上叠加显示弹幕（弹弹Play 弹幕源）'),
      value: enabled,
      // batch41-F3：由内存 StateProvider 改为持久化 Notifier，走 setEnabled 写 prefs
      onChanged: (v) => ref.read(danmakuEnabledProvider.notifier).setEnabled(v),
    );
  }

  void _showVideoFitPicker(
      BuildContext context, WidgetRef ref, VideoFitMode current) {
    final names = {
      VideoFitMode.fit: '自适应（推荐）',
      VideoFitMode.fill: '填充（裁剪）',
      VideoFitMode.stretch: '拉伸（变形）',
      VideoFitMode.sixteenNine: '16:9 固定比例',
      VideoFitMode.fourThree: '4:3 固定比例',
    };
    showDialog<Widget>(context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('画面缩放模式'),
        content: RadioGroup<VideoFitMode>(
          groupValue: current,
          onChanged: (v) {
            if (v != null) {
              ref.read(videoFitModeProvider.notifier).setMode(v);
            }
            Navigator.pop(ctx);
          },
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: VideoFitMode.values.map((m) {
              return RadioListTile<VideoFitMode>(
                value: m,
                title: Text(names[m] ?? ''),
              );
            }).toList(),
          ),
        ),
      ),
    );
  }

  void _showPlayerEnginePicker(
      BuildContext context, WidgetRef ref, PlayerEngine current) {
    showDialog<Widget>(context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('选择默认播放器'),
        content: RadioGroup<PlayerEngine>(
          groupValue: current,
          onChanged: (v) {
            if (v != null) {
              ref
                  .read(playerEngineSettingsProvider.notifier)
                  .setDefaultEngine(v);
            }
            Navigator.pop(ctx);
          },
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: PlayerEngine.values
                .where((e) => e != PlayerEngine.external)
                .map((e) {
              final names = {
                PlayerEngine.auto: '自动选择',
                PlayerEngine.exo: 'EXO（默认）',
                PlayerEngine.mpv: 'MPV（深度定制）',
                PlayerEngine.vlc: 'VLC（兼容兜底）',
              };
              return RadioListTile<PlayerEngine>(
                value: e,
                title: Text(names[e] ?? ''),
              );
            }).toList(),
          ),
        ),
      ),
    );
  }
}

// ==================== 库级辅助（batch41-F5 配套） ====================
// 说明：清除歌手元数据缓存对话框原为 extension _SettingsBuilders 成员，
// batch41-F5 新增的 _ArtistMetadataCacheTile（StatefulWidget）无法调用
// extension 成员，已提升为库顶层函数（同库作用域 extension 与 State 共用）。

/// 显示清除歌手元数据缓存对话框；清除成功返回 true（供 _ArtistMetadataCacheTile 刷新大小）
Future<bool> _showClearArtistMetadataDialog(
    BuildContext context, WidgetRef ref) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('清除歌手元数据缓存'),
      content: const Text('确定要清除所有歌手简介和头像缓存吗？清除后下次访问歌手时将重新从网络获取。'),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('取消'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(true),
          child: const Text('清除'),
        ),
      ],
    ),
  );

  if (result == true) {
    await ref.read(artistMetadataServiceProvider).clearAllCache();
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('歌手元数据缓存已清除'),
          duration: Duration(seconds: 2),
        ),
      );
    }
    return true;
  }
  return false;
}
