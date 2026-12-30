import 'package:flutter/material.dart';

/// Draws a sprite from rows of characters ('.' = transparent).
class PixelSprite extends StatelessWidget {
  const PixelSprite({super.key, required this.rows, required this.palette, this.pixel = 4});

  final List<String> rows;
  final Map<String, Color> palette;
  final double pixel;

  @override
  Widget build(BuildContext context) => SizedBox(
        width: rows.first.length * pixel,
        height: rows.length * pixel,
        child: CustomPaint(painter: _SpritePainter(rows, palette, pixel)),
      );
}

class _SpritePainter extends CustomPainter {
  _SpritePainter(this.rows, this.palette, this.pixel);
  final List<String> rows;
  final Map<String, Color> palette;
  final double pixel;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..isAntiAlias = false;
    for (var y = 0; y < rows.length; y++) {
      for (var x = 0; x < rows[y].length; x++) {
        final color = palette[rows[y][x]];
        if (color == null) continue;
        paint.color = color;
        canvas.drawRect(Rect.fromLTWH(x * pixel, y * pixel, pixel + 0.4, pixel + 0.4), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_SpritePainter o) => o.rows != rows || o.pixel != pixel;
}

/// One-colour pixel icon ('X' = filled).
class PixelGlyph extends StatelessWidget {
  const PixelGlyph(this.rows, this.color, {super.key, this.pixel = 3});
  final List<String> rows;
  final Color color;
  final double pixel;

  @override
  Widget build(BuildContext context) =>
      PixelSprite(rows: rows, palette: {'X': color}, pixel: pixel);
}

class Glyphs {
  static const heart = ['.XX.XX.', 'XXXXXXX', 'XXXXXXX', '.XXXXX.', '..XXX..', '...X...'];
  static const star = [
    '....X....',
    '....X....',
    '...XXX...',
    'XXXXXXXXX',
    '.XXXXXXX.',
    '..XXXXX..',
    '..XXXXX..',
    '.XXX.XXX.',
    '.XX...XX.',
  ];
  static const check = ['......X', '.....XX', 'X...XX.', 'XX.XX..', '.XXX...', '..X....'];
  static const play = ['X....', 'XX...', 'XXX..', 'XXXX.', 'XXX..', 'XX...', 'X....'];
  static const pause = ['XX.XX', 'XX.XX', 'XX.XX', 'XX.XX', 'XX.XX', 'XX.XX'];
  static const minimize = ['.....', '.....', '.....', 'XXXXX', 'XXXXX'];
  static const close = ['X...X', '.X.X.', '..X..', '.X.X.', 'X...X'];
  static const prev = ['...X', '..XX', '.XXX', 'XXXX', '.XXX', '..XX', '...X'];
  static const next = ['X...', 'XX..', 'XXX.', 'XXXX', 'XXX.', 'XX..', 'X...'];
}

/// The study cat, copied from the video (10x10 sprite).
class Sprites {
  static const cat = [
    'DD......DD',
    'DPD....DPD',
    'DOODDDDOOD',
    'DOOOOOOOOD',
    'DODOOOODOD',
    'DOOOPPOOOD',
    '.DOLLLLOD.',
    '.DOOOOOOD.',
    '..DDDDDD..',
    '.DD....DD.',
  ];
  static const catPalette = {
    'D': Color(0xFF281E4B),
    'O': Color(0xFFF4B26A),
    'L': Color(0xFFFFF1D6),
    'P': Color(0xFFF08AC4),
  };
}

class PixelCat extends StatelessWidget {
  const PixelCat({super.key, this.pixel = 4.5, this.flip = false});
  final double pixel;
  final bool flip;

  @override
  Widget build(BuildContext context) => Transform.flip(
        flipX: flip,
        child: PixelSprite(rows: Sprites.cat, palette: Sprites.catPalette, pixel: pixel),
      );
}

/// Warning triangle with "!" (pink outline) used in dialogs.
class WarnIcon extends StatelessWidget {
  const WarnIcon({super.key, required this.color, this.size = 44});
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) =>
      SizedBox(width: size, height: size * 0.9, child: CustomPaint(painter: _WarnPainter(color)));
}

class _WarnPainter extends CustomPainter {
  _WarnPainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size s) {
    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.5
      ..strokeJoin = StrokeJoin.miter
      ..isAntiAlias = false;
    final path = Path()
      ..moveTo(s.width / 2, 2)
      ..lineTo(s.width - 2, s.height - 2)
      ..lineTo(2, s.height - 2)
      ..close();
    canvas.drawPath(path, stroke);
    final fill = Paint()
      ..color = color
      ..isAntiAlias = false;
    final cx = s.width / 2;
    canvas.drawRect(Rect.fromLTWH(cx - 2, s.height * 0.38, 4, s.height * 0.28), fill);
    canvas.drawRect(Rect.fromLTWH(cx - 2, s.height * 0.74, 4, 4), fill);
  }

  @override
  bool shouldRepaint(_WarnPainter o) => o.color != color;
}
