import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../controllers/game_controller.dart';
import '../core/constants.dart';
import '../core/pixel_theme.dart';
import '../core/utils.dart';
import '../models/note.dart';
import '../widgets/pixel_box.dart';
import '../widgets/pixel_button.dart';
import '../widgets/pixel_dialogs.dart';
import '../widgets/pixel_input.dart';
import '../widgets/pixel_scroll.dart';
import '../widgets/pixel_sprite.dart';
import '../widgets/pixel_window.dart';

/// MEMORY BANK: filter chips + note cards. Tapping a card (or + NEW) opens
/// the note editor right inside this tab, like the video.
class NotesScreen extends StatefulWidget {
  const NotesScreen({super.key});

  @override
  State<NotesScreen> createState() => _NotesScreenState();
}

class _NotesScreenState extends State<NotesScreen> {
  String _filter = 'All';
  bool _editing = false;
  Note? _note; // null while editing = brand-new note

  void _open([Note? n]) => setState(() {
        _editing = true;
        _note = n;
      });

  void _close() => setState(() {
        _editing = false;
        _note = null;
      });

  @override
  Widget build(BuildContext context) {
    if (_editing) {
      return _NoteEditor(key: ValueKey(_note?.id ?? 'new'), note: _note, onClose: _close);
    }

    final c = context.px;
    final notes = context.watch<GameController>().notes;
    final cats = <String>[];
    for (final n in notes) {
      if (!cats.contains(n.category)) cats.add(n.category);
    }
    final filter = (_filter == 'All' || cats.contains(_filter)) ? _filter : 'All';
    final shown = filter == 'All' ? notes : notes.where((n) => n.category == filter).toList();

    return PixelScroll(
      children: [
        const PixelHeading('MEMORY BANK'),
        const SizedBox(height: 16),
        Wrap(
          spacing: 8,
          runSpacing: 10,
          children: [
            for (final f in ['All', ...cats])
              PixelButton(
                label: f,
                fill: filter == f ? c.mint : null,
                horizontal: 14,
                vertical: 8,
                onPressed: () => setState(() => _filter = f),
              ),
            PixelButton(
              label: '+ NEW',
              fill: c.pink,
              horizontal: 14,
              vertical: 8,
              onPressed: _open,
            ),
          ],
        ),
        const SizedBox(height: 18),
        if (shown.isEmpty)
          Text('No notes yet. Tap + NEW.', style: PixelText.vt(c.muted, size: 21))
        else
          for (final n in shown)
            Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => _open(n),
                child: PixelBox(
                  shadow: 3.5,
                  padding: const EdgeInsets.fromLTRB(14, 14, 12, 14),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(n.title.isEmpty ? 'Untitled' : n.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: PixelText.vt(c.text, size: 26)),
                            const SizedBox(height: 3),
                            Text('${n.category} · ${fmtAgo(n.updatedAt)}',
                                style: PixelText.vt(c.muted, size: 19)),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      PixelBox(
                        fill: c.lilac,
                        border: 2,
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 5),
                        child: Text('OPEN', style: PixelText.press(c.text, size: 5.5, spacing: 0.4)),
                      ),
                    ],
                  ),
                ),
              ),
            ),
      ],
    );
  }
}

class _NoteEditor extends StatefulWidget {
  const _NoteEditor({super.key, required this.note, required this.onClose});
  final Note? note;
  final VoidCallback onClose;

  @override
  State<_NoteEditor> createState() => _NoteEditorState();
}

class _NoteEditorState extends State<_NoteEditor> {
  late final _title = TextEditingController(text: widget.note?.title ?? '');
  late final _content = TextEditingController(text: widget.note?.content ?? '');
  late String _category = noteCategories.contains(widget.note?.category)
      ? widget.note!.category
      : noteCategories.first;

  @override
  void dispose() {
    _title.dispose();
    _content.dispose();
    super.dispose();
  }

  void _save() {
    if (_title.text.trim().isNotEmpty || _content.text.trim().isNotEmpty) {
      context.read<GameController>().saveNote(Note(
            id: widget.note?.id,
            title: _title.text.trim(),
            category: _category,
            content: _content.text,
            updatedAt: DateTime.now(),
          ));
    }
    widget.onClose();
  }

  void _delete() {
    final c = context.px;
    final game = context.read<GameController>();
    final note = widget.note!;
    final close = widget.onClose;
    showPixelDialog(
      context,
      title: 'WARNING.EXE',
      body: Row(
        children: [
          WarnIcon(color: c.pink),
          const SizedBox(width: 14),
          Expanded(child: Text('Delete this note?', style: PixelText.vt(c.text, size: 24))),
        ],
      ),
      actions: (ctx) => [
        PixelButton(
          label: 'DELETE',
          expand: true,
          onPressed: () {
            game.deleteNote(note);
            Navigator.pop(ctx);
            close();
          },
        ),
        PixelButton(label: 'KEEP', expand: true, onPressed: () => Navigator.pop(ctx)),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.px;
    return PixelScroll(
      children: [
        PixelHeading(widget.note == null ? 'NEW NOTE' : 'EDITING NOTE'),
        const SizedBox(height: 16),
        PixelWindow(
          title: 'NOTE.TXT',
          actions: [WinButton(Glyphs.close, onTap: widget.onClose)],
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const FieldLabel('Title'),
              PixelTextField(controller: _title),
              const FieldLabel('Category'),
              PixelDropdown(
                value: _category,
                items: noteCategories,
                onChanged: (v) => setState(() => _category = v),
              ),
              const FieldLabel('Content'),
              PixelTextField(controller: _content, minLines: 10, maxLines: 20),
            ],
          ),
        ),
        const SizedBox(height: 20),
        PixelButton(
          label: 'SAVE NOTE',
          expand: true,
          fill: c.pink,
          pixelFont: true,
          fontSize: 8.5,
          vertical: 14,
          onPressed: _save,
        ),
        if (widget.note != null) ...[
          const SizedBox(height: 12),
          PixelButton(label: 'DELETE', expand: true, onPressed: _delete),
        ],
      ],
    );
  }
}
