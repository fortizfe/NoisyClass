import 'dart:math' as math;

/// Fewest balls on any screen.
const int minBallCount = 25;

/// Most balls on any screen.
const int maxBallCountCap = 250;

/// Mean ball radius bounds (logical px), before the theme's size factor.
const double minMeanBallRadius = 14;
const double maxMeanBallRadius = 30;

/// Fraction of the play area the balls cover at the maximum.
const double _maxCoverage = 0.40;

/// E[(r/r̄)²] when each radius is r̄ × uniform[0.7, 1.3].
const double _radiusSpread = 1.03;

/// Share of the maximum used in automatic mode.
const double _autoShare = 0.6;

/// Mean ball radius for a [width] × [height] play area (logical px):
/// √area / 45 between 14 and 30, times the theme's [sizeFactor].
double meanBallRadius(double width, double height, {double sizeFactor = 1}) =>
    (math.sqrt(_area(width, height)) / 45).clamp(
      minMeanBallRadius,
      maxMeanBallRadius,
    ) *
    sizeFactor;

/// Most balls that fit the area: 40 % of it covered, between 25 and 250.
int maxBallCount(double width, double height, {double sizeFactor = 1}) {
  final radius = meanBallRadius(width, height, sizeFactor: sizeFactor);
  final fit =
      (_maxCoverage * _area(width, height)) /
      (math.pi * radius * radius * _radiusSpread);
  return fit.floor().clamp(minBallCount, maxBallCountCap);
}

/// Automatic count: 60 % of the maximum, at least 25.
int autoBallCount(double width, double height, {double sizeFactor = 1}) {
  final max = maxBallCount(width, height, sizeFactor: sizeFactor);
  return (_autoShare * max).round().clamp(minBallCount, max);
}

/// The count to show: [manual] (the saved setting) cut to this screen's
/// maximum, or the automatic count when there is none. The saved value is
/// not changed.
int effectiveBallCount(
  double width,
  double height, {
  int? manual,
  double sizeFactor = 1,
}) {
  if (manual == null) {
    return autoBallCount(width, height, sizeFactor: sizeFactor);
  }
  final max = maxBallCount(width, height, sizeFactor: sizeFactor);
  return manual.clamp(minBallCount, max);
}

double _area(double width, double height) =>
    math.max(0, width) * math.max(0, height);
