import 'package:material_ui/material_ui.dart';

/// Light catching the top edge of floating glass (design.md §2.1,
/// `glassEdge`): a hairline along the rounded outline, bright at the top
/// and gone by the middle. (A `Border` cannot fade along a rounded box.)
class GlassHighlightPainter extends CustomPainter {
  new({required this.color, required this.borderRadius, required this.width});

  final Color color;
  final double borderRadius;
  final double width;

  @override
  void paint(Canvas canvas, Size size) {
    if (color.a == 0) return;
    final rect = (Offset.zero & size).deflate(width / 2);
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, Radius.circular(borderRadius)),
      Paint()
        ..isAntiAlias = true
        ..style = PaintingStyle.stroke
        ..strokeWidth = width
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [color, color.withValues(alpha: 0)],
          stops: const [0, 0.5],
        ).createShader(rect),
    );
  }

  @override
  bool shouldRepaint(GlassHighlightPainter oldDelegate) =>
      oldDelegate.color != color ||
      oldDelegate.borderRadius != borderRadius ||
      oldDelegate.width != width;
}
