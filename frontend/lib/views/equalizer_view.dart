// 均衡器设置页（PRD #23）
//
// 开关 + 8 预设 + 10 段滑条（Android 真实 DSP，iOS 提示不支持）。

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../widgets/loading_state_card.dart';
import '../services/equalizer_service.dart';
import '../utils/constants.dart';

class EqualizerView extends ConsumerStatefulWidget {
  const EqualizerView({super.key});
  @override
  ConsumerState<EqualizerView> createState() => _EqualizerViewState();
}

class _EqualizerViewState extends ConsumerState<EqualizerView> {
  bool _inited = false;
  bool _available = false;
  bool _enabled = true;

  /// P3 修复（审查报告未闭合候选）：滑条拖动值本地化——此前 Slider.value 直接读
  /// equalizerService.levels（要等 setBand 异步落地才变），拖动时拇指每帧回弹、
  /// 不跟手。现在 onChanged 先 setState 本地值即时跟手，同时按顺序下发 setBand
  /// （MethodChannel 调用 FIFO 排队，不会乱序）。
  List<double> _levels = const [];

  List<double> _syncLevels() =>
      [for (final mb in equalizerService.levels) mb / 100.0];

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    final ok = await equalizerService.init();
    if (!mounted) return;
    setState(() {
      _available = ok;
      _inited = true;
      // 同步持久化的开关状态，避免重启后 UI 显示与实际生效状态不一致
      _enabled = equalizerService.enabled;
      _levels = _syncLevels();
    });
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('均衡器')),
      body: SafeArea(
        child: !_inited
            ? LoadingStateCard.generic()
            : !_available
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(kSpacingXxl),
                      child: Text(
                          '当前设备不支持硬件均衡器\n（需 Android AudioEffect，iOS 暂不支持）',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: scheme.onSurfaceVariant)),
                    ),
                  )
                : ListView(
                    padding: const EdgeInsets.all(kSpacingLg),
                    children: [
                      SwitchListTile(
                        title: const Text('启用均衡器'),
                        value: _enabled,
                        onChanged: (v) async {
                          await equalizerService.setEnabled(v);
                          if (!mounted) return;
                          setState(() => _enabled = v);
                        },
                      ),
                      const Divider(),
                      const Text('预设',
                          style: TextStyle(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      SizedBox(
                        height: 40,
                        child: ListView(
                          scrollDirection: Axis.horizontal,
                          children: eqPresets.keys.map((name) {
                            return Padding(
                              padding: const EdgeInsets.only(right: kSpacingSm),
                              child: ActionChip(
                                label: Text(name),
                                onPressed: _enabled
                                    ? () async {
                                        await equalizerService
                                            .applyPreset(eqPresets[name]!);
                                        if (!mounted) return;
                                        setState(() =>
                                            _levels = _syncLevels());
                                      }
                                    : null,
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('频段调节（mB）',
                              style: TextStyle(fontWeight: FontWeight.bold)),
                          TextButton.icon(
                            onPressed: _enabled
                                ? () async {
                                    await equalizerService
                                        .applyPreset(eqPresets['平直']!);
                                    if (!mounted) return;
                                    setState(() => _levels = _syncLevels());
                                  }
                                : null,
                            icon: const Icon(Icons.restore, size: 18),
                            label: const Text('恢复默认'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      ...List.generate(equalizerService.bands, (i) {
                        final freq = equalizerService.freqs[i];
                        final freqText = freq >= 1000
                            ? '${(freq / 1000).toStringAsFixed(1)}kHz'
                            : '${freq}Hz';
                        return Row(
                          children: [
                            SizedBox(
                              width: 56,
                              child: Text(freqText,
                                  style: const TextStyle(fontSize: 12)),
                            ),
                            Expanded(
                              child: Slider(
                                min: (equalizerService.minMb / 100).toDouble(),
                                max: (equalizerService.maxMb / 100).toDouble(),
                                value: _levels[i].clamp(
                                    (equalizerService.minMb / 100).toDouble(),
                                    (equalizerService.maxMb / 100)
                                        .toDouble()),
                                label:
                                    '${_levels[i].toStringAsFixed(1)}dB',
                                onChanged: _enabled
                                    ? (v) {
                                        setState(() => _levels[i] = v);
                                        // 即时跟手 + 顺序下发（MethodChannel FIFO）
                                        equalizerService.setBand(
                                            i, (v * 100).round());
                                      }
                                    : null,
                              ),
                            ),
                            SizedBox(
                              width: 40,
                              child: Text(
                                '${_levels[i].toStringAsFixed(1)}dB',
                                style: const TextStyle(fontSize: 12),
                              ),
                            ),
                          ],
                        );
                      }),
                    ],
                  ),
      ),
    );
  }
}
