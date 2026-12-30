import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../controllers/game_controller.dart';
import '../core/constants.dart';
import '../core/pixel_theme.dart';
import '../widgets/pixel_button.dart';
import '../widgets/pixel_dialogs.dart';
import '../widgets/pixel_input.dart';
import '../widgets/pixel_scroll.dart';
import '../widgets/pixel_sprite.dart';
import '../widgets/pixel_window.dart';
import '../widgets/segment_bar.dart';

enum _Mode { focus, shortBreak, longBreak }

const _minutes = {_Mode.focus: 25, _Mode.shortBreak: 5, _Mode.longBreak: 15};
const _labels = {_Mode.focus: 'FOCUS', _Mode.shortBreak: 'SHORT', _Mode.longBreak: 'LONG'};

/// POMODORO TIMER: a finished focus round pays +20XP.
class TimerScreen extends StatefulWidget {
  const TimerScreen({super.key});

  @override
  State<TimerScreen> createState() => _TimerScreenState();
}

class _TimerScreenState extends State<TimerScreen> {
  _Mode _mode = _Mode.focus;
  int _remaining = _minutes[_Mode.focus]! * 60;
  bool _running = false;
  int _rounds = 0;
  DateTime? _endAt;
  Timer? _timer;

  int get _total => _minutes[_mode]! * 60;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _setMode(_Mode m) {
    _timer?.cancel();
    setState(() {
      _mode = m;
      _running = false;
      _remaining = _total;
    });
  }

  void _start() {
    _endAt = DateTime.now().add(Duration(seconds: _remaining));
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(milliseconds: 250), (_) {
      final ms = _endAt!.difference(DateTime.now()).inMilliseconds;
      final left = (ms / 1000).ceil();
      if (left <= 0) {
        _complete();
      } else if (left != _remaining) {
        setState(() => _remaining = left);
      }
    });
    setState(() => _running = true);
  }

  void _pause() {
    _timer?.cancel();
    setState(() => _running = false);
  }

  void _reset() {
    _timer?.cancel();
    setState(() {
      _running = false;
      _remaining = _total;
    });
  }

  void _complete() {
    _timer?.cancel();
    final wasFocus = _mode == _Mode.focus;
    setState(() {
      _running = false;
      _remaining = _total;
      if (wasFocus) _rounds++;
    });
    if (wasFocus) {
      context.read<GameController>().awardFocusXp();
      showPixelToast(context, 'FOCUS DONE! +${xpPerFocus}XP', celebrate: true, star: true);
    } else {
      showPixelToast(context, 'BREAK OVER!');
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.px;
    final mm = (_remaining ~/ 60).toString().padLeft(2, '0');
    final ss = (_remaining % 60).toString().padLeft(2, '0');
    final progress = 1 - _remaining / _total;

    return PixelScroll(
      children: [
        const PixelHeading('POMODORO TIMER'),
        const SizedBox(height: 16),
        PixelWindow(
          title: 'FOCUS_TIMER.EXE',
          padding: const EdgeInsets.fromLTRB(14, 16, 14, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  for (final m in _Mode.values) ...[
                    if (m != _Mode.focus) const SizedBox(width: 8),
                    Expanded(
                      child: PixelButton(
                        label: _labels[m]!,
                        expand: true,
                        horizontal: 2,
                        fill: _mode == m ? c.mint : null,
                        onPressed: () => _setMode(m),
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 30),
              Center(
                child: Text('$mm:$ss',
                    style: PixelText.press(c.pink, size: 30, spacing: 1).copyWith(
                        shadows: [Shadow(color: c.headShadow, offset: const Offset(3, 3))])),
              ),
              const SizedBox(height: 26),
              SegmentBar(total: 16, filled: (progress * 16).floor(), height: 20, gap: 3),
              const SizedBox(height: 14),
              Center(
                child: Text.rich(
                  TextSpan(children: [
                    TextSpan(text: _running ? 'GRINDING... ' : 'READY? '),
                    if (_running)
                      WidgetSpan(
                        alignment: PlaceholderAlignment.middle,
                        child: PixelGlyph(Glyphs.heart, c.text, pixel: 1.4),
                      ),
                    TextSpan(text: ' · ROUND $_rounds'),
                  ]),
                  style: PixelText.press(c.text, size: 6, spacing: 0.8),
                ),
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  Expanded(
                    child: PixelButton(
                      label: _running ? 'PAUSE' : 'START',
                      expand: true,
                      fill: c.pink,
                      pixelFont: true,
                      fontSize: 7.5,
                      vertical: 15,
                      horizontal: 6,
                      leading: PixelGlyph(
                          _running ? Glyphs.pause : Glyphs.play, Colors.white,
                          pixel: 1.8),
                      onPressed: _running ? _pause : _start,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: PixelButton(
                      label: 'RESET',
                      expand: true,
                      vertical: 12,
                      fontSize: 22,
                      onPressed: _reset,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        Text('Finish a focus round for +${xpPerFocus}XP. Breaks count too, hero.',
            style: PixelText.vt(c.text, size: 21)),
      ],
    );
  }
}
