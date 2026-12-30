import 'package:flutter/material.dart';

import '../core/pixel_theme.dart';
import 'pixel_box.dart';
import 'pixel_sprite.dart';

InputDecoration pixelInput(BuildContext context, {String? hint}) {
  final c = context.px;
  OutlineInputBorder b(Color col) => OutlineInputBorder(
        borderRadius: BorderRadius.zero,
        borderSide: BorderSide(color: col, width: 2.5),
      );
  return InputDecoration(
    hintText: hint,
    hintStyle: PixelText.vt(c.muted, size: 21),
    filled: true,
    fillColor: c.field,
    isDense: true,
    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
    border: b(c.line),
    enabledBorder: b(c.line),
    focusedBorder: b(c.pink),
    errorBorder: b(c.pink),
    focusedErrorBorder: b(c.pink),
    errorStyle: PixelText.vt(c.pink, size: 17),
  );
}

/// Blue form label, optionally with the required ★.
class FieldLabel extends StatelessWidget {
  const FieldLabel(this.text, {super.key, this.required = false, this.top = 14});
  final String text;
  final bool required;
  final double top;

  @override
  Widget build(BuildContext context) {
    final c = context.px;
    return Padding(
      padding: EdgeInsets.only(top: top, bottom: 6),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(text, style: PixelText.vt(c.blue, size: 20)),
          if (required) ...[
            const SizedBox(width: 6),
            PixelGlyph(Glyphs.star, c.blue, pixel: 1.5),
          ],
        ],
      ),
    );
  }
}

class PixelTextField extends StatelessWidget {
  const PixelTextField({
    super.key,
    required this.controller,
    this.hint,
    this.obscure = false,
    this.keyboardType,
    this.validator,
    this.minLines,
    this.maxLines = 1,
  });

  final TextEditingController controller;
  final String? hint;
  final bool obscure;
  final TextInputType? keyboardType;
  final String? Function(String?)? validator;
  final int? minLines;
  final int maxLines;

  @override
  Widget build(BuildContext context) {
    final c = context.px;
    final field = TextFormField(
      controller: controller,
      obscureText: obscure,
      keyboardType: keyboardType,
      validator: validator,
      minLines: minLines,
      maxLines: obscure ? 1 : maxLines,
      cursorColor: c.pink,
      cursorWidth: 3,
      style: PixelText.vt(c.text, size: 22),
      decoration: pixelInput(context, hint: hint),
    );
    if (minLines == null || minLines! < 2) return field;
    // little resize-grip in the corner, like a textarea
    return Stack(
      children: [
        field,
        Positioned(
          right: 5,
          bottom: 5,
          child: IgnorePointer(
            child: CustomPaint(size: const Size(10, 10), painter: _Grip(c.text)),
          ),
        ),
      ],
    );
  }
}

class _Grip extends CustomPainter {
  _Grip(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size s) {
    final p = Paint()
      ..color = color
      ..strokeWidth = 1.5
      ..isAntiAlias = false;
    canvas.drawLine(Offset(s.width, 1), Offset(1, s.height), p);
    canvas.drawLine(Offset(s.width, 5), Offset(5, s.height), p);
  }

  @override
  bool shouldRepaint(_Grip o) => o.color != color;
}

class PixelDropdown extends StatelessWidget {
  const PixelDropdown({
    super.key,
    required this.value,
    required this.items,
    required this.onChanged,
  });

  final String value;
  final List<String> items;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final c = context.px;
    return DropdownButtonFormField<String>(
      value: value,
      isExpanded: true,
      dropdownColor: c.card,
      icon: Icon(Icons.keyboard_arrow_down_rounded, color: c.text),
      style: PixelText.vt(c.text, size: 22),
      decoration: pixelInput(context),
      items: [for (final s in items) DropdownMenuItem(value: s, child: Text(s))],
      onChanged: (v) {
        if (v != null) onChanged(v);
      },
    );
  }
}

/// Tappable box that looks like an input (date / time pickers).
class PixelPickerField extends StatelessWidget {
  const PixelPickerField({super.key, required this.text, required this.onTap});
  final String text;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.px;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: SizedBox(
        width: double.infinity,
        child: PixelBox(
          fill: c.field,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
          child: Text(text, style: PixelText.vt(c.text, size: 22)),
        ),
      ),
    );
  }
}

/// Small pink page heading ("QUEST CALENDAR") + section label helpers.
class PixelHeading extends StatelessWidget {
  const PixelHeading(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) =>
      Text(text, style: PixelText.heading(context.px));
}

class SectionLabel extends StatelessWidget {
  const SectionLabel(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) =>
      Text(text, style: PixelText.press(context.px.text, size: 6.5, spacing: 1.2));
}
