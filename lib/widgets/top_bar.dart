import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../controllers/auth_controller.dart';
import '../controllers/game_controller.dart';
import '../controllers/theme_controller.dart';
import '../core/pixel_theme.dart';
import '../core/utils.dart';
import 'pixel_box.dart';
import 'pixel_button.dart';
import 'pixel_dialogs.dart';
import 'pixel_sprite.dart';

/// "9:41      LV2 ★ 130XP      [☾]"
class TopBar extends StatefulWidget {
  const TopBar({super.key});

  @override
  State<TopBar> createState() => _TopBarState();
}

class _TopBarState extends State<TopBar> {
  Timer? _t;
  DateTime _now = DateTime.now();

  @override
  void initState() {
    super.initState();
    _t = Timer.periodic(const Duration(seconds: 20), (_) {
      if (mounted) setState(() => _now = DateTime.now());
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
    final profile = context.watch<GameController>().profile;
    final theme = context.watch<ThemeController>();

    return Padding(
      padding: const EdgeInsets.fromLTRB(22, 16, 20, 4),
      child: Row(
        children: [
          Text(fmtClock(_now), style: PixelText.press(c.text, size: 8, spacing: 0.5)),
          Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => _playerDialog(context),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('LV${profile.level}', style: PixelText.vt(c.text, size: 21)),
                  const SizedBox(width: 6),
                  PixelGlyph(Glyphs.star, c.text, pixel: 1.9),
                  const SizedBox(width: 6),
                  Text('${profile.xp}XP', style: PixelText.vt(c.text, size: 21)),
                ],
              ),
            ),
          ),
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: theme.toggle,
            child: PixelBox(
              shadow: 2.5,
              padding: const EdgeInsets.all(5),
              child: Icon(theme.dark ? Icons.wb_sunny_outlined : Icons.dark_mode_outlined,
                  size: 19, color: c.text),
            ),
          ),
        ],
      ),
    );
  }

  void _playerDialog(BuildContext context) {
    final c = context.px;
    final profile = context.read<GameController>().profile;
    final auth = context.read<AuthController>();
    showPixelDialog(
      context,
      title: 'PLAYER.EXE',
      body: Column(
        children: [
          const PixelCat(pixel: 5.5),
          const SizedBox(height: 14),
          Text(profile.name.toUpperCase(), style: PixelText.press(c.pink, size: 9)),
          const SizedBox(height: 8),
          Text('Level ${profile.level} · ${profile.xp} XP',
              style: PixelText.vt(c.muted, size: 21)),
        ],
      ),
      actions: (ctx) => [
        PixelButton(
          label: 'SIGN OUT',
          expand: true,
          onPressed: () {
            Navigator.pop(ctx);
            auth.signOut();
          },
        ),
        PixelButton(label: 'CLOSE', expand: true, onPressed: () => Navigator.pop(ctx)),
      ],
    );
  }
}
