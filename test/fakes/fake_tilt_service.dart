import 'dart:async';

import 'package:noisyclass/data/services/tilt_service.dart';
import 'package:noisyclass/domain/models/acceleration_sample.dart';

/// Accelerometer in memory: the test says whether the platform has one and
/// pushes readings with [emit] (or a sensor failure with [fail]).
class FakeTiltService implements TiltService {
  new({this.supported = true});

  bool supported;

  /// How many times the sensor was opened.
  int opens = 0;

  StreamController<AccelerationSample>? _controller;
  StreamController<int>? _rotations;

  /// Someone is listening to the sensor now.
  bool get isListening => _controller?.hasListener ?? false;

  /// Someone is listening to the screen rotation now.
  bool get isListeningToRotation => _rotations?.hasListener ?? false;

  @override
  bool get isSupported => supported;

  @override
  Stream<AccelerationSample> samples() {
    opens++;
    final controller = StreamController<AccelerationSample>();
    _controller = controller;
    return controller.stream;
  }

  @override
  Stream<int> screenRotations() {
    final controller = StreamController<int>();
    _rotations = controller;
    return controller.stream;
  }

  /// The interface is now turned [quarterTurns] from the natural
  /// orientation.
  void emitRotation(int quarterTurns) => _rotations!.add(quarterTurns);

  /// The platform has no rotation channel (not implemented natively).
  void failRotation(Object error) => _rotations!.addError(error);

  /// A reading in m/s² (sensors_plus convention), at [seconds].
  void emit(double x, double y, double z, {required double seconds}) =>
      _controller!.add(AccelerationSample(x: x, y: y, z: z, seconds: seconds));

  /// The platform reports a missing or broken sensor.
  void fail(Object error) => _controller!.addError(error);
}
