import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:noisyclass/data/repositories/tilt_repository.dart';
import 'package:noisyclass/domain/models/acceleration_sample.dart';
import 'package:noisyclass/domain/physics/tilt_gravity.dart';

/// Tilting the device (plan.md, HU-07): listens to the accelerometer only
/// while it makes sense — the platform has one, the play area is shown,
/// reduced motion is off and the app is in the foreground — and reports
/// the gravity direction on screen ([TiltGravity]), or null for the
/// theme's own.
class PlaygroundTilt {
  new({required this._repository, required this._onDirection}) {
    if (_repository.isSupported) {
      _lifecycle = AppLifecycleListener(
        onHide: () => _setHidden(hidden: true),
        onShow: () => _setHidden(hidden: false),
      );
    }
  }

  final TiltRepository _repository;
  final void Function(({double x, double y})? direction) _onDirection;
  final TiltGravity _gravity = TiltGravity();
  AppLifecycleListener? _lifecycle;
  StreamSubscription<AccelerationSample>? _subscription;
  StreamSubscription<int>? _rotationSubscription;

  /// Real rotation of the interface, when the platform gives it.
  int? _quarterTurns;

  bool _shown = false;
  bool _landscape = false;
  bool _reducedMotion = false;
  bool _hidden = false;

  /// The play area is on screen, in an interface in [landscape] or
  /// portrait.
  void show({required bool landscape}) {
    _landscape = landscape;
    _shown = true;
    _sync();
  }

  /// The play area went away.
  void hide() {
    _shown = false;
    _sync();
  }

  bool get reducedMotion => _reducedMotion;
  set reducedMotion(bool value) {
    _reducedMotion = value;
    _sync();
  }

  void _setHidden({required bool hidden}) {
    _hidden = hidden;
    _sync();
  }

  void _sync() {
    final wanted =
        _repository.isSupported && _shown && !_reducedMotion && !_hidden;
    if (wanted && _subscription == null) {
      // A sensor that ends (none on this device) stays "open" until not
      // wanted: it is not reopened on every frame.
      _rotationSubscription = _repository.screenRotations().listen(
        (turns) => _quarterTurns = turns,
      );
      _subscription = _repository.samples().listen(_onSample);
    } else if (!wanted && _subscription != null) {
      _cancel();
      _gravity.reset();
      _onDirection(null);
    }
  }

  void _onSample(AccelerationSample sample) {
    if (_gravity.add(
      sample,
      landscape: _landscape,
      quarterTurns: _quarterTurns,
    )) {
      _onDirection(_gravity.direction);
    }
  }

  void _cancel() {
    unawaited(_subscription?.cancel());
    unawaited(_rotationSubscription?.cancel());
    _subscription = null;
    _rotationSubscription = null;
    _quarterTurns = null;
  }

  void dispose() {
    _lifecycle?.dispose();
    _cancel();
  }
}
