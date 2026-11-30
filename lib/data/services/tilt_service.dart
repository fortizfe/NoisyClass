import 'package:flutter/foundation.dart';
import 'package:noisyclass/domain/models/acceleration_sample.dart';
import 'package:sensors_plus/sensors_plus.dart';

/// The device accelerometer through `sensors_plus` (Android and iOS apps
/// only: tilting is out of scope on the web and desktops have no sensor).
/// It needs no permission on either platform.
class TiltService {
  new({Stream<AccelerometerEvent> Function()? events})
    : _events = events ?? _accelerometer;

  final Stream<AccelerometerEvent> Function() _events;

  static Stream<AccelerometerEvent> _accelerometer() =>
      accelerometerEventStream(samplingPeriod: SensorInterval.gameInterval);

  bool get isSupported =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  /// Readings while listened to (~50 Hz). A device without accelerometer
  /// reports an error on the stream.
  Stream<AccelerationSample> samples() => _events().map(
    (event) => AccelerationSample(
      x: event.x,
      y: event.y,
      z: event.z,
      seconds:
          event.timestamp.microsecondsSinceEpoch /
          Duration.microsecondsPerSecond,
    ),
  );
}
