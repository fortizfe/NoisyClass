import 'package:material_ui/material_ui.dart';

/// Track of the threshold control: invisible (the meter bar under it is the
/// track) and exactly as wide as the control, so value N sits at N % of the
/// bar.
class ThresholdTrackShape extends SliderTrackShape {
  const new({required this.thickness});

  /// Height of the meter bar.
  final double thickness;

  @override
  Rect getPreferredRect({
    required RenderBox parentBox,
    required SliderThemeData sliderTheme,
    Offset offset = Offset.zero,
    bool isEnabled = false,
    bool isDiscrete = false,
  }) => Rect.fromLTWH(
    offset.dx,
    offset.dy + (parentBox.size.height - thickness) / 2,
    parentBox.size.width,
    thickness,
  );

  @override
  void paint(
    PaintingContext context,
    Offset offset, {
    required RenderBox parentBox,
    required SliderThemeData sliderTheme,
    required Animation<double> enableAnimation,
    required Offset thumbCenter,
    required TextDirection textDirection,
    Offset? secondaryOffset,
    bool isEnabled = false,
    bool isDiscrete = false,
  }) {}
}
