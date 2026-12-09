import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/domain/pet/pet_activity.dart';

/// Everything the painter needs to draw one frame of the fox (HU-13).
/// Lengths are logical px; angles radians; shares 0–1.
@immutable
class FoxPose {
  const new({
    required this.rect,
    required this.facing,
    required this.turn,
    required this.lift,
    required this.stretch,
    required this.sit,
    required this.earDroop,
    required this.tailAngle,
    required this.activity,
    required this.eyeOpen,
    required this.armRaise,
    required this.tears,
    required this.tearPhase,
    required this.heartPhase,
    required this.snorePhase,
    required this.breath,
    required this.shake,
  });

  /// Where the fox stands, its feet on the bottom edge (before [lift]).
  final Rect rect;

  /// 1 facing right, −1 left.
  final int facing;

  /// Horizontal scale while it spins round: 1 → −1 → 1.
  final double turn;

  /// How high it is off the floor.
  final double lift;

  /// Vertical scale of the body: under 1 when it lands (squash).
  final double stretch;

  /// 0 standing, 1 sitting.
  final double sit;

  /// 0 ears up, 1 ears down (sad).
  final double earDroop;

  /// Swing of the tail.
  final double tailAngle;

  /// What it is doing: it sets the eyes and the mouth (open and "ω"
  /// walking, smiling with the mouth open in a trick, crying, asleep).
  final PetActivity activity;

  /// How open the eyes are while walking: 1 open, near 0 in a blink.
  final double eyeOpen;

  /// The waving paw raised this much; 0 at its side.
  final double armRaise;

  /// Tears falling ([tearPhase] along their path).
  final bool tears;
  final double tearPhase;

  /// The heart of the heart jump going up, 0–1; null without it.
  final double? heartPhase;

  /// The "z" of the sleeping fox floating up, 0–1; null awake.
  final double? snorePhase;

  /// Breathing while asleep: vertical scale of the body (1 = none).
  final double breath;

  /// Sideways offset of the whole area after an alert (HU-03).
  final double shake;
}
