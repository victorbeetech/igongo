// Draws the small Ankole horn line-art on the Bookings banner (a decorative
// outline, drawn at the size it is given).

import 'package:material_ui/material_ui.dart';

/// Paints the two horn curves in [color], scaled from a 24-unit design grid.
class AnkoleHornPainter extends CustomPainter {
  /// Creates the painter in [color].
  const AnkoleHornPainter({required this.color});

  /// The line colour.
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    // Step 1: scale the 24-unit grid to the box, and set a thin rounded pen.
    final s = size.width / 24;
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2 * s
      ..strokeCap = StrokeCap.round;
    // Step 2: the outer horn curve and the inner one.
    final outer = Path()
      ..moveTo(3 * s, 17 * s)
      ..cubicTo(7 * s, 9 * s, 17 * s, 9 * s, 21 * s, 17 * s);
    final inner = Path()
      ..moveTo(7 * s, 16 * s)
      ..cubicTo(9.5 * s, 11 * s, 14.5 * s, 11 * s, 17 * s, 16 * s);
    canvas.drawPath(outer, paint);
    canvas.drawPath(inner, paint);
  }

  @override
  bool shouldRepaint(AnkoleHornPainter old) => old.color != color;
}
