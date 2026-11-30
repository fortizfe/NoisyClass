import 'package:material_ui/material_ui.dart';

/// The threshold marker (design.md §2.1, §4.2): a rounded vertical bar
/// across the meter, recognisable by its shape, not only its colour. In
/// dark mode it has a black outline so it stands out against the fill.
/// With the alert off it is dimmed to [opacity] (D7).
class ThresholdMarkerShape extends SliderComponentShape {
  const new({
    required this.size,
    required this.color,
    required this.outline,
    required this.outlineWidth,
    required this.opacity,
  });

  final Size size;
  final Color color;

  /// Transparent when there is none.
  final Color outline;
  final double outlineWidth;
  final double opacity;

  @override
  Size getPreferredSize(bool isEnabled, bool isDiscrete) => size;

  @override
  void paint(
    PaintingContext context,
    Offset center, {
    required Animation<double> activationAnimation,
    required Animation<double> enableAnimation,
    required bool isDiscrete,
    required TextPainter labelPainter,
    required RenderBox parentBox,
    required SliderThemeData sliderTheme,
    required TextDirection textDirection,
    required double value,
    required double textScaleFactor,
    required Size sizeWithOverflow,
  }) {
    final marker = RRect.fromRectAndRadius(
      Rect.fromCenter(center: center, width: size.width, height: size.height),
      Radius.circular(size.width / 2),
    );
    final canvas = context.canvas;
    if (outline.a > 0) {
      canvas.drawRRect(
        marker.inflate(outlineWidth),
        Paint()
          ..isAntiAlias = true
          ..color = outline.withValues(alpha: outline.a * opacity),
      );
    }
    canvas.drawRRect(
      marker,
      Paint()
        ..isAntiAlias = true
        ..color = color.withValues(alpha: color.a * opacity),
    );
  }
}
