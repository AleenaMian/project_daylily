import 'package:flutter/material.dart';

import '../core/pixel_theme.dart';
import 'pixel_button.dart';

/// Lilac bottom bar: HOME  CAL  +QUEST  NOTES  TIMER
class NavBar extends StatelessWidget {
  const NavBar({super.key, required this.index, required this.onSelect});

  final int index;
  final ValueChanged<int> onSelect;

  static const labels = ['HOME', 'CAL', '+QUEST', 'NOTES', 'TIMER'];

  @override
  Widget build(BuildContext context) {
    final c = context.px;
    return Container(
      padding: const EdgeInsets.fromLTRB(8, 8, 8, 10),
      decoration: BoxDecoration(
        color: c.navBar,
        border: Border(top: BorderSide(color: c.line, width: 2.5)),
      ),
      child: Row(
        children: [
          for (var i = 0; i < labels.length; i++) ...[
            if (i > 0) const SizedBox(width: 5),
            Expanded(
              child: PixelButton(
                label: labels[i],
                expand: true,
                fill: i == index ? c.pink : null,
                fontSize: 19,
                vertical: 10,
                horizontal: 2,
                onPressed: () => onSelect(i),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
