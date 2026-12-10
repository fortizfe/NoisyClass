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

  /// Widest the pill may be: from the mark to the far end of the bar on the
  /// text side, plus [anchor] (its padding on the mark side).
  static double maxPillWidth({
    required int threshold,
    required double barWidth,
    required bool textOnRight,
    required double anchor,
  }) {
    final mark = markX(threshold: threshold, barWidth: barWidth);
    return (textOnRight ? barWidth - mark : mark) + anchor;
  }

  /// Left edge of a pill [pillWidth] wide whose mark sits [anchor] from its
  /// edge on the mark side: markX - anchor (text right) or
  /// markX + anchor - pillWidth (text left).
  static double pillLeft({
    required int threshold,
    required double barWidth,
    required double pillWidth,
    required bool textOnRight,
    required double anchor,
  }) {
    final mark = markX(threshold: threshold, barWidth: barWidth);
    return textOnRight ? mark - anchor : mark + anchor - pillWidth;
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
