import 'dart:math' as math;

/// How the bunny of the "Little bunny" theme moves (plan 003, HU-01): a
/// short hop of [hopSeconds] in the air, then a rest of [restSeconds] on
/// the floor, over and over, always the same (the level never changes it).
/// It only moves forward in the air, so that on average it goes as fast as
/// a steady walk.
class BunnyHops {
  const new({required this.hopSeconds, required this.restSeconds});

  final double hopSeconds;
  final double restSeconds;

  double get _cycle => hopSeconds + restSeconds;

  /// How far the hop is at [time], 0–1; null while resting.
  double? phase(double time) {
    final t = time % _cycle;
    return t < hopSeconds ? t / hopSeconds : null;
  }

  /// How far the rest after a hop is at [time], 0–1; null in the air.
  double? restPhase(double time) {
    final t = time % _cycle;
    return t < hopSeconds ? null : (t - hopSeconds) / restSeconds;
  }

  /// How far it has gone by [time], in seconds of a steady walk: it gains
  /// faster than time in the air and nothing on the floor, as much as time
  /// over each hop and its rest.
  double travelled(double time) {
    final cycles = (time / _cycle).floorToDouble();
    final t = time - cycles * _cycle;
    return cycles * _cycle + math.min(t, hopSeconds) * _cycle / hopSeconds;
  }

  /// How fast it moves on average from [from] to [to], as a share of a
  /// steady walk: faster in the air, still on the floor, 1 over a whole
  /// hop and its rest. Any step, however long, gets its share.
  double gait(double from, double to) => to > from
      ? (travelled(to) - travelled(from)) / (to - from)
      : (phase(to) == null ? 0 : _cycle / hopSeconds);

  /// How high it is at [time]: 0 on the floor, 1 at the top of a hop.
  double height(double time) => switch (phase(time)) {
    final p? => math.sin(math.pi * p),
    null => 0,
  };
}
