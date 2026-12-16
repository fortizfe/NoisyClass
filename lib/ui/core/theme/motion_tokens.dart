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

  /// A popover (the countdown's control, plan 012) grows from this scale
  /// to 1 while fading in ([fade], [pressCurve]); only fades with reduced
  /// motion.
  static const double popoverScale = 0.96;

  /// How often the countdown's ribbon moves while running (plan 012): a
  /// tick rate, not a transition (`CountdownViewModel`'s timer).
  static const Duration countdownTick = Duration(milliseconds: 100);

  /// The countdown's red pulse after 00:00 (plan 012, HU-03): half a beat,
  /// from opacity 1 to [countdownPulseMinOpacity] and back in as long, so
  /// one beat a second (WCAG 2.3.1: far from 3 flashes a second). Gentle at
  /// both ends: it breathes, it does not blink. None with reduced motion.
  static const Duration countdownPulse = Duration(milliseconds: 500);
  static const Curve countdownPulseCurve = Curves.easeInOut;

  /// The pulse's dimmest point: red segments stay ≥ 3:1 over the glass.
  static const double countdownPulseMinOpacity = 0.7;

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

  /// Plan 019, HU-02: the slowest snowflakes take this long to fall
  /// across the play area (the others, half), whatever its size.
  static const double snowFallSeconds = 14;

  // The pets: every one is drawn from its pet sheet (plans 010 and 011);
  // its blinks, tears and breath are in the sheet. These shared tokens are
  // how it moves across its area and the app's "z" over it.

  /// Walking speed, in pet heights per second; slower with reduced motion.
  static const double petWalkSpeed = 0.6;
  static const double petReducedWalkSpeed = 0.3;

  /// Asleep, a "z" floats up this long; with reduced motion it stays at
  /// this point of its path (0–1).
  static const Duration petSnore = Duration(milliseconds: 3000);
  static const double petStillSnore = 0.5;
}
