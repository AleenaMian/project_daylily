import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../controllers/game_controller.dart';
import '../core/pixel_theme.dart';
import '../core/utils.dart';
import '../models/quest.dart';
import '../widgets/pixel_button.dart';
import '../widgets/pixel_dialogs.dart';
import '../widgets/pixel_input.dart';
import '../widgets/pixel_scroll.dart';
import '../widgets/pixel_sprite.dart';
import '../widgets/pixel_window.dart';
import '../widgets/quest_tile.dart';
import '../widgets/segment_bar.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.onOpenTimer});
  final VoidCallback onOpenTimer;

  @override
  Widget build(BuildContext context) {
    final c = context.px;
    final game = context.watch<GameController>();
    final now = DateTime.now();

    final today = game.quests.where((q) => sameDay(q.due, now)).toList();
    final overdue = game.quests
        .where((q) => !q.done && q.due.isBefore(startOfDay(now)))
        .toList();
    final upcoming = game.quests
        .where((q) => !q.done && q.due.isAfter(endOfDay(now)))
        .take(5)
        .toList();
    final total = today.length;
    final cleared = today.where((q) => q.done).length;
    final pct = total == 0 ? 0 : (cleared / total * 100).round();

    _maybeWarn(context, game, now);

    return PixelScroll(
      children: [
        Text.rich(
          TextSpan(children: [
            TextSpan(text: 'HELLO ${game.profile.name.toUpperCase()} '),
            WidgetSpan(
              alignment: PlaceholderAlignment.middle,
              child: PixelGlyph(Glyphs.heart, c.pink, pixel: 2),
            ),
          ]),
          style: PixelText.heading(c),
        ),
        const SizedBox(height: 18),
        PixelWindow(
          title: 'PROGRESS.EXE',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const SectionLabel('TODAY'),
                  const Spacer(),
                  Text('$pct%', style: PixelText.press(c.pink, size: 6.5, spacing: 1)),
                ],
              ),
              const SizedBox(height: 12),
              SegmentBar(total: total == 0 ? 4 : total, filled: cleared),
              const SizedBox(height: 12),
              Text('$cleared of $total quests cleared',
                  style: PixelText.vt(c.text, size: 21)),
            ],
          ),
        ),
        const SizedBox(height: 26),
        const SectionLabel("TODAY'S QUESTS"),
        const SizedBox(height: 14),
        if (today.isEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: Text('No quests today. Tap +QUEST to plant one.',
                style: PixelText.vt(c.muted, size: 21)),
          )
        else
          for (final q in today) QuestTile(quest: q),
        if (overdue.isNotEmpty) ...[
          const SizedBox(height: 10),
          const SectionLabel('OVERDUE'),
          const SizedBox(height: 14),
          for (final q in overdue) QuestTile(quest: q),
        ],
        if (upcoming.isNotEmpty) ...[
          const SizedBox(height: 10),
          const SectionLabel('UPCOMING'),
          const SizedBox(height: 14),
          for (final q in upcoming) QuestTile(quest: q),
        ],
      ],
    );
  }

  /// One-time "SYSTEM WARNING" if something is due within 24h (like the video).
  void _maybeWarn(BuildContext context, GameController game, DateTime now) {
    if (game.warned || !game.questsLoaded) return;
    game.warned = true;
    final soon = game.quests
        .where((q) =>
            !q.done &&
            q.due.isAfter(now.subtract(const Duration(hours: 1))) &&
            q.due.isBefore(now.add(const Duration(hours: 24))))
        .toList();
    if (soon.isEmpty) return;
    final Quest q = soon.first;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!context.mounted) return;
      final c = context.px;
      showPixelDialog(
        context,
        title: 'SYSTEM WARNING',
        body: Row(
          children: [
            WarnIcon(color: c.pink),
            const SizedBox(width: 14),
            Expanded(
              child: Text('"${q.title}" is due ${fmtDay(q.due)}!',
                  style: PixelText.vt(c.text, size: 24)),
            ),
          ],
        ),
        actions: (ctx) => [
          PixelButton(
            label: 'START',
            expand: true,
            onPressed: () {
              Navigator.pop(ctx);
              onOpenTimer();
            },
          ),
          PixelButton(label: 'SNOOZE', expand: true, onPressed: () => Navigator.pop(ctx)),
        ],
      );
    });
  }
}
