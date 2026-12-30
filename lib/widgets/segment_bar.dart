import 'package:flutter/material.dart';

import '../core/pixel_theme.dart';

/// Row of separate boxed segments (progress.exe bar, timer blocks).
class SegmentBar extends StatelessWidget {
  const SegmentBar({
    super.key,
    required this.total,
    required this.filled,
    this.height = 24,
    this.gap = 4,
  });

  final int total;
  final int filled;
  final double height;
  final double gap;

  @override
  Widget build(BuildContext context) {
    final c = context.px;
    return Row(
      children: [
        for (var i = 0; i < total; i++)
          Expanded(
            child: Container(
              height: height,
              margin: EdgeInsets.only(right: i == total - 1 ? 0 : gap),
              decoration: BoxDecoration(
                color: i < filled ? c.pink : c.lilac,
                border: Border.all(color: c.line, width: 1.8),
              ),
            ),
          ),
      ],
    );
  }
}
