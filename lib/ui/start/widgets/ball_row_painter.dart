import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

/// A row of resting balls across the width, always the same for a given
/// width (no randomness, no animation).
class BallRowPainter extends CustomPainter {
  const new({required this.palette});

  final List<Color> palette;

  @override
  void paint(Canvas canvas, Size size) {
    final base = size.height / 2;
    var x = 0.0;
    var i = 0;
    while (x < size.width) {
      // Sizes 0.7–1.3 of the base radius, cycling.
      final radius = base * (0.7 + 0.3 * ((i * 7) % 5) / 2);
      x += radius;
      canvas.drawCircle(
        Offset(x, size.height - radius),
        radius,
        Paint()..color = palette[(i * 3) % palette.length],
      );
      x += radius + base * 0.9;
      i++;
    }
  }

  @override
  bool shouldRepaint(BallRowPainter oldDelegate) =>
      !listEquals(oldDelegate.palette, palette);
}
