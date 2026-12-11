import 'package:material_ui/material_ui.dart';

/// Motion of design.md §2.5 used so far. The only place with durations and
/// curves.
abstract final class MotionTokens {
  /// Press feedback on pointer-down.
  static const Duration press = Duration(milliseconds: 120);
  static const Curve pressCurve = Cubic(0.23, 1, 0.32, 1);
  static const double pressScale = 0.96;

  /// Reduced motion: dim instead of scaling.
  static const double pressOpacity = 0.6;

  /// State changes and texts.
  static const Duration fade = Duration(milliseconds: 200);

  /// A new star (plan 005): a pop up to [starPopScale] and back, and a
  /// glow that fades out once, all in under a second.
  static const Duration starPop = Duration(milliseconds: 600);
  static const double starPopScale = 1.35;
  static const Curve starPopUpCurve = Curves.easeOut;
  static const Curve starPopDownCurve = Curves.elasticOut;

  /// The glow's starting opacity and its blur radius.
  static const double starGlowOpacity = 0.6;
  static const double starGlowBlur = 12;
  static const Curve fadeCurve = Curves.easeOut;

  /// Meter bar between level samples.
  static const Duration meterFollow = Duration(milliseconds: 120);
  static const Curve meterFollowCurve = Curves.easeOut;

  // Alert (HU-03, design.md §2.5 and §4.4).

  /// How long the message stays on screen; the balls look angry meanwhile.
  static const Duration alertMessage = Duration(seconds: 2);

  /// The message appears with a playful spring (the bounce is justified:
  /// it is the fun moment) from [alertInScale] to 1, fading in.
  static final SpringDescription alertIn =
      SpringDescription.withDurationAndBounce(
        duration: const Duration(milliseconds: 450),
        bounce: 0.35,
      );
  static const double alertInScale = 0.6;

  /// It leaves shrinking slightly to [alertOutScale] while fading out,
  /// with the strong ease-out of [pressCurve] (user decision 2026-11-30:
  /// ease-out, responsive from the first frame).
  static const Duration alertOut = Duration(milliseconds: 250);
  static const Curve alertOutCurve = pressCurve;
  static const double alertOutScale = 0.96;

  /// The play area shakes sideways: [alertShakeAmplitude] px fading
  /// linearly to 0 at [alertShakeFrequency] Hz. Translation only: no change
  /// of brightness (no flashes).
  static const Duration alertShake = Duration(milliseconds: 500);
  static const double alertShakeAmplitude = 6;
  static const double alertShakeFrequency = 12;

  /// Settings sheet and side panel: in and out the same side, no bounce
  /// (a critically damped 0.35 s spring, as a curve).
  static const Duration sheet = Duration(milliseconds: 350);
  static const Curve sheetCurve = Cubic(0.32, 0.72, 0, 1);

  // Theme change (HU-08, design.md §2.5 `themeSwap`).

  /// The balls fade out with the old theme, the new one is put in while
  /// they are invisible and they fade back in: 250 ms in all. Opacity of
  /// the balls only (the background never changes, so it never goes
  /// through white or black); the same with reduced motion (design.md §7).
  static const Duration themeSwapOut = Duration(milliseconds: 120);
  static const Duration themeSwapIn = Duration(milliseconds: 130);
  static const Curve themeSwapCurve = Curves.easeInOut;

  /// The fox's landscape going from day to night (or back) when the
  /// system's light / dark mode changes (plan 002, HU-03): a short fade of
  /// its colours, no flash.
  static const Duration landscapeFade = Duration(milliseconds: 300);

  // The fox's living sky (plan 002, HU-04), as in the approved sketch.
  /// The sun (or moon) changing face: a soft blend, no flash.
  static const Duration skyFace = Duration(milliseconds: 400);

  /// Day to night while the fox sleeps, and back: gradual, reversible.
  static const Duration skyNight = Duration(seconds: 3);

