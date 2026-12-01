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
}
