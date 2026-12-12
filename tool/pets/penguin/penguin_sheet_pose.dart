import 'dart:math' as math;

import 'penguin_sheet_eyes.dart';

/// The Little penguin's pose in one frame of its sheet. It depends only on
/// the state and the frame ([PenguinSheetPose.of]): no clock, no random.
///
/// Lengths are in cell pixels, angles in radians.
class PenguinSheetPose {
  /// Standing still, as in `idle`: the pose the once rows start from.
  new standing();

  /// Frame [frame] of the [frames] of [state].
  ///
  /// Loop rows take `t = frame / frames`, a whole period without repeating
  /// the first frame. Once rows take `u = frame / (frames - 1)`: they start
  /// standing, tricks end standing, and `sad-enter` and `sleep-enter` end
  /// on the first frame of `sad` and `sleep`.
  factory of(String state, int frame, int frames) {
    final p = PenguinSheetPose.standing();
    final t = frame / frames;
    final u = frames > 1 ? frame / (frames - 1) : 0.0;
    switch (state) {
      case 'walk':
        // A waddle: it rocks from foot to foot, one always on the ground.
        final s = math.sin(_tau * t);
        p
          ..tilt = 0.09 * s
          // Rocking round the point between its feet would sink the foot
          // it leans on; lift it by as much, so it stays on the ground.
          ..lift = 36 * math.sin(0.09 * s.abs())
          ..feet = (math.max(0, s) * 10, math.max(0, -s) * 10)
          ..wingFar = 0.75 + 0.12 * s
          ..wingNear = 0.75 - 0.12 * s;
      case 'idle':
        if (frame == 1) p.eyes = PenguinSheetEyes.blink;
      case 'sad-enter':
        p._sad(_ease(u), 0);
      case 'sad':
        p._sad(1, t);
      case 'sleep-enter':
        p._sleep(_ease(u), 0);
      case 'sleep':
        p._sleep(1, t);
      case 'trick-belly-slide':
        // Stand · lean and lie · slide back and forth in place · up · stand.
        const lie = [0.0, 0.45, 1, 1, 1, 1, 1, 1, 1, 0.55, 0.15, 0];
        p
          ..lie = lie[frame].toDouble()
          ..shiftX = frame >= 3 && frame <= 8
              ? 14 * math.sin(_tau * (frame - 3) / 6)
              : 0
          ..wingFar = _lerp(0.25, -0.5, p.lie)
          ..wingNear = p.wingFar
          ..eyes = p.lie > 0 ? PenguinSheetEyes.happy : PenguinSheetEyes.open;
      case 'trick-flap':
        // Three happy flaps between standing frames.
        final flapping = frame > 0 && frame < frames - 1;
        final phase = _tau * 3 * (frame - 1) / (frames - 2);
        final wing = flapping ? 0.8 + 0.6 * math.cos(phase) : 0.0;
        p
          ..wingFar = 0.25 + wing
          ..wingNear = 0.25 + wing;
        if (flapping) {
          p
            ..eyes = PenguinSheetEyes.happy
            ..squash = 1 + 0.02 * math.sin(phase);
        }
      case 'trick-wave':
        // The gentle trick: the near flipper up, three waves, down.
        const up = [0.0, 0.5, 1, 1, 1, 1, 1, 1, 1, 1, 0.5, 0];
        final raised = up[frame].toDouble();
        final waving = frame >= 2 && frame <= 9;
        p
          ..wingNear =
              0.25 +
              1.3 * raised +
              (waving ? 0.25 * math.sin(_tau * 3 * (frame - 2) / 8) : 0)
          ..headTilt = -0.06 * raised
          ..eyes = raised > 0 ? PenguinSheetEyes.happy : PenguinSheetEyes.open;
      case 'trick-hop-spin':
        // Stand · crouch · in the air, turning once · land · squash · stand.
        const lift = [0.0, 0, 22, 40, 46, 40, 22, 0, 0, 0];
        const squash = [1.0, 0.9, 1.04, 1, 1, 1, 1.02, 0.92, 0.97, 1];
        final inAir = frame >= 2 && frame <= 6;
        p
          ..lift = lift[frame].toDouble()
          ..squash = squash[frame].toDouble()
          ..spin = inAir ? _tau * (frame - 1) / 6 : 0
          ..wingFar = inAir ? 1.1 : 0.25
          ..wingNear = p.wingFar
          ..eyes = frame >= 1 && frame <= 8
              ? PenguinSheetEyes.happy
              : PenguinSheetEyes.open;
    }
    return p;
  }

  static const double _tau = 2 * math.pi;

  /// Rocks to the sides around the point between its feet.
  double tilt = 0;

  /// Up from the ground (a hop).
  double lift = 0;

  /// Vertical squash (1 is none); it widens as it squashes.
  double squash = 1;

  /// Sideways, sliding in place.
  double shiftX = 0;

  /// Turning round (a whole turn is 2π).
  double spin = 0;

  /// 0 standing, 1 lying on its belly.
  double lie = 0;

  /// 0 standing, 1 sitting on its belly asleep.
  double sit = 0;

  /// The head, lowered and tilted.
  double headDy = 0;
  double headTilt = 0;

  /// The flippers, out from the body: 0 hanging, about 1.5 up.
  double wingFar = 0.25;
  double wingNear = 0.25;

  /// How high each foot is lifted (far, near).
  (double, double) feet = (0, 0);
  PenguinSheetEyes eyes = PenguinSheetEyes.open;

  /// Where the tear is down the cheek (0 to 1), or none.
  double? tear;

  void _sad(double s, double t) {
    squash = 1 - 0.07 * s;
    headDy = 14 * s;
    headTilt = 0.1 * s;
    wingFar = wingNear = _lerp(0.25, 0.05, s);
    eyes = s > 0.3 ? PenguinSheetEyes.sad : PenguinSheetEyes.open;
    if (s >= 1) {
      // Crying, with a soft sob: the feet stay down.
      tear = t;
      squash -= 0.015 * math.sin(2 * _tau * t).abs();
    }
  }

  void _sleep(double s, double t) {
    sit = s;
    headDy = 30 * s;
    headTilt = 0.18 * s;
    wingFar = wingNear = _lerp(0.25, -0.05, s);
    eyes = s > 0.4 ? PenguinSheetEyes.sleep : PenguinSheetEyes.open;
    if (s >= 1) squash = 1 + 0.02 * math.sin(_tau * t);
  }

  static double _lerp(double a, double b, double t) => a + (b - a) * t;
  static double _ease(double t) => t * t * (3 - 2 * t);
}