  /// How the colours follow the night: gentle at both ends, never past it.
  static const Curve skyNightCurve = Curves.easeInOut;

  /// The clouds drift at this share of the fox's walking speed.
  static const double cloudDriftShare = 0.1;

  // The pets of the pet themes: the fox (HU-13) and the bunny (plan 003).
  // Procedural: everything is a function of time, no keyframes. The pet*
  // tokens are shared; the fox* and bunny* ones are each pet's own.

  /// Walking speed, in pet heights per second (on average for the bunny's
  /// hops); slower with reduced motion.
  static const double petWalkSpeed = 0.6;
  static const double petReducedWalkSpeed = 0.3;

  /// One hop while walking (none with reduced motion), and how high, as a
  /// share of the fox's height.
  static const Duration foxHop = Duration(milliseconds: 500);
  static const double foxHopHeight = 0.08;

  /// How far the body squashes when it lands (1 = none).
  static const double foxLandingSquash = 0.94;

  /// Time constant of every change of posture (sitting down, ears
  /// drooping): smooth, never a jump.
  static const Duration petPoseBlend = Duration(milliseconds: 120);

  /// Tail wag period and swing (radians); sitting and wagging is faster.
  static const Duration foxTailWag = Duration(milliseconds: 1000);
  static const Duration foxFastTailWag = Duration(milliseconds: 400);
  static const double foxTailSwing = 0.2;
  static const double foxFastTailSwing = 0.35;

  /// A blink every few seconds, this long.
  static const Duration petBlinkEvery = Duration(seconds: 4);
  static const Duration petBlink = Duration(milliseconds: 150);

  /// The tricks: how long each lasts.
  static const Duration petWave = Duration(milliseconds: 1600);
  static const Duration foxSpin = Duration(milliseconds: 1000);
  static const Duration foxHeartJump = Duration(milliseconds: 1200);
  static const Duration foxSitWag = Duration(milliseconds: 2400);

  /// Paw strokes in a wave, and the jump of the heart trick (share of the
  /// fox's height).
  static const int petWaveStrokes = 3;
  static const double foxHeartJumpHeight = 0.35;

  /// A tear falls this long; asleep, a "z" floats up this long; asleep,
  /// one breath.
  static const Duration petTear = Duration(milliseconds: 1600);
  static const Duration petSnore = Duration(milliseconds: 3000);
  static const Duration petBreath = Duration(milliseconds: 3200);

  /// Where a tear and the "z" stay with reduced motion (0–1 of their path).
  static const double petStillTear = 0.35;
  static const double petStillSnore = 0.5;

  // Plan 003, HU-01: the bunny of the "Little bunny" theme, as in the
  // approved sketch.

  /// One hop in the air and the rest on the floor after it; how high, as a
  /// share of the bunny's height; how far the body squashes when it lands.
  static const Duration bunnyHop = Duration(milliseconds: 450);
  static const Duration bunnyHopRest = Duration(milliseconds: 300);
  static const double bunnyHopHeight = 0.16;
  static const double bunnyLandingSquash = 0.9;

  /// The ears lean back this much (radians) at the top of a hop.
  static const double bunnyHopEarSway = 0.2;

  /// The tricks: how long each lasts (the wave is the shared [petWave]).
  static const Duration bunnyBinky = Duration(milliseconds: 1300);
  static const Duration bunnyFaceWash = Duration(milliseconds: 2000);
  static const Duration bunnyEarsNose = Duration(milliseconds: 1800);

  /// The binky: how high (share of the bunny's height) and how far it
  /// twists in the air (radians).
  static const double bunnyBinkyHeight = 0.4;
  static const double bunnyBinkyTwist = 0.5;

  /// Washing its face: paw rubs in the trick. Wiggling: ear swings and nose
  /// twitches in the trick, and how far the ears swing (radians).
  static const int bunnyFaceRubs = 4;
  static const int bunnyEarWiggles = 3;
  static const int bunnyNoseTwitches = 5;
  static const double bunnyEarWiggle = 0.3;

