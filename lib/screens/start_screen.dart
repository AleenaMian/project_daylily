import 'package:flutter/material.dart';

import '../core/pixel_theme.dart';
import '../widgets/blink.dart';
import '../widgets/pixel_button.dart';
import '../widgets/pixel_sprite.dart';
import '../widgets/pixel_window.dart';
import 'auth_gate.dart';

/// Title screen: START GAME + STUDY button.
class StartScreen extends StatelessWidget {
  const StartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.px;
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 24, 30, 24),
          child: PixelWindow(
            title: 'DAYLILY_STUDY.EXE',
            padding: const EdgeInsets.fromLTRB(20, 34, 20, 28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Center(child: PixelCat(pixel: 8)),
                const SizedBox(height: 30),
                Center(
                  child: Text('START GAME',
                      style: PixelText.press(c.pink, size: 17, spacing: 1.5).copyWith(
                          shadows: [Shadow(color: c.headShadow, offset: const Offset(3, 3))])),
                ),
                const SizedBox(height: 12),
                Center(
                  child: Text('daylily study', style: PixelText.vt(c.muted, size: 24)),
                ),
                const SizedBox(height: 32),
                PixelButton(
                  label: 'STUDY',
                  expand: true,
                  fill: c.pink,
                  pixelFont: true,
                  fontSize: 10,
                  vertical: 15,
                  onPressed: () => Navigator.of(context).pushReplacement(
                    MaterialPageRoute(builder: (_) => const AuthGate()),
                  ),
                ),
                const SizedBox(height: 20),
                Center(
                  child: Blink(
                    child: Text('press study to begin_', style: PixelText.vt(c.muted, size: 19)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
