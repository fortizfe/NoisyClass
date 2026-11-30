import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:noisyclass/domain/models/acceleration_sample.dart';
import 'package:sensors_plus/sensors_plus.dart';

/// What tilting needs from the device (Android and iOS apps only: tilting
/// is out of scope on the web and desktops have no sensor): the
/// accelerometer through `sensors_plus`, and the real rotation of the
/// interface through the app's own [rotationChannel] (the accelerometer
/// axes follow the device, the balls follow the screen). Neither needs a
/// permission.
class TiltService {
  new({
    Stream<AccelerometerEvent> Function()? events,
    Stream<Object?> Function()? rotationEvents,
  }) : _events = events ?? _accelerometer,
       _rotationEvents = rotationEvents ?? _rotationChannel;

  /// Native side (android/ and ios/ runners): on listen and on every change
  /// it sends the quarter turns (0–3) of the interface from the device's
  /// natural orientation, as Android's `Display.getRotation()`
  /// (ROTATION_90 → 1). On iOS: portrait 0, landscapeRight 1,
  /// portraitUpsideDown 2, landscapeLeft 3 (UIInterfaceOrientation).
  static const String rotationChannel =
      'io.github.fortizfe.noisyclass/screen_rotation';

  final Stream<AccelerometerEvent> Function() _events;
  final Stream<Object?> Function() _rotationEvents;

  static Stream<Object?> _rotationChannel() =>
      const EventChannel(rotationChannel).receiveBroadcastStream();

  static Stream<AccelerometerEvent> _accelerometer() =>
      accelerometerEventStream(samplingPeriod: SensorInterval.gameInterval);

  bool get isSupported =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  /// Quarter turns of the interface (0–3) while listened to; anything else
  /// from the channel is ignored.
  Stream<int> screenRotations() => _rotationEvents()
      .where((event) => event is int && event >= 0 && event <= 3)
      .cast<int>();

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
