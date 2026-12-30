import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'controllers/auth_controller.dart';
import 'controllers/game_controller.dart';
import 'controllers/theme_controller.dart';
import 'core/pixel_theme.dart';
import 'screens/start_screen.dart';
import 'services/auth_service.dart';
import 'services/firestore_service.dart';
import 'widgets/app_frame.dart';

class SproutApp extends StatelessWidget {
  const SproutApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<AuthService>(create: (_) => AuthService()),
        Provider<FirestoreService>(create: (_) => FirestoreService()),
        ChangeNotifierProvider<ThemeController>(create: (_) => ThemeController()),
        ChangeNotifierProvider<AuthController>(
          create: (c) => AuthController(c.read<AuthService>()),
        ),
        ChangeNotifierProxyProvider<AuthController, GameController>(
          create: (c) => GameController(c.read<FirestoreService>()),
          update: (_, auth, game) => game!..bindUser(auth.user),
        ),
      ],
      child: Consumer<ThemeController>(
        builder: (context, theme, _) {
          return MaterialApp(
            title: 'Sprout Study',
            debugShowCheckedModeBanner: false,
            theme: buildPixelTheme(theme.dark),
            builder: (context, child) => AppFrame(child: child ?? const SizedBox.shrink()),
            home: const StartScreen(),
          );
        },
      ),
    );
  }
}
