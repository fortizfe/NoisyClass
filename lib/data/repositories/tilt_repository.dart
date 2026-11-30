import 'dart:async';

import 'package:noisyclass/data/services/tilt_service.dart';
import 'package:noisyclass/domain/models/acceleration_sample.dart';

/// How the device leans: accelerometer readings where the app can tilt
/// (Android and iOS), nothing elsewhere. Never fails: a missing or broken
/// sensor just ends the readings and the theme's gravity stays.
class TiltRepository {
  new({required this._service});

  final TiltService _service;

  bool get isSupported => _service.isSupported;

  /// Readings while listened to; empty where tilting is not supported.
  Stream<AccelerationSample> samples() {
    if (!isSupported) return const Stream<AccelerationSample>.empty();
    return _service.samples().transform(
      StreamTransformer<AccelerationSample, AccelerationSample>.fromHandlers(
        handleError: (error, stackTrace, sink) => sink.close(),
      ),
    );
  }
}
