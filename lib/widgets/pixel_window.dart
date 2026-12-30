import 'package:flutter/material.dart';

import '../core/pixel_theme.dart';
import 'pixel_box.dart';
import 'pixel_sprite.dart';

/// A ".EXE" window: pink→lilac title bar with little window buttons.
class PixelWindow extends StatelessWidget {
  const PixelWindow({
    super.key,
    required this.title,
    required this.child,
    this.actions,
    this.padding = const EdgeInsets.all(16),
  });

  final String title;
  final Widget child;
  final List<Widget>? actions;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final c = context.px;
    final buttons = actions ??
        const [WinButton(Glyphs.minimize), WinButton(Glyphs.close)];
    return PixelBox(
      shadow: 5,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            height: 30,
            padding: const EdgeInsets.symmetric(horizontal: 9),
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: [c.titleA, c.titleB]),
              border: Border(bottom: BorderSide(color: c.line, width: 2)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: PixelText.press(Colors.white, size: 6.5, spacing: 0.6)),
                ),
                for (var i = 0; i < buttons.length; i++) ...[
                  if (i > 0) const SizedBox(width: 5),
                  buttons[i],
                ],
              ],
            ),
          ),
          Padding(padding: padding, child: child),
        ],
      ),
    );
  }
}

class WinButton extends StatelessWidget {
  const WinButton(this.glyph, {super.key, this.onTap});
  final List<String> glyph;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.px;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        width: 19,
        height: 19,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: c.navButton,
          border: Border.all(color: c.line, width: 2),
        ),
        child: PixelGlyph(glyph, c.text, pixel: 1.7),
      ),
    );
  }
}
