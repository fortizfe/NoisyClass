import 'dart:math' as math;

import 'package:noisyclass/domain/pet/pet_activity.dart';
import 'package:noisyclass/domain/pet/sky_mood.dart';

/// The living sky of the fox's landscape (plan 002, HU-04), derived from
/// what the fox does, never from rules of its own:
///
/// - the sun (or the moon) smiles, looks sad while the fox is sad, and
///   closes its eyes while the fox sleeps: each face has a [weight] (0–1)
///   that moves towards it in [faceSeconds];
/// - while the fox sleeps, [night] (0 day – 1 night) goes up in
///   [nightSeconds], and back down when it wakes, from wherever it is;
/// - the clouds drift: [cloudShift] is a share (0–1) of one trip across;
/// - the snow falls (plan 019, HU-02, only the landscapes with a
///   snowfall draw it): [snowShift] is a share (0–1) of one fall, at its
///   own rate, not the clouds' (theirs depends on the area's width).
///
/// Not animated (the "Animated background" setting off, or reduced
/// motion): it goes back to a smiling day with the same smooth changes,
/// and the clouds and the snow stay where they are.
class PetSky {
  new({required this.faceSeconds, required this.nightSeconds});

  final double faceSeconds;
  final double nightSeconds;

  final Map<SkyMood, double> _weights = {
    for (final mood in SkyMood.values) mood: mood == SkyMood.happy ? 1 : 0,
  };
  double _night = 0;
  double _cloudShift = 0;
  double _snowShift = 0;
  bool _nightChanged = false;

  /// How much of [mood]'s face shows, 0–1.
  double weight(SkyMood mood) => _weights[mood]!;

  double get night => _night;
  double get cloudShift => _cloudShift;
  double get snowShift => _snowShift;

  /// Whether the last [advance] moved the [night] (the hills only repaint
  /// then).
  bool get nightChanged => _nightChanged;

  /// [dt] seconds went by, the fox doing [activity]; the clouds drift at
  /// [cloudRate] trips a second and the snow falls at [snowRate] falls a
  /// second. Whether anything changed.
  bool advance(
    double dt, {
    required PetActivity activity,
    required bool animated,
    required double cloudRate,
    double snowRate = 0,
  }) {
    final target = _mood(activity, animated);
    var changed = false;
    for (final mood in SkyMood.values) {
      final now = _weights[mood]!;
      final next = _towards(now, mood == target ? 1 : 0, dt / faceSeconds);
      _weights[mood] = next;
      changed |= next != now;
    }
    final night = _towards(
      _night,
      _nightTarget(activity, animated),
      dt / nightSeconds,
    );
    _nightChanged = night != _night;
    _night = night;
    if (animated && cloudRate > 0) {
      _cloudShift = (_cloudShift + dt * cloudRate) % 1;
      changed = true;
    }
    if (animated && snowRate > 0) {
      _snowShift = (_snowShift + dt * snowRate) % 1;
      changed = true;
    }
    return changed || _nightChanged;
  }

  /// Straight to where [activity] leads, with no change in between (the
  /// fox comes on screen). The clouds and the snow stay where they are.
  void settle({required PetActivity activity, required bool animated}) {
    final target = _mood(activity, animated);
    for (final mood in SkyMood.values) {
      _weights[mood] = mood == target ? 1 : 0;
    }
    _night = _nightTarget(activity, animated);
  }

  static SkyMood _mood(PetActivity activity, bool animated) => !animated
      ? SkyMood.happy
      : switch (activity) {
          PetActivity.sad => SkyMood.sad,
          PetActivity.sleeping => SkyMood.asleep,
          PetActivity.walking || PetActivity.trick => SkyMood.happy,
        };

  static double _nightTarget(PetActivity activity, bool animated) =>
      animated && activity == PetActivity.sleeping ? 1 : 0;

  static double _towards(double value, double target, double step) =>
      value < target
      ? math.min(target, value + step)
      : math.max(target, value - step);
}
