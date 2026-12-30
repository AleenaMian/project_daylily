import 'package:flutter/material.dart';

import '../core/pixel_theme.dart';

/// Scroll area with the pink pixel scrollbar + little arrows from the video.
/// Scrollbar and arrows only appear when the content overflows.
class PixelScroll extends StatefulWidget {
  const PixelScroll({super.key, required this.children});
  final List<Widget> children;

  @override
  State<PixelScroll> createState() => _PixelScrollState();
}

class _PixelScrollState extends State<PixelScroll> {
  final _ctrl = ScrollController();
  bool _overflow = false;

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  bool _onMetrics(ScrollMetricsNotification n) {
    final can = n.metrics.maxScrollExtent > 0;
    if (can != _overflow) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) setState(() => _overflow = can);
      });
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final c = context.px;
    return Stack(
      children: [
        NotificationListener<ScrollMetricsNotification>(
          onNotification: _onMetrics,
          child: Padding(
            padding: const EdgeInsets.only(top: 14, bottom: 14),
            child: Scrollbar(
              controller: _ctrl,
              thumbVisibility: _overflow,
              child: ListView(
                controller: _ctrl,
                padding: const EdgeInsets.fromLTRB(20, 8, 26, 18),
                children: widget.children,
              ),
            ),
          ),
        ),
        if (_overflow) ...[
          Positioned(
              top: 3, right: 4, child: _Arrow(color: c.pink, up: true)),
          Positioned(
              bottom: 3, right: 4, child: _Arrow(color: c.pink, up: false)),
        ],
      ],
    );
  }
}

class _Arrow extends StatelessWidget {
  const _Arrow({required this.color, required this.up});
  final Color color;
  final bool up;

  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: const Size(8, 6), painter: _ArrowPainter(color, up));
}

class _ArrowPainter extends CustomPainter {
  _ArrowPainter(this.color, this.up);
  final Color color;
  final bool up;

  @override
  void paint(Canvas canvas, Size s) {
    final path = Path();
    if (up) {
      path
        ..moveTo(s.width / 2, 0)
        ..lineTo(s.width, s.height)
        ..lineTo(0, s.height);
    } else {
      path
        ..moveTo(0, 0)
        ..lineTo(s.width, 0)
        ..lineTo(s.width / 2, s.height);
    }
    canvas.drawPath(path..close(), Paint()..color = color..isAntiAlias = false);
  }

  @override
  bool shouldRepaint(_ArrowPainter o) => o.color != color;
}
