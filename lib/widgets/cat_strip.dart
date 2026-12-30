import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../core/pixel_theme.dart';
import 'pixel_sprite.dart';

/// The dashed strip above the nav bar where the cat wanders back and forth.
class CatStrip extends StatefulWidget {
  const CatStrip({super.key});

  @override
  State<CatStrip> createState() => _CatStripState();
}

class _CatStripState extends State<CatStrip> {
  static const _catW = 45.0;
  final _rnd = math.Random();
  Timer? _t;
  double _x = 120;
  int _dir = 1;
  int _pause = 0;
  int _tick = 0;

  @override
  void initState() {
    super.initState();
    _t = Timer.periodic(const Duration(milliseconds: 90), (_) {
      if (!mounted) return;
      final w = (context.size?.width ?? 300) - _catW - 16;
      setState(() {
        _tick++;
        if (_pause > 0) {
          _pause--;
          return;
        }
        _x += _dir * 3;
        if (_x <= 8) {
          _x = 8;
          _dir = 1;
        } else if (_x >= w) {
          _x = w;
          _dir = -1;
        }
        if (_rnd.nextInt(60) == 0) _dir = -_dir;
        if (_rnd.nextInt(45) == 0) _pause = 8 + _rnd.nextInt(18);
      });
    });
  }

  @override
  void dispose() {
    _t?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.px;
    final bob = (_pause == 0 && (_tick ~/ 3).isEven) ? -2.0 : 0.0;
    return SizedBox(
      height: 70,
      child: Stack(
        children: [
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: CustomPaint(
              size: const Size(double.infinity, 2),
              painter: _Dashes(c.bevel),
            ),
          ),
          Positioned(
            left: _x,
            top: 15 + bob,
            child: PixelCat(flip: _dir < 0),
          ),
        ],
      ),
    );
  }
}

class _Dashes extends CustomPainter {
  _Dashes(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = color
      ..isAntiAlias = false;
    for (double x = 0; x < size.width; x += 10) {
      canvas.drawRect(Rect.fromLTWH(x, 0, 6, 2), p);
    }
  }

  @override
  bool shouldRepaint(_Dashes o) => o.color != color;
}
