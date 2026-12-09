import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/domain/pet/pet_activity.dart';

/// Everything the painter needs to draw one frame of the elephant (plan
/// 004, HU-02). Lengths are logical px unless said otherwise; angles
/// radians (clockwise); shares 0–1.
@immutable
class ElephantPose {
  const new({
    required this.rect,
    required this.facing,
    required this.sway,
    required this.bob,
    required this.trunkSwing,
    required this.trunkRaise,
    required this.trunkHang,
    required this.trunkCurl,
    required this.earSpread,
    required this.earDroop,
    required this.sit,
    required this.lie,
    required this.rear,
    required this.legLift,
    required this.activity,
    required this.eyeOpen,
    required this.smile,
    required this.tears,
    required this.tearPhase,
    required this.sprayPhase,
    required this.snorePhase,
    required this.breath,
    required this.shake,
  });

  /// Where the elephant stands, its feet on the bottom edge.
  final Rect rect;

  /// 1 facing right, −1 left.
  final int facing;

  /// How far the body rocks with its heavy steps.
  final double sway;

  /// How high the body bobs over its legs, 0–1 of its bob.
  final double bob;

  /// How far the trunk swings from where it hangs or points.
  final double trunkSwing;

  /// The trunk raised up on its side (tricks), hanging straight down (sad)
  /// or curled on the floor (asleep); 0 for all: down, curling in.
  final double trunkRaise;
  final double trunkHang;
  final double trunkCurl;

  /// The ears opened wide (flapping); drooping (sad).
  final double earSpread;
  final double earDroop;

  /// Sitting (sad); lying down (asleep); reared up on its back legs.
  final double sit;
  final double lie;
  final double rear;

  /// How high each of its four feet is, left to right, in sketch units.
  final List<double> legLift;

  final PetActivity activity;

  /// 1 open; 0.1 in a blink.
  final double eyeOpen;

  /// Happy closed eyes (a trick).
  final bool smile;
  final bool tears;

  /// Where a falling tear is, 0–1.
  final double tearPhase;

  /// How far the spray is, 0–1; null without one.
  final double? sprayPhase;

  /// Where the "z" are, 0–1; null awake.
  final double? snorePhase;

  /// Vertical scale of the body while asleep (1 = none).
  final double breath;

  /// Sideways offset of the alert's shake.
  final double shake;
}
