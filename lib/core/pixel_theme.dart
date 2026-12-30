import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Colours sampled from the reference video (day + night).
@immutable
class PixelColors extends ThemeExtension<PixelColors> {
  const PixelColors({
    required this.dark,
    required this.screen,
    required this.card,
    required this.field,
    required this.line,
    required this.text,
    required this.muted,
    required this.pink,
    required this.lilac,
    required this.mint,
    required this.bevel,
    required this.blue,
    required this.titleA,
    required this.titleB,
    required this.navBar,
    required this.navButton,
    required this.headShadow,
    required this.outerTop,
    required this.outerMid,
    required this.outerBottom,
    required this.onBright,
  });

  final bool dark;
  final Color screen, card, field, line, text, muted, pink, lilac, mint;
  final Color bevel, blue, titleA, titleB, navBar, navButton, headShadow;
  final Color outerTop, outerMid, outerBottom, onBright;

  static const day = PixelColors(
    dark: false,
    screen: Color(0xFFFEF6FC),
    card: Color(0xFFFEF6FC),
    field: Color(0xFFFFFFFF),
    line: Color(0xFF2A1D4D),
    text: Color(0xFF2A1D4D),
    muted: Color(0xFF8B82AE),
    pink: Color(0xFFEE3898),
    lilac: Color(0xFFD6C0FD),
    mint: Color(0xFFA8F0C8),
    bevel: Color(0xFF8C83AB),
    blue: Color(0xFF3B3FC4),
    titleA: Color(0xFFEE3898),
    titleB: Color(0xFFDAAFEE),
    navBar: Color(0xFFD6C0FD),
    navButton: Color(0xFFFEF6FC),
    headShadow: Color(0xFFC9B6F5),
    outerTop: Color(0xFFBFD2F3),
    outerMid: Color(0xFFD7C8E9),
    outerBottom: Color(0xFFF0BFE0),
    onBright: Color(0xFF2A1D4D),
  );

  static const night = PixelColors(
    dark: true,
    screen: Color(0xFF211243),
    card: Color(0xFF251345),
    field: Color(0xFF1A0E3A),
    line: Color(0xFFE9DDFF),
    text: Color(0xFFF4ECFF),
    muted: Color(0xFF7A6DB0),
    pink: Color(0xFFF032D6),
    lilac: Color(0xFF3B2C78),
    mint: Color(0xFF3AE9A0),
    bevel: Color(0xFF5B4A99),
    blue: Color(0xFFA9A0FF),
    titleA: Color(0xFFEE30D0),
    titleB: Color(0xFF4D2177),
    navBar: Color(0xFF341F66),
    navButton: Color(0xFF231143),
    headShadow: Color(0xFF5A2A8A),
    outerTop: Color(0xFF1A0831),
    outerMid: Color(0xFF24093F),
    outerBottom: Color(0xFF300A49),
    onBright: Color(0xFF1B0F3A),
  );

  @override
  PixelColors copyWith() => this;

  @override
  PixelColors lerp(ThemeExtension<PixelColors>? other, double t) {
    if (other is! PixelColors) return this;
    return t < 0.5 ? this : other;
  }
}

extension PixelContext on BuildContext {
  PixelColors get px => Theme.of(this).extension<PixelColors>()!;
}

class PixelText {
  /// Chunky arcade font: headings, window titles, digits, tiny labels.
  static TextStyle press(Color color, {double size = 8, double spacing = 0.8}) =>
      GoogleFonts.pressStart2p(
          fontSize: size, color: color, letterSpacing: spacing, height: 1.4);

  /// Body font used everywhere else (matches the video's mono pixel text).
  static TextStyle vt(Color color, {double size = 20}) =>
      GoogleFonts.vt323(fontSize: size, color: color, height: 1.05);

  /// Pink page heading with the lilac drop shadow.
  static TextStyle heading(PixelColors c, {double size = 9.5}) =>
      press(c.pink, size: size, spacing: 1.6)
          .copyWith(shadows: [Shadow(color: c.headShadow, offset: const Offset(2, 2))]);
}

ThemeData buildPixelTheme(bool dark) {
  final c = dark ? PixelColors.night : PixelColors.day;
  final brightness = dark ? Brightness.dark : Brightness.light;
  final scheme = ColorScheme.fromSeed(seedColor: c.pink, brightness: brightness)
      .copyWith(primary: c.pink, onPrimary: Colors.white, surface: c.card, onSurface: c.text);
  final base = ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: Colors.transparent,
    canvasColor: c.card,
    extensions: [c],
    scrollbarTheme: ScrollbarThemeData(
      thumbColor: WidgetStatePropertyAll(c.pink),
      thickness: const WidgetStatePropertyAll(8),
      radius: Radius.zero,
      thumbVisibility: const WidgetStatePropertyAll(true),
    ),
  );
  return base.copyWith(
    textTheme: GoogleFonts.vt323TextTheme(base.textTheme)
        .apply(bodyColor: c.text, displayColor: c.text),
  );
}
