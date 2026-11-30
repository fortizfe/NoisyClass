import 'dart:math' as math;

import 'package:noisyclass/domain/models/acceleration_sample.dart';

/// Turns accelerometer readings into the direction gravity pulls on the
/// screen (plan.md, HU-07), for the balls to fall where the device leans.
///
/// - Low-pass filter with a time constant of [smoothingSeconds].
/// - Interface rotation (0/90/180/270°): the real one when the platform
///   gives it (quarter turns from the device's natural orientation, as
///   Android's `Display.getRotation`). Otherwise it is guessed: the system
///   turned the interface with this same sensor, so the axis along the
///   screen's height is y in portrait and x in landscape (natural portrait
///   devices), and its sign says which end is down. The sign is only
///   trusted when clear; nearly flat, the last one is kept.
/// - Flat (lying on a table): no direction, the theme's gravity stays. It
///   tilts from [flatShare] g in the screen plane and goes flat again
///   below [unflatShare] g (no flicker at the edge).
/// - Only the direction: the strength of gravity does not change.
class TiltGravity {
  new();

  /// Share of gravity in the screen plane below which the device is flat.
  static const double flatShare = 0.35;

  /// Share below which a tilted device is flat again.
  static const double unflatShare = 0.30;

  /// Time constant of the low-pass filter.
  static const double smoothingSeconds = 0.15;

  /// Turns smaller than 2° are ignored: no new frames for sensor noise.
  static final double _minTurnCos = math.cos(2 * math.pi / 180);

  double _x = 0;
  double _y = 0;
  double _z = 0;
  double? _lastSeconds;

  /// Quarter turns of the interface from the device's portrait (0–3), or
  /// null before one is known.
  int? _quarterTurns;

  ({double x, double y})? _direction;

  /// Unit vector on screen (x right, y down), or null: keep the theme's.
  ({double x, double y})? get direction => _direction;

  /// Adds [sample] for an interface in [landscape] or portrait, turned
  /// [quarterTurns] (0–3) when known. Returns whether [direction] changed.
  bool add(
    AccelerationSample sample, {
    required bool landscape,
    int? quarterTurns,
  }) {
    _filter(sample);
    final norm = math.sqrt(_x * _x + _y * _y + _z * _z);
    final inPlane = math.sqrt(_x * _x + _y * _y);
    final threshold = _direction == null ? flatShare : unflatShare;
    if (norm == 0 || inPlane < threshold * norm) return _set(null);

    final turns =
        quarterTurns ??
        _rotation(landscape: landscape, clear: flatShare * norm);
    // Screen vector of gravity (the reading is its reaction: −a).
    final (gx, gy) = switch (turns) {
      0 => (-_x, _y),
      1 => (_y, _x),
      2 => (_x, -_y),
      _ => (-_y, -_x),
    };
    return _set((x: gx / inPlane, y: gy / inPlane));
  }

  /// Forgets everything (the sensor stopped).
  void reset() {
    _lastSeconds = null;
    _quarterTurns = null;
    _direction = null;
  }

  void _filter(AccelerationSample sample) {
    final last = _lastSeconds;
    _lastSeconds = sample.seconds;
    if (last == null) {
      _x = sample.x;
      _y = sample.y;
      _z = sample.z;
      return;
    }
    final dt = math.max(0, sample.seconds - last);
    final share = 1 - math.exp(-dt / smoothingSeconds);
    _x += (sample.x - _x) * share;
    _y += (sample.y - _y) * share;
    _z += (sample.z - _z) * share;
  }

  int _rotation({required bool landscape, required double clear}) {
    final along = landscape ? _x : _y;
    final kept = _quarterTurns;
    final int turns;
    if (along.abs() >= clear) {
      turns = (landscape ? 1 : 0) + (along > 0 ? 0 : 2);
    } else if (kept != null && kept.isOdd == landscape) {
      turns = kept;
    } else {
      turns = landscape ? 1 : 0;
    }
    return _quarterTurns = turns;
  }

  bool _set(({double x, double y})? next) {
    final current = _direction;
    if (next == null || current == null) {
      if (next == null && current == null) return false;
      _direction = next;
      return true;
    }
    if (next.x * current.x + next.y * current.y > _minTurnCos) return false;
    _direction = next;
    return true;
  }
}
