import 'package:flutter/material.dart';

import '../widgets/cat_strip.dart';
import '../widgets/nav_bar.dart';
import '../widgets/top_bar.dart';
import 'add_quest_screen.dart';
import 'calendar_screen.dart';
import 'home_screen.dart';
import 'notes_screen.dart';
import 'timer_screen.dart';

/// Top bar · tab content · wandering cat strip · nav bar.
class ShellScreen extends StatefulWidget {
  const ShellScreen({super.key});

  @override
  State<ShellScreen> createState() => _ShellScreenState();
}

class _ShellScreenState extends State<ShellScreen> {
  int _index = 0;

  void _go(int i) => setState(() => _index = i);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: Column(
        children: [
          const TopBar(),
          Expanded(
            // IndexedStack keeps the timer running while you switch tabs.
            child: IndexedStack(
              index: _index,
              children: [
                HomeScreen(onOpenTimer: () => _go(4)),
                const CalendarScreen(),
                AddQuestScreen(onSaved: () => _go(0)),
                const NotesScreen(),
                const TimerScreen(),
              ],
            ),
          ),
          const CatStrip(),
          NavBar(index: _index, onSelect: _go),
        ],
      ),
    );
  }
}
