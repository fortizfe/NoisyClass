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

  /// Someone is listening to the sensor now.
  bool get isListening => _controller?.hasListener ?? false;

  @override
  bool get isSupported => supported;

  @override
  Stream<AccelerationSample> samples() {
    opens++;
    final controller = StreamController<AccelerationSample>();
    _controller = controller;
    return controller.stream;
  }

  /// A reading in m/s² (sensors_plus convention), at [seconds].
  void emit(double x, double y, double z, {required double seconds}) =>
      _controller!.add(AccelerationSample(x: x, y: y, z: z, seconds: seconds));

  /// The platform reports a missing or broken sensor.
  void fail(Object error) => _controller!.addError(error);
}
