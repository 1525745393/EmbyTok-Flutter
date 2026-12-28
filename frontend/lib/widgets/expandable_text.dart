// 可折叠文本：超过 maxLines 时显示展开/收起按钮，未溢出不显示按钮
// 供人员详情、影片详情等简介区复用

import 'package:flutter/material.dart';

/// 可折叠文本组件：自动检测文本是否溢出，仅在溢出时提供展开/收起入口
class ExpandableText extends StatefulWidget {
  const ExpandableText({
    super.key,
    required this.text,
    this.maxLines = 6,
    required this.style,
  });

  final String text;
  final int maxLines;
  final TextStyle style;

  @override
  State<ExpandableText> createState() => _ExpandableTextState();
}

class _ExpandableTextState extends State<ExpandableText> {
  bool _isExpanded = false;
  bool _hasOverflow = false;
  final GlobalKey _textKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    // 异步检查文本是否溢出
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkOverflow();
    });
  }

  void _checkOverflow() {
    final renderObject =
        _textKey.currentContext?.findRenderObject() as RenderBox?;
    if (renderObject != null) {
      final textPainter = TextPainter(
        text: TextSpan(text: widget.text, style: widget.style),
        maxLines: widget.maxLines,
        textDirection: TextDirection.ltr,
      )..layout(maxWidth: renderObject.size.width);
      if (!mounted) return;
      setState(() {
        _hasOverflow = textPainter.didExceedMaxLines;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.text,
          key: _textKey,
          style: widget.style,
          maxLines: _isExpanded ? null : widget.maxLines,
          overflow: _isExpanded ? TextOverflow.visible : TextOverflow.ellipsis,
        ),
        if (_hasOverflow) ...[
          const SizedBox(height: 8),
          TextButton(
            onPressed: () {
              setState(() {
                _isExpanded = !_isExpanded;
              });
            },
            style: TextButton.styleFrom(
              padding: EdgeInsets.zero,
              minimumSize: const Size(48, 24),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: Text(
              _isExpanded ? '收起' : '展开',
              style: TextStyle(
                color: scheme.primary,
                fontSize: 12,
              ),
            ),
          ),
        ],
      ],
    );
  }
}
