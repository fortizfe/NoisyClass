import 'package:material_ui/material_ui.dart';

/// Motion of design.md §2.5 used so far. The only place with durations and
/// curves.
abstract final class MotionTokens {
  /// Press feedback on pointer-down.
  static const Duration press = Duration(milliseconds: 120);
  static const Curve pressCurve = Cubic(0.23, 1, 0.32, 1);
  static const double pressScale = 0.96;

  /// Reduced motion: dim instead of scaling.
  static const double pressOpacity = 0.6;

  /// State changes and texts.
  static const Duration fade = Duration(milliseconds: 200);
  static const Curve fadeCurve = Curves.easeOut;

  /// Meter bar between level samples.
  static const Duration meterFollow = Duration(milliseconds: 120);
  static const Curve meterFollowCurve = Curves.easeOut;
}
