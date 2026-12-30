import 'package:flutter/material.dart';

import '../core/pixel_theme.dart';

/// Flat pixel box: thick outline, optional hard drop-shadow and the grey
/// right/bottom "bevel" the video uses on buttons.
class PixelBox extends StatelessWidget {
  const PixelBox({
    super.key,
    required this.child,
    this.fill,
    this.borderColor,
    this.border = 2.5,
    this.shadow = 0,
    this.bevel,
    this.padding = EdgeInsets.zero,
  });

  final Widget child;
  final Color? fill;
  final Color? borderColor;
  final Color? bevel;
  final double border;
  final double shadow;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final c = context.px;
    final line = borderColor ?? c.line;
    return Container(
      decoration: BoxDecoration(
        color: fill ?? c.card,
        border: Border.all(color: line, width: border),
        boxShadow: shadow > 0
            ? [BoxShadow(color: line, offset: Offset(shadow, shadow), blurRadius: 0)]
            : null,
      ),
      child: CustomPaint(
        foregroundPainter: bevel == null ? null : _Bevel(bevel!),
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}

class _Bevel extends CustomPainter {
  _Bevel(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = color
      ..isAntiAlias = false;
    const t = 3.0;
    canvas.drawRect(Rect.fromLTWH(size.width - t, 0, t, size.height), p);
    canvas.drawRect(Rect.fromLTWH(0, size.height - t, size.width, t), p);
  }

  @override
  bool shouldRepaint(_Bevel o) => o.color != color;
}
