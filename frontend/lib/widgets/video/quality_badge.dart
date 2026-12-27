import 'package:flutter/material.dart';

/// 分辨率标签：≥2160 显示 4K（琥珀色），≥1080 显示 HD（蓝色）；其余不渲染。
///
/// [dense] 为列表行紧凑样式（更小字号/内边距），网格卡片用默认样式。
class QualityBadge extends StatelessWidget {
  const QualityBadge({super.key, this.videoHeight, this.dense = false});

  final int? videoHeight;
  final bool dense;

  @override
  Widget build(BuildContext context) {
    if (videoHeight == null || videoHeight! < 1080) {
      return const SizedBox.shrink();
    }
    final is4k = videoHeight! >= 2160;
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: dense ? 3 : 4,
        vertical: dense ? 0.5 : 1,
      ),
      decoration: BoxDecoration(
        color: is4k ? Colors.amber[700] : Colors.blue,
        borderRadius: BorderRadius.circular(dense ? 2 : 3),
      ),
      child: Text(
        is4k ? '4K' : 'HD',
        style: TextStyle(
          color: Colors.white,
          fontSize: dense ? 8 : 11,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
