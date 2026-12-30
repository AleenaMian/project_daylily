import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'app.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  } catch (e) {
    runApp(_SetupNeeded(error: e.toString()));
    return;
  }
  runApp(const SproutApp());
}

/// Friendly screen shown until `flutterfire configure` has been run.
class _SetupNeeded extends StatelessWidget {
  const _SetupNeeded({required this.error});
  final String error;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        backgroundColor: const Color(0xFFFBF0D2),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('FIREBASE NOT CONNECTED',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 16),
                const Text('Run these in the project folder, then restart the app:'),
                const SizedBox(height: 8),
                const SelectableText('dart pub global activate flutterfire_cli\nflutterfire configure',
                    style: TextStyle(fontFamily: 'monospace')),
                const SizedBox(height: 16),
                Text(error, style: const TextStyle(fontSize: 12, color: Colors.black54)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
