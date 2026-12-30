import 'package:flutter/material.dart';

import '../core/pixel_theme.dart';
import 'pixel_box.dart';

/// Chunky bevelled button (nav buttons, START / SNOOZE, chips...).
class PixelButton extends StatefulWidget {
  const PixelButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.fill,
    this.textColor,
    this.pixelFont = false,
    this.fontSize,
    this.vertical = 11,
    this.horizontal = 14,
    this.expand = false,
    this.leading,
  });

  final String label;
  final VoidCallback? onPressed;
  final Color? fill;
  final Color? textColor;
  final bool pixelFont; // use the arcade font (e.g. "SAVE QUEST", "START")
  final double? fontSize;
  final double vertical;
  final double horizontal;
  final bool expand;
  final Widget? leading;

  @override
  State<PixelButton> createState() => _PixelButtonState();
}

class _PixelButtonState extends State<PixelButton> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    final c = context.px;
    final fill = widget.fill ?? c.navButton;
    final plain = widget.fill == null;
    final bevel = plain ? c.bevel : Color.alphaBlend(Colors.black.withAlpha(55), fill);
    final fg = widget.textColor ??
        (fill == c.pink ? Colors.white : (fill == c.mint ? c.onBright : c.text));
    final style = widget.pixelFont
        ? PixelText.press(fg, size: widget.fontSize ?? 8.5, spacing: 0.8)
        : PixelText.vt(fg, size: widget.fontSize ?? 21);
    final enabled = widget.onPressed != null;

    final box = PixelBox(
      fill: fill,
      bevel: bevel,
      padding: EdgeInsets.symmetric(horizontal: widget.horizontal, vertical: widget.vertical),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (widget.leading != null) ...[widget.leading!, const SizedBox(width: 8)],
          Flexible(
            child: Text(widget.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: style),
          ),
        ],
      ),
    );

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: enabled ? (_) => setState(() => _down = true) : null,
      onTapCancel: () => setState(() => _down = false),
      onTapUp: enabled
          ? (_) {
              setState(() => _down = false);
              widget.onPressed!();
            }
          : null,
      child: Opacity(
        opacity: enabled ? 1 : 0.55,
        child: Transform.translate(
          offset: Offset(0, _down ? 2 : 0),
          child: widget.expand ? SizedBox(width: double.infinity, child: box) : box,
        ),
      ),
    );
  }
}
