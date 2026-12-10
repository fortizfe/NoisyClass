import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:noisyclass/ui/main/widgets/threshold_geometry.dart';

/// Lays out the threshold pill over the meter bar (plan 007 HU-01): as wide
/// as the control, as tall as the pill (it grows with large text), the pill
/// at most [ThresholdGeometry.maxPillWidth] wide and placed so its mark is
/// at the threshold. Hit tests only the pill: the rest of the bar falls
/// through to the slider under it, which ignores it.
///
/// ponytail: it exists only because no SDK widget places a child by its
/// own width and also grows with its height. One child, nothing else.
class RenderThresholdPillBox extends RenderShiftedBox {
  new({
    required this._threshold,
    required this._inset,
    required this._anchor,
    required this._textOnRight,
    RenderBox? child,
  }) : super(child);

  int _threshold;
  int get threshold => _threshold;
  set threshold(int value) {
    if (value == _threshold) return;
    _threshold = value;
    markNeedsLayout();
  }

  /// Space between the control's edge and the bar, on each side.
  double _inset;
  double get inset => _inset;
  set inset(double value) {
    if (value == _inset) return;
    _inset = value;
    markNeedsLayout();
  }

  /// Distance from the pill's edge on the mark side to the mark's centre.
  double _anchor;
  double get anchor => _anchor;
  set anchor(double value) {
    if (value == _anchor) return;
    _anchor = value;
    markNeedsLayout();
  }

  bool _textOnRight;
  bool get textOnRight => _textOnRight;
  set textOnRight(bool value) {
    if (value == _textOnRight) return;
    _textOnRight = value;
    markNeedsLayout();
  }

  @override
  void performLayout() {
    final pill = child;
    final barWidth = math.max(0, constraints.maxWidth - 2 * inset).toDouble();
    if (pill == null) {
      size = constraints.constrain(Size(constraints.maxWidth, 0));
      return;
    }
    final loose = constraints.loosen();
    final maxPill = ThresholdGeometry.maxPillWidth(
      threshold: threshold,
      barWidth: barWidth,
      textOnRight: textOnRight,
      anchor: anchor,
    );
    pill.layout(
      loose.copyWith(maxWidth: math.min(loose.maxWidth, maxPill)),
      parentUsesSize: true,
    );
    size = constraints.constrain(Size(constraints.maxWidth, pill.size.height));
    final left = ThresholdGeometry.pillLeft(
      threshold: threshold,
      barWidth: barWidth,
      pillWidth: pill.size.width,
      textOnRight: textOnRight,
      anchor: anchor,
    );
    (pill.parentData! as BoxParentData).offset = Offset(
      inset + left,
      (size.height - pill.size.height) / 2,
    );
  }

  @override
  bool hitTestSelf(Offset position) => false;
}
