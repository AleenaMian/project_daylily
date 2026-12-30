import 'package:flutter/material.dart';

import '../core/pixel_theme.dart';

class AppFrame extends StatelessWidget {
  const AppFrame({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final c = context.px;

    return ColoredBox(
      color: c.screen,
      child: Stack(
        fit: StackFit.expand,
        children: [
          child,
          const Positioned.fill(
            child: _Scanlines(),
          ),
        ],
      ),
    );
  }
}

class _Scanlines extends StatelessWidget {
  const _Scanlines();

  @override
  Widget build(BuildContext context) {
    final dark = context.px.dark;

    return IgnorePointer(
      child: RepaintBoundary(
        child: CustomPaint(
          painter: _ScanPainter(dark ? 22 : 14, dark),
        ),
      ),
    );
  }
}

class _ScanPainter extends CustomPainter {
  _ScanPainter(this.alpha, this.dark);

  final int alpha;
  final bool dark;

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = (dark
              ? Colors.black
              : const Color(0xFF3A1D5C))
          .withAlpha(alpha)
      ..isAntiAlias = false;

    for (double y = 0; y < size.height; y += 4) {
      canvas.drawRect(
        Rect.fromLTWH(0, y, size.width, 2),
        p,
      );
    }
  }

  @override
  bool shouldRepaint(_ScanPainter o) =>
      o.alpha != alpha || o.dark != dark;
}