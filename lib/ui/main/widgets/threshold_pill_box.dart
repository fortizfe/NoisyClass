import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/ui/main/widgets/render_threshold_pill_box.dart';

/// Places the threshold pill ([child]) over the meter bar with its mark at
/// [threshold] and its text on the [textOnRight] side (plan 007 HU-01).
/// See [RenderThresholdPillBox].
class ThresholdPillBox extends SingleChildRenderObjectWidget {
  const new({
    required this.threshold,
    required this.inset,
    required this.anchor,
    required this.textOnRight,
    required Widget super.child,
    super.key,
  });

  final int threshold;

  /// Space between the control's edge and the bar, on each side. Fixed
  /// once created.
  final double inset;

  /// Distance from the pill's edge on the mark side to the mark's centre.
  /// Fixed once created.
  final double anchor;
  final bool textOnRight;

  @override
  RenderThresholdPillBox createRenderObject(BuildContext context) =>
      RenderThresholdPillBox(
        threshold: threshold,
        inset: inset,
        anchor: anchor,
        textOnRight: textOnRight,
      );

  @override
  void updateRenderObject(
    BuildContext context,
    RenderThresholdPillBox renderObject,
  ) {
    assert(
      renderObject.inset == inset && renderObject.anchor == anchor,
      'inset and anchor are fixed once created',
    );
    renderObject
      ..threshold = threshold
      ..textOnRight = textOnRight;
  }
}
