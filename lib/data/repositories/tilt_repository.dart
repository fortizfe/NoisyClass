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
  Stream<AccelerationSample> samples() => _quiet(_service.samples);

  /// Quarter turns of the interface from the device's natural orientation
  /// while listened to; empty (and then the rotation is guessed) where the
  /// platform does not give it.
  Stream<int> screenRotations() => _quiet(_service.screenRotations);

  /// [source], unless tilting is not supported; an error just ends it.
  Stream<T> _quiet<T>(Stream<T> Function() source) {
    if (!isSupported) return Stream<T>.empty();
    return source().transform(
      StreamTransformer<T, T>.fromHandlers(
        handleError: (error, stackTrace, sink) => sink.close(),
      ),
    );
  }
}
