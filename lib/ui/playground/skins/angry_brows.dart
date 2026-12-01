import 'package:material_ui/material_ui.dart';

/// The angry look every theme shares (design.md §5): two brows frowning
/// towards the middle, on a ball of [radius] centred on the origin.
void paintAngryBrows(Canvas canvas, double radius, Color ink) {
  final paint = Paint()
    ..isAntiAlias = true
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeWidth = 0.11 * radius
    ..color = ink;
  for (final side in const [-1.0, 1.0]) {
    canvas.drawLine(
      Offset(side * 0.5 * radius, -0.42 * radius),
      Offset(side * 0.14 * radius, -0.2 * radius),
      paint,
    );
  }
}
