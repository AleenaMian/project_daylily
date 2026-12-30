import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../controllers/auth_controller.dart';
import '../core/pixel_theme.dart';
import '../widgets/blink.dart';
import '../widgets/pixel_sprite.dart';
import 'login_screen.dart';
import 'shell_screen.dart';

/// Login when signed out, the game when signed in.
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthController>();
    if (!auth.ready) {
      final c = context.px;
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const PixelCat(pixel: 6),
              const SizedBox(height: 22),
              Blink(child: Text('LOADING...', style: PixelText.press(c.pink, size: 9))),
            ],
          ),
        ),
      );
    }
    return auth.user == null ? const LoginScreen() : const ShellScreen();
  }
}
