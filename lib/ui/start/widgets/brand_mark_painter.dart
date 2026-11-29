import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

/// Three balls resting on a level bar with a small threshold tick
/// (the app icon motif, design.md §6).
class BrandMarkPainter extends CustomPainter {
  const new({required this.balls, required this.bar, required this.tick});

  final List<Color> balls;
  final Color bar;
  final Color tick;

  @override
  void paint(Canvas canvas, Size size) {
    final unit = size.width / 10;
    final barRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(0, size.height - unit, size.width, unit),
      Radius.circular(unit / 2),
    );
    canvas.drawRRect(barRect, Paint()..color = bar);

    // Radii and centres in units: a big, a small and a middle ball.
    const layout = [(1.6, 2.2), (1.1, 5.4), (1.35, 8.0)];
    for (var i = 0; i < layout.length; i++) {
      final (radius, x) = layout[i];
      canvas.drawCircle(
        Offset(x * unit, size.height - unit - radius * unit),
        radius * unit,
        Paint()..color = balls[i % balls.length],
      );
    }

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(
          size.width * 0.72,
          size.height - unit * 1.4,
          unit * 0.3,
          unit * 1.8,
        ),
        Radius.circular(unit * 0.15),
      ),
      Paint()..color = tick,
    );
  }

  @override
  bool shouldRepaint(BrandMarkPainter oldDelegate) =>
      oldDelegate.bar != bar ||
      oldDelegate.tick != tick ||
      !listEquals(oldDelegate.balls, balls);
}
