import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/domain/pet/pet_activity.dart';

/// Everything the painter needs to draw one frame of the panda (plan 008,
/// HU-01). Lengths are logical px unless said otherwise; angles radians
/// (clockwise); shares 0–1. Its postures ([sit], [tuck], [back], [curl])
/// are weights between the placements of its pieces in the sketch.
@immutable
class PandaPose {
  const new({
    required this.rect,
    required this.facing,
    required this.sway,
    required this.bob,
    required this.legLift,
    required this.sit,
    required this.tuck,
    required this.rollAngle,
    required this.rollShift,
    required this.back,
    required this.kick,
    required this.curl,
    required this.earDroop,
    required this.stalk,
    required this.chew,
    required this.pawRaise,
    required this.activity,
    required this.eyeOpen,
    required this.smile,
    required this.tears,
    required this.tearPhase,
    required this.snorePhase,
    required this.breath,
    required this.shake,
  });

  /// The happy panda of the sketch, standing still in [rect] facing right
  /// (the theme picker's preview).
  const new still(this.rect)
    : facing = 1,
      sway = 0,
      bob = 0,
      legLift = const [0, 0, 0, 0],
      sit = 0,
      tuck = 0,
      rollAngle = 0,
      rollShift = 0,
      back = 0,
      kick = 0,
      curl = 0,
      earDroop = 0,
      stalk = 0,
      chew = null,
      pawRaise = 0,
      activity = PetActivity.walking,
      eyeOpen = 1,
      smile = false,
      tears = false,
      tearPhase = 0,
      snorePhase = null,
      breath = 1,
      shake = 0;

  /// Where the panda is, its feet on the bottom edge: every pose fits.
  final Rect rect;

  /// 1 facing right, −1 left.
  final int facing;

  /// How far it rocks on the middle of its feet with its waddle.
  final double sway;

  /// How high the body bobs over its legs, 0–1 of its bob.
  final double bob;

  /// How high each of its four feet shuffles, left to right, in sketch
  /// units.
  final List<double> legLift;

  /// Sitting (sad, eating, waving); curled into a ball (the roll); on its
  /// back (belly up); curled up asleep.
  final double sit;
  final double tuck;
  final double back;
  final double curl;

  /// How far the ball has rolled over (radians, forwards) and how far it
  /// went out (sketch units, the way it faces).
  final double rollAngle;
  final double rollShift;

  /// Its legs kicking on its back, −1 to 1.
  final double kick;

  /// The ears down (sad).
  final double earDroop;

  /// How much of its bamboo stalk shows (eating).
  final double stalk;

  /// Where the bite is, 0–1; null when not eating.
  final double? chew;

  /// The waving paw raised (0 down, 1 at the top of a wave).
  final double pawRaise;

  final PetActivity activity;

  /// 1 open; 0.1 in a blink.
  final double eyeOpen;

  /// Happy closed eyes (a trick).
  final bool smile;
  final bool tears;

  /// Where a falling tear is, 0–1.
  final double tearPhase;

  /// Where the "z" are, 0–1; null awake.
  final double? snorePhase;

  /// Vertical scale of the body while asleep (1 = none).
  final double breath;

  /// Sideways offset of the alert's shake.
  final double shake;
}
