import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../controllers/game_controller.dart';
import '../core/constants.dart';
import '../core/pixel_theme.dart';
import '../core/utils.dart';
import '../models/quest.dart';
import '../widgets/pixel_button.dart';
import '../widgets/pixel_dialogs.dart';
import '../widgets/pixel_input.dart';
import '../widgets/pixel_scroll.dart';
import '../widgets/pixel_window.dart';

class AddQuestScreen extends StatefulWidget {
  const AddQuestScreen({super.key, required this.onSaved});
  final VoidCallback onSaved;

  @override
  State<AddQuestScreen> createState() => _AddQuestScreenState();
}

class _AddQuestScreenState extends State<AddQuestScreen> {
  final _form = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _desc = TextEditingController();

  final _subjectController =
      TextEditingController(text: subjects.first);

  final List<String> _availableSubjects = [...subjects];

  int _priority = 1;
  bool _saving = false;

  late DateTime _date = startOfDay(DateTime.now());
  late TimeOfDay _time = const TimeOfDay(hour: 14, minute: 0);

  @override
  void dispose() {
    _title.dispose();
    _desc.dispose();
    _subjectController.dispose();
    super.dispose();
  }

  DateTime get _due => DateTime(
        _date.year,
        _date.month,
        _date.day,
        _time.hour,
        _time.minute,
      );

  Future<void> _pickDate() async {
    final now = DateTime.now();

    final d = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 3),
    );

    if (d != null) {
      setState(() => _date = d);
    }
  }

  Future<void> _pickTime() async {
    final t = await showTimePicker(
      context: context,
      initialTime: _time,
    );

    if (t != null) {
      setState(() => _time = t);
    }
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate() || _saving) return;

    final subject = _subjectController.text.trim();

    if (!_availableSubjects.any(
      (s) => s.toLowerCase() == subject.toLowerCase(),
    )) {
      _availableSubjects.add(subject);
    }

    setState(() {
      _saving = true;
    });

    try {
      await context.read<GameController>().addQuest(
            Quest(
              id: '',
              title: _title.text.trim(),
              subject: subject,
              description: _desc.text.trim(),
              due: _due,
              priority: _priority,
            ),
          );

      if (!mounted) return;

      showPixelToast(context, 'QUEST SAVED!', star: true);

      _title.clear();
      _desc.clear();

      setState(() => _priority = 1);

      widget.onSaved();
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to save quest: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _saving = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.px;

    return PixelScroll(
      children: [
        const PixelHeading('CREATE QUEST'),
        const SizedBox(height: 16),

        PixelWindow(
          title: 'NEW_QUEST.EXE',
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 18),
          child: Form(
            key: _form,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const FieldLabel(
                  'Assignment title',
                  required: true,
                ),

                PixelTextField(
                  controller: _title,
                  hint: 'e.g. Calculus problem set',
                  validator: (v) =>
                      (v == null || v.trim().isEmpty)
                          ? 'Give it a name'
                          : null,
                ),

                const FieldLabel(
                  'Subject',
                  required: true,
                ),

                PixelTextField(
                  controller: _subjectController,
                  hint: 'Type or select a subject...',
                  validator: (v) =>
                      (v == null || v.trim().isEmpty)
                          ? 'Enter a subject'
                          : null,
                ),

                const SizedBox(height: 8),

                Text(
                  'QUICK SELECT',
                  style: TextStyle(
                    color: c.muted,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 6),

                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (final subject in _availableSubjects)
                      GestureDetector(
                        onTap: () {
                          setState(() {
                            _subjectController.text = subject;
                          });
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 9,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: _subjectController.text == subject
                                ? c.mint
                                : c.field,
                            border: Border.all(
                              color: c.line,
                              width: 1.5,
                            ),
                          ),
                          child: Text(
                            subject,
                            style: TextStyle(
                              color: c.text,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),

                const FieldLabel('Description'),

                PixelTextField(
                  controller: _desc,
                  hint: 'Notes for this mission...',
                  minLines: 3,
                  maxLines: 5,
                ),

                const SizedBox(height: 4),

                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const FieldLabel(
                            'Date',
                            required: true,
                          ),
                          PixelPickerField(
                            text: fmtDate(_date),
                            onTap: _pickDate,
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(width: 10),

                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const FieldLabel('Time'),
                          PixelPickerField(
                            text: fmtTime12(_due),
                            onTap: _pickTime,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                const FieldLabel('Priority level'),

                Row(
                  children: [
                    for (var i = 0; i < 3; i++) ...[
                      if (i > 0) const SizedBox(width: 8),

                      Expanded(
                        child: PixelButton(
                          label: priorityNames[i],
                          expand: true,
                          fontSize: 19,
                          horizontal: 2,
                          fill: _priority == i ? c.mint : null,
                          onPressed: () =>
                              setState(() => _priority = i),
                        ),
                      ),
                    ],
                  ],
                ),

                const SizedBox(height: 22),

                if (_saving)
                  const Padding(
                    padding: EdgeInsets.only(bottom: 12),
                    child: Center(
                      child: CircularProgressIndicator(),
                    ),
                  ),

                PixelButton(
                  label: _saving ? 'SAVING QUEST...' : 'SAVE QUEST',
                  expand: true,
                  fill: c.pink,
                  pixelFont: true,
                  fontSize: 8.5,
                  vertical: 15,
                  onPressed: _saving ? () {} : _save,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

