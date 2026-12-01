import 'package:material_ui/material_ui.dart';

/// Overlay of the threshold control: a [touchSize] area to grab the thin
/// marker (48 × 48), and the focus ring (2 px, 2 px away) drawn around the
/// marker while it is focused, hovered or dragged.
class ThresholdFocusShape extends SliderComponentShape {
  const new({
    required this.touchSize,
    required this.markerSize,
    required this.color,
    required this.width,
    required this.gap,
  });

  final Size touchSize;
  final Size markerSize;
  final Color color;
  final double width;
  final double gap;

  @override
  Size getPreferredSize(bool isEnabled, bool isDiscrete) => touchSize;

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
    final shown = activationAnimation.value;
    if (shown == 0) return;
    final inset = gap + width / 2;
    final ring = Rect.fromCenter(
      center: center,
      width: markerSize.width + 2 * inset,
      height: markerSize.height + 2 * inset,
    );
    context.canvas.drawRRect(
      RRect.fromRectAndRadius(ring, Radius.circular(ring.width / 2)),
      Paint()
        ..isAntiAlias = true
        ..style = PaintingStyle.stroke
        ..strokeWidth = width
        ..color = color.withValues(alpha: color.a * shown),
    );
  }
}
