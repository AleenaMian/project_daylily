import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../controllers/game_controller.dart';
import '../core/constants.dart';
import '../core/pixel_theme.dart';
import '../core/utils.dart';
import '../models/quest.dart';
import 'pixel_box.dart';
import 'pixel_button.dart';
import 'pixel_dialogs.dart';
import 'pixel_sprite.dart';

/// Quest card: pink tick-box · title / subject · time · priority tag.
/// Long-press to delete.
class QuestTile extends StatelessWidget {
  const QuestTile({super.key, required this.quest});
  final Quest quest;

  @override
  Widget build(BuildContext context) {
    final c = context.px;
    final q = quest;
    final prio = q.priority.clamp(0, 2).toInt();

    final tagFill = [c.mint, c.lilac, c.pink][prio];
    final tagText = prio == 2
        ? Colors.white
        : (prio == 0 ? c.onBright : c.text);

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onLongPress: () => _confirmDelete(context),
        child: PixelBox(
          shadow: 3.5,
          padding: const EdgeInsets.fromLTRB(12, 14, 12, 14),
          child: Row(
            children: [
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => _toggle(context),
                child: PixelBox(
                  fill: q.done ? c.pink : c.field,
                  child: SizedBox(
                    width: 27,
                    height: 27,
                    child: q.done
                        ? Center(child: PixelGlyph(Glyphs.check, Colors.white, pixel: 3))
                        : null,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      q.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: PixelText.vt(q.done ? c.muted : c.text, size: 25).copyWith(
                        decoration: q.done ? TextDecoration.lineThrough : null,
                        decorationThickness: 2,
                        decorationColor: c.muted,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text('${q.subject} · ${fmtTime(q.due)}',
                        style: PixelText.vt(c.muted, size: 19)),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              PixelBox(
                fill: tagFill,
                border: 2,
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 5),
                child: Text(priorityNames[prio],
                    style: PixelText.press(tagText, size: 5.5, spacing: 0.4)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _toggle(BuildContext context) {
    final paid = context.read<GameController>().toggleQuest(quest);
    if (paid) {
      showPixelToast(context, 'QUEST CLEAR! +${xpPerQuest}XP', celebrate: true, star: true);
    }
  }

  void _confirmDelete(BuildContext context) {
    final c = context.px;
    final game = context.read<GameController>();
    showPixelDialog(
      context,
      title: 'WARNING.EXE',
      body: Row(
        children: [
          WarnIcon(color: c.pink),
          const SizedBox(width: 14),
          Expanded(
            child: Text('Delete "${quest.title}"?', style: PixelText.vt(c.text, size: 24)),
          ),
        ],
      ),
      actions: (ctx) => [
        PixelButton(
          label: 'DELETE',
          expand: true,
          onPressed: () {
            game.deleteQuest(quest);
            Navigator.pop(ctx);
          },
        ),
        PixelButton(label: 'KEEP', expand: true, onPressed: () => Navigator.pop(ctx)),
      ],
    );
  }
}
