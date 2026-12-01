import 'package:material_ui/material_ui.dart';

/// Track of the threshold control: invisible (the meter bar under it is the
/// track) and as wide as the control minus [inset] on each side, the same
/// inset as the bar, so value N sits at N % of the bar and the marker can
/// be grabbed by its whole touch area at 0 and 100.
class ThresholdTrackShape extends SliderTrackShape {
  const new({required this.thickness, required this.inset});

  /// Height of the meter bar.
  final double thickness;

  /// Space on each side between the control's edge and the bar.
  final double inset;

  @override
  Rect getPreferredRect({
    required RenderBox parentBox,
    required SliderThemeData sliderTheme,
    Offset offset = Offset.zero,
    bool isEnabled = false,
    bool isDiscrete = false,
  }) => Rect.fromLTWH(
    offset.dx + inset,
    offset.dy + (parentBox.size.height - thickness) / 2,
    parentBox.size.width - 2 * inset,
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
