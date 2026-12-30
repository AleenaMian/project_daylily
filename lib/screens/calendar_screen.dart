import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../controllers/game_controller.dart';
import '../core/pixel_theme.dart';
import '../core/utils.dart';
import '../models/quest.dart';
import '../widgets/pixel_box.dart';
import '../widgets/pixel_input.dart';
import '../widgets/pixel_scroll.dart';
import '../widgets/pixel_sprite.dart';
import '../widgets/pixel_window.dart';
import '../widgets/quest_tile.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  late DateTime _month = DateTime(DateTime.now().year, DateTime.now().month);
  DateTime _selected = startOfDay(DateTime.now());

  void _shift(int delta) =>
      setState(() => _month = DateTime(_month.year, _month.month + delta));

  @override
  Widget build(BuildContext context) {
    final c = context.px;
    final quests = context.watch<GameController>().quests;

    final first = DateTime(_month.year, _month.month, 1);
    final daysInMonth = DateTime(_month.year, _month.month + 1, 0).day;
    final offset = first.weekday % 7; // Sunday-first
    final rows = (offset + daysInMonth + 6) ~/ 7;
    final dayQuests = quests.where((q) => sameDay(q.due, _selected)).toList();

    return PixelScroll(
      children: [
        const PixelHeading('QUEST CALENDAR'),
        const SizedBox(height: 16),
        PixelWindow(
          title: fmtCalTitle(_month),
          actions: [
            WinButton(Glyphs.prev, onTap: () => _shift(-1)),
            WinButton(Glyphs.next, onTap: () => _shift(1)),
          ],
          padding: const EdgeInsets.fromLTRB(10, 14, 10, 12),
          child: Column(
            children: [
              Row(
                children: [
                  for (final d in const ['S', 'M', 'T', 'W', 'T', 'F', 'S'])
                    Expanded(
                      child: Center(child: Text(d, style: PixelText.vt(c.muted, size: 21))),
                    ),
                ],
              ),
              const SizedBox(height: 6),
              for (var r = 0; r < rows; r++)
                Row(
                  children: [
                    for (var col = 0; col < 7; col++)
                      Expanded(
                        child: _cell(c, DateTime(_month.year, _month.month, 1 - offset + r * 7 + col), quests),
                      ),
                  ],
                ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        SectionLabel(fmtDay(_selected)),
        const SizedBox(height: 14),
        if (dayQuests.isEmpty)
          Text('Nothing planned for this day.', style: PixelText.vt(c.muted, size: 21))
        else
          for (final q in dayQuests) QuestTile(quest: q),
      ],
    );
  }

  Widget _cell(PixelColors c, DateTime date, List<Quest> quests) {
    final inMonth = date.month == _month.month;
    final selected = sameDay(date, _selected);
    final has = quests.any((q) => sameDay(q.due, date));
    final numColor = selected ? Colors.white : (inMonth ? c.text : c.muted.withAlpha(110));

    final content = Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text('${date.day}', style: PixelText.vt(numColor, size: 24)),
        const SizedBox(height: 1),
        SizedBox(
          height: 9,
          child: has ? PixelGlyph(Glyphs.heart, selected ? Colors.white : c.pink, pixel: 1.4) : null,
        ),
      ],
    );

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => setState(() {
        _selected = startOfDay(date);
        if (!inMonth) _month = DateTime(date.year, date.month);
      }),
      child: SizedBox(
        height: 52,
        child: selected
            ? Padding(
                padding: const EdgeInsets.all(2),
                child: PixelBox(fill: c.pink, child: Center(child: content)),
              )
            : Center(child: content),
      ),
    );
  }
}
