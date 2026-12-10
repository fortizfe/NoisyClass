import 'package:noisyclass/ui/core/theme/gesture_tokens.dart';

/// Where the threshold pill goes over the meter bar (plan 007 HU-01): its
/// mark at the exact value, its text beside it. Pure functions, in the
/// bar's coordinates (0 = start of the bar). LTR only: an RTL language
/// would mirror [markX], the side and the sign of a drag here.
abstract final class ThresholdGeometry {
  /// Where value [threshold] (0–100) is on a bar [barWidth] wide.
  static double markX({required int threshold, required double barWidth}) =>
      barWidth * threshold / 100;

  /// Whether the text goes right of the mark (left half) or left of it
  /// (past the middle). Within [GestureTokens.thresholdFlipBand] of 50 it
  /// keeps [previous] (no flicker while dragging); with no [previous],
  /// threshold <= 50 → right.
  static bool textOnRight({required int threshold, bool? previous}) {
    const band = GestureTokens.thresholdFlipBand;
    if (threshold < 50 - band) return true;
    if (threshold > 50 + band) return false;
    return previous ?? threshold <= 50;
  }

  /// The threshold after dragging [dx] px from [start]: 1 per bar %, 0–100.
  static int valueAfterDrag({
    required int start,
    required double dx,
    required double barWidth,
  }) {
    if (barWidth <= 0) return start;
    return (start + dx / barWidth * 100).round().clamp(0, 100);
  }
}
