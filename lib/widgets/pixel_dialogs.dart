import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../core/pixel_theme.dart';
import 'pixel_box.dart';
import 'pixel_sprite.dart';
import 'pixel_window.dart';

/// Modal ".exe" window. [actions] get the dialog's own context (for popping)
/// and are laid out side by side, like START / SNOOZE in the video.
Future<void> showPixelDialog(
  BuildContext context, {
  required String title,
  required Widget body,
  required List<Widget> Function(BuildContext ctx) actions,
}) {
  final c = context.px;
  return showDialog<void>(
    context: context,
    barrierColor: (c.dark ? Colors.black : c.line).withAlpha(150),
    builder: (ctx) {
      final buttons = actions(ctx);
      return Dialog(
        backgroundColor: Colors.transparent,
        elevation: 0,
        insetPadding: const EdgeInsets.fromLTRB(22, 22, 28, 22),
        child: PixelWindow(
          title: title,
          actions: [WinButton(Glyphs.close, onTap: () => Navigator.pop(ctx))],
          padding: const EdgeInsets.fromLTRB(16, 18, 16, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              body,
              const SizedBox(height: 18),
              Row(
                children: [
                  for (var i = 0; i < buttons.length; i++) ...[
                    if (i > 0) const SizedBox(width: 10),
                    Expanded(child: buttons[i]),
                  ],
                ],
              ),
            ],
          ),
        ),
      );
    },
  );
}

/// Mint "QUEST CLEAR!" banner that drops in at the top, with a confetti burst.
void showPixelToast(BuildContext context, String message,
    {bool celebrate = false, bool star = false}) {
  final overlay = Overlay.of(context);
  late OverlayEntry entry;
  entry = OverlayEntry(
    builder: (_) => _ToastLayer(
      message: message,
      celebrate: celebrate,
      star: star,
      onDone: () => entry.remove(),
    ),
  );
  overlay.insert(entry);
}

class _ToastLayer extends StatefulWidget {
  const _ToastLayer({
    required this.message,
    required this.celebrate,
    required this.star,
    required this.onDone,
  });
  final String message;
  final bool celebrate, star;
  final VoidCallback onDone;

  @override
  State<_ToastLayer> createState() => _ToastLayerState();
}

class _ToastLayerState extends State<_ToastLayer> with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 2000))
        ..forward().whenComplete(widget.onDone);

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.px;
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _ctrl,
        builder: (context, _) {
          final t = _ctrl.value;
          final enter = Curves.easeOutBack.transform(math.min(1.0, t / 0.15));
          final exit = t > 0.85 ? (1 - (t - 0.85) / 0.15) : 1.0;
          return Stack(
            children: [
              if (widget.celebrate)
                Positioned.fill(child: CustomPaint(painter: _Confetti(t, c))),
              Positioned(
                top: 64,
                left: 0,
                right: 0,
                child: Opacity(
                  opacity: exit.clamp(0.0, 1.0).toDouble(),
                  child: Transform.translate(
                    offset: Offset(0, -24 * (1 - enter)),
                    child: Center(
                      child: PixelBox(
                        fill: c.mint,
                        shadow: 4,
                        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 11),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(widget.message,
                                style: PixelText.vt(c.onBright, size: 25)),
                            if (widget.star) ...[
                              const SizedBox(width: 8),
                              PixelGlyph(Glyphs.star, c.onBright, pixel: 2),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _Confetti extends CustomPainter {
  _Confetti(this.t, this.c);
  final double t;
  final PixelColors c;

  @override
  void paint(Canvas canvas, Size size) {
    final rnd = math.Random(5);
    final origin = Offset(size.width * 0.2, 120);
    final p = Paint()..isAntiAlias = false;
    final prog = math.min(1.0, t / 0.7);
    for (var i = 0; i < 26; i++) {
      final ang = -math.pi * (0.2 + rnd.nextDouble() * 1.1);
      final speed = 60 + rnd.nextDouble() * 150;
      final pos = origin +
          Offset(math.cos(ang) * speed * prog, math.sin(ang) * speed * prog + 90 * prog * prog);
      final alpha = (255 * (1 - prog)).round().clamp(0, 255).toInt();
      final kind = i % 3;
      final col = (i % 2 == 0 ? c.pink : c.lilac).withAlpha(alpha);
      p.color = col;
      canvas.save();
      canvas.translate(pos.dx, pos.dy);
      if (kind == 0) {
        canvas.rotate(math.pi / 4);
        canvas.drawRect(const Rect.fromLTWH(-5, -5, 10, 10), p);
      } else if (kind == 1) {
        canvas.drawRect(const Rect.fromLTWH(-2, -6, 4, 12), p);
        canvas.drawRect(const Rect.fromLTWH(-6, -2, 12, 4), p);
      } else {
        canvas.drawRect(const Rect.fromLTWH(-6, -4, 5, 5), p);
        canvas.drawRect(const Rect.fromLTWH(1, -4, 5, 5), p);
        canvas.drawRect(const Rect.fromLTWH(-5, 1, 10, 4), p);
        canvas.drawRect(const Rect.fromLTWH(-2, 5, 4, 3), p);
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_Confetti o) => o.t != t;
}