  // Plan 004, HU-02: the elephant of the "Little elephant" theme, as in
  // the sketch the user approved on 2026-12-09.

  /// Its heavy steps: one stride (both pairs of legs) takes this long; the
  /// body sways this far (radians) and bobs this much (sketch units), the
  /// trunk swings this far, a foot lifts this high (sketch units) and it
  /// never leaves the floor.
  static const Duration elephantStride = Duration(milliseconds: 1600);
  static const double elephantSway = 0.045;
  static const double elephantBob = 2;
  static const double elephantTrunkSwing = 0.16;
  static const double elephantStepHeight = 6;

  /// The tricks: how long each lasts (the wave is the shared [petWave]).
  static const Duration elephantSpray = Duration(milliseconds: 2200);
  static const Duration elephantEarFlap = Duration(milliseconds: 1600);
  static const Duration elephantRearUp = Duration(milliseconds: 2400);

  /// Flapping: ear beats in the trick. Rearing: how far it tilts back
  /// (radians) and how high that takes its ears (share of its height).
  /// The trunk wave: how far the raised trunk swings (radians).
  static const int elephantEarFlaps = 4;
  static const double elephantRearAngle = 0.28;
  static const double elephantRearRise = 0.18;
  static const double elephantTrunkWave = 0.3;

  // Plan 008, HU-01: the panda of the "Little panda" theme, as in the
  // sketch the user approved on 2026-12-11. None of them changes any
  // brightness: no flashes.

  /// Its clumsy waddle: one stride takes this long; the whole panda rocks
  /// this far (radians) on the middle of its feet, bobs this much and
  /// shuffles each foot this high (sketch units); it lurches this much
  /// faster and slower twice a stride, as fast as the fox on average.
  static const Duration pandaStride = Duration(milliseconds: 1400);
  static const double pandaSway = 0.09;
  static const double pandaBob = 2;
  static const double pandaStepHeight = 4;
  static const double pandaLurch = 0.3;

  /// The tricks: how long each lasts (the wave is the shared [petWave]).
  /// Eating: bites in the trick. The roll: how far the ball rolls out and
  /// back (sketch units). Belly up: kicks in the trick.
  static const Duration pandaEatBamboo = Duration(milliseconds: 2600);
  static const int pandaBites = 4;
  static const Duration pandaRoll = Duration(milliseconds: 1400);
  static const double pandaRollShift = 14;
  static const Duration pandaBellyUp = Duration(milliseconds: 2400);
  static const int pandaKicks = 4;

  // Plan 009, HU-01: the kitten of the "Kitten" theme, as in the sketch the
  // user approved on 2026-12-11. None of them changes any brightness: no
  // flashes.

  /// Its light trot: one stride takes this long; the body bobs this much
  /// and each pair of feet steps this high (sketch units), as fast as the
  /// fox. Its tail up swings this far (radians) on its base, faster while
  /// it plays with its yarn.
  static const Duration kittenStride = Duration(milliseconds: 900);
  static const double kittenBob = 3;
  static const double kittenStepHeight = 5;
  static const Duration kittenTailWag = Duration(milliseconds: 1800);
  static const Duration kittenFastTailWag = Duration(milliseconds: 600);
  static const double kittenTailSwing = 0.12;

  /// The tricks: how long each lasts. The yarn: bats in the trick and how
  /// far the ball rolls out (sketch units). Washing: rubs in the trick.
  /// Chasing its tail: whole turns in the trick.
  static const Duration kittenChaseYarn = Duration(milliseconds: 2400);
  static const int kittenBats = 3;
  static const double kittenYarnRoll = 12;
  static const Duration kittenWashFace = Duration(milliseconds: 2000);
  static const int kittenRubs = 4;
  static const Duration kittenStretch = Duration(milliseconds: 2400);
  static const Duration kittenChaseTail = Duration(milliseconds: 1600);
  static const int kittenChaseTurns = 2;
}
