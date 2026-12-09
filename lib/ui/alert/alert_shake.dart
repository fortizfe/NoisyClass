import 'dart:math' as math;

import 'package:noisyclass/ui/core/theme/motion_tokens.dart';

/// Sideways offset (logical px) of the play area [elapsed] seconds after an
/// alert (HU-03): `MotionTokens.alertShakeAmplitude` fading linearly to 0
/// at `MotionTokens.alertShakeFrequency` Hz; 0 once
/// `MotionTokens.alertShake` is over. Shared by the balls and the fox.
double alertShakeOffset(double elapsed) {
  final total =
      MotionTokens.alertShake.inMicroseconds / Duration.microsecondsPerSecond;
  if (elapsed < 0 || elapsed >= total) return 0;
  return MotionTokens.alertShakeAmplitude *
      (1 - elapsed / total) *
      math.sin(2 * math.pi * MotionTokens.alertShakeFrequency * elapsed);
}
