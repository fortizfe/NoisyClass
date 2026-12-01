import 'package:material_ui/material_ui.dart';

/// The threshold marker (design.md §2.1, §4.2): a rounded vertical bar
/// across the meter, recognisable by its shape, not only its colour, with
/// an opaque contour (white in light mode, black in dark) so it stands out
/// against the fill. With the alert off the bar is dimmed to [opacity]
/// (D7); the contour stays opaque, which keeps it ≥ 3:1 over the fill.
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

  /// Contour around the marker, never dimmed.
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
    context.canvas
      ..drawRRect(
        marker.inflate(outlineWidth),
        Paint()
          ..isAntiAlias = true
          ..color = outline,
      )
      ..drawRRect(
        marker,
        Paint()
          ..isAntiAlias = true
          ..color = color.withValues(alpha: color.a * opacity),
      );
  }
}
