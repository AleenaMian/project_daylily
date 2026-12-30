# project_daylily

A new Flutter project.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Learn Flutter](https://docs.flutter.dev/get-started/learn-flutter)
- [Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Flutter learning resources](https://docs.flutter.dev/reference/learning-resources)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.

/*import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../core/pixel_theme.dart';

/// The "phone in a pastel desktop" look from the video: gradient wallpaper
/// with floating sparkles, a thick rounded frame with a hard shadow, and CRT
/// scan-lines over the screen.
class AppFrame extends StatelessWidget {
  const AppFrame({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final c = context.px;
    final mq = MediaQuery.of(context);
    final pad = mq.padding;
    final keyboard = mq.viewInsets.bottom;

    return Stack(
      children: [
        Positioned.fill(child: CustomPaint(painter: _Wallpaper(c))),
        Padding(
          padding: EdgeInsets.fromLTRB(
            10 + pad.left,
            10 + pad.top,
            18 + pad.right,
            math.max(18 + pad.bottom, keyboard + 8),
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440, maxHeight: 900),
              child: Container(
                decoration: BoxDecoration(
                  color: c.screen,
                  borderRadius: BorderRadius.circular(26),
                  border: Border.all(color: c.line, width: 4),
                  boxShadow: [
                    BoxShadow(color: c.line, offset: const Offset(7, 7), blurRadius: 0),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(22),
                  child: MediaQuery(
                    data: mq.copyWith(
                      padding: EdgeInsets.zero,
                      viewPadding: EdgeInsets.zero,
                      viewInsets: EdgeInsets.zero,
                    ),
                    child: Stack(
                      children: [
                        Positioned.fill(child: child),
                        const Positioned.fill(child: _Scanlines()),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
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
        child: CustomPaint(painter: _ScanPainter(dark ? 22 : 14, dark)),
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
      ..color = (dark ? Colors.black : const Color(0xFF3A1D5C)).withAlpha(alpha)
      ..isAntiAlias = false;
    for (double y = 0; y < size.height; y += 4) {
      canvas.drawRect(Rect.fromLTWH(0, y, size.width, 2), p);
    }
  }

  @override
  bool shouldRepaint(_ScanPainter o) => o.alpha != alpha || o.dark != dark;
}

class _Wallpaper extends CustomPainter {
  _Wallpaper(this.c);
  final PixelColors c;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [c.outerTop, c.outerMid, c.outerBottom],
        ).createShader(rect),
    );

    final rnd = math.Random(21);
    final p = Paint()..isAntiAlias = false;
    final pinkA = c.pink.withAlpha(c.dark ? 120 : 170);
    final lilacA = (c.dark ? const Color(0xFF8A5CF0) : const Color(0xFFD6C0FD)).withAlpha(c.dark ? 110 : 200);
    final whiteA = Colors.white.withAlpha(c.dark ? 30 : 140);

    // floating diamonds
    for (var i = 0; i < 14; i++) {
      final s = 8 + rnd.nextInt(10).toDouble();
      canvas.save();
      canvas.translate(rnd.nextDouble() * size.width, rnd.nextDouble() * size.height);
      canvas.rotate(math.pi / 4);
      p.color = i % 3 == 0 ? pinkA : lilacA;
      canvas.drawRect(Rect.fromLTWH(-s / 2, -s / 2, s, s), p);
      canvas.restore();
    }
    // sparkles
    for (var i = 0; i < 10; i++) {
      final x = (rnd.nextDouble() * size.width / 4).floor() * 4.0;
      final y = (rnd.nextDouble() * size.height / 4).floor() * 4.0;
      p.color = i.isEven ? pinkA : Colors.white.withAlpha(c.dark ? 90 : 220);
      canvas.drawRect(Rect.fromLTWH(x, y, 4, 4), p);
      canvas.drawRect(Rect.fromLTWH(x - 4, y, 4, 4), p);
      canvas.drawRect(Rect.fromLTWH(x + 4, y, 4, 4), p);
      canvas.drawRect(Rect.fromLTWH(x, y - 4, 4, 4), p);
      canvas.drawRect(Rect.fromLTWH(x, y + 4, 4, 4), p);
    }
    // pixel hearts
    const heart = ['.X.X.', 'XXXXX', 'XXXXX', '.XXX.', '..X..'];
    p.color = pinkA;
    for (var i = 0; i < 5; i++) {
      final hx = rnd.nextDouble() * size.width;
      final hy = rnd.nextDouble() * size.height;
      for (var r = 0; r < heart.length; r++) {
        for (var col = 0; col < heart[r].length; col++) {
          if (heart[r][col] == 'X') {
            canvas.drawRect(Rect.fromLTWH(hx + col * 3, hy + r * 3, 3, 3), p);
          }
        }
      }
    }
    // blocky clouds near the edges
    p.color = whiteA;
    for (var i = 0; i < 6; i++) {
      final left = i.isEven;
      final w = 22 + rnd.nextInt(26).toDouble();
      canvas.drawRect(
        Rect.fromLTWH(left ? -4 : size.width - w + 4, rnd.nextDouble() * size.height, w, 30 + rnd.nextInt(30).toDouble()),
        p,
      );
    }
  }

  @override
  bool shouldRepaint(_Wallpaper o) => o.c.dark != c.dark;
}
*/
