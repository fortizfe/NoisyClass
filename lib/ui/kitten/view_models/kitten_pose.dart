import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/domain/pet/pet_activity.dart';

/// Everything the painter needs to draw one frame of the kitten (plan 009,
/// HU-01). Lengths are sketch units unless said otherwise; angles radians
/// (clockwise); shares 0–1. Its postures ([sit], [stretch], [curl],
/// [chase]) are weights between the placements of its pieces in the
/// sketch.
@immutable
class KittenPose {
  const new({
    required this.rect,
    required this.facing,
    required this.bob,
    required this.legLift,
    required this.tailSwing,
    required this.sit,
    required this.stretch,
    required this.curl,
    required this.chase,
    required this.turn,
    required this.earDroop,
    required this.yarn,
    required this.yarnShift,
    required this.yarnSpin,
    required this.bat,
    required this.wash,
    required this.rub,
    required this.lick,
    required this.yawn,
    required this.activity,
    required this.eyeOpen,
    required this.smile,
    required this.tears,
    required this.tearPhase,
    required this.snorePhase,
    required this.breath,
    required this.shake,
  });

  /// The happy kitten of the sketch, standing still in [rect] facing right
  /// (the theme picker's preview).
  const new still(this.rect)
    : facing = 1,
      bob = 0,
      legLift = const [0, 0, 0, 0],
      tailSwing = 0,
      sit = 0,
      stretch = 0,
      curl = 0,
      chase = 0,
      turn = 0,
      earDroop = 0,
      yarn = 0,
      yarnShift = 0,
      yarnSpin = 0,
      bat = 0,
      wash = 0,
      rub = 0,
      lick = false,
      yawn = 0,
      activity = PetActivity.walking,
      eyeOpen = 1,
      smile = false,
      tears = false,
      tearPhase = 0,
      snorePhase = null,
      breath = 1,
      shake = 0;

  /// Where the kitten is (logical px), its feet on the bottom edge: every
  /// pose fits.
  final Rect rect;

  /// 1 facing right, −1 left.
  final int facing;

  /// How high the body bobs over its legs, 0–1 of its bob.
  final double bob;

  /// How high each of its four feet steps, left to right.
  final List<double> legLift;

  /// How far its tail swings on its base.
  final double tailSwing;

  /// Sitting (sad, washing); stretching; curled up asleep; chasing its
  /// tail (its tail curled to its face, its head turned to it).
  final double sit;
  final double stretch;
  final double curl;
  final double chase;

  /// How far it has turned round after its tail (radians, forwards): its
  /// width goes by the cosine of it.
  final double turn;

  /// The ears flat (sad).
  final double earDroop;

  /// How much of its ball of yarn shows, how far it rolled out (the way it
  /// faces) and how far it spun.
  final double yarn;
  final double yarnShift;
  final double yarnSpin;

  /// Its front paw raised to bat the yarn (0 down, 1 at the top).
  final double bat;

  /// Its paw at its face (washing), and its rub, −1 to 1.
  final double wash;
  final double rub;

  /// The tongue out (washing).
  final bool lick;

  /// Its mouth wide open (stretching).
  final double yawn;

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

  /// Sideways offset of the alert's shake (logical px).
  final double shake;
}
