import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/domain/pet/pet_activity.dart';

/// Everything the painter needs to draw one frame of the bunny (plan 003,
/// HU-01). Lengths are logical px; angles radians (clockwise); shares 0–1.
@immutable
class BunnyPose {
  const new({
    required this.rect,
    required this.facing,
    required this.lift,
    required this.stretch,
    required this.twist,
    required this.sit,
    required this.leftEar,
    required this.rightEar,
    required this.noseTwitch,
    required this.pawsToFace,
    required this.rub,
    required this.armRaise,
    required this.activity,
    required this.eyeOpen,
    required this.tears,
    required this.tearPhase,
    required this.heartPhase,
    required this.snorePhase,
    required this.breath,
    required this.shake,
  });

  /// Where the bunny stands, its feet on the bottom edge (before [lift]).
  final Rect rect;

  /// 1 facing right, −1 left.
  final int facing;

  /// How high it is off the floor.
  final double lift;

  /// Vertical scale of the body: under 1 when it lands (squash).
  final double stretch;

  /// The binky's twist in the air.
  final double twist;

  /// 0 sitting up, 1 hunched down (sad or asleep).
  final double sit;

  /// Each ear turned on its base: up at 0.
  final double leftEar;
  final double rightEar;

  /// Scale of the nose: 1 still, more while it twitches.
  final double noseTwitch;

  /// The front paws raised to the face (washing it), 0–1, rubbing by [rub]
  /// (−1–1).
  final double pawsToFace;
  final double rub;

  /// The waving paw raised this much; 0 at its side.
  final double armRaise;

  /// What it is doing: it sets the eyes and the mouth (open and smiling
  /// hopping, happy in a trick, crying, asleep).
  final PetActivity activity;

  /// How open the eyes are while hopping: 1 open, near 0 in a blink.
  final double eyeOpen;

  /// Tears falling ([tearPhase] along their path).
  final bool tears;
  final double tearPhase;

  /// The heart of the binky going up, 0–1; null without it.
  final double? heartPhase;

  /// The "z" of the sleeping bunny floating up, 0–1; null awake.
  final double? snorePhase;

  /// Breathing while asleep: vertical scale of the body (1 = none).
  final double breath;

  /// Sideways offset of the whole area after an alert (HU-03).
  final double shake;
}
