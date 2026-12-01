import 'package:meta/meta.dart';

/// One accelerometer reading in the device's own axes, in m/s², including
/// gravity, as `sensors_plus` gives it on Android and iOS: the reaction to
/// gravity, so a phone held upright in portrait reads y ≈ +9.8 (x to the
/// right of the screen, y to its top, z out of it).
@immutable
class AccelerationSample {
  const new({
    required this.x,
    required this.y,
    required this.z,
    required this.seconds,
  });

  final double x;
  final double y;
  final double z;

  /// When it was measured, in seconds (only differences matter).
  final double seconds;
}
