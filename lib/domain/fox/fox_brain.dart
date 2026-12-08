import 'dart:math' as math;

import 'package:noisyclass/domain/fox/fox_activity.dart';
import 'package:noisyclass/domain/fox/fox_trick.dart';

/// The fox of the "Little fox" theme (HU-13), without any drawing: what it
/// does and where it is on its track. Asleep while not listening, else sad
/// while told so, else walking from side to side with a trick every
/// [minTrickGapSeconds] to [maxTrickGapSeconds] (never the same twice in a
/// row), or when tapped. How long each trick lasts is the caller's
/// (`trickSeconds`): it is animation timing.
class FoxBrain {
  new({required this._random, required this._trickSeconds}) {
    _scheduleTrick();
  }

  /// Gap between timed tricks, in seconds (user decision 2026-12-08).
  static const double minTrickGapSeconds = 20;
  static const double maxTrickGapSeconds = 40;

  final math.Random _random;
  final double Function(FoxTrick trick) _trickSeconds;

  FoxActivity _activity = FoxActivity.walking;
  FoxTrick? _trick;
  FoxTrick? _lastTrick;
  double _trickElapsed = 0;
  double _untilTrick = 0;
  double _x = 0.5;
  int _facing = 1;

  FoxActivity get activity => _activity;

  /// The trick being done; null unless [activity] is [FoxActivity.trick].
  FoxTrick? get trick => _trick;

  /// How far the trick is, 0 to 1.
  double get trickProgress =>
      _trick == null ? 0 : _trickElapsed / _trickSeconds(_trick!);

  /// Where it is on its track: 0 the left end, 1 the right end.
  double get x => _x;

  /// 1 facing right, −1 facing left.
  int get facing => _facing;

  /// [dt] seconds went by. [speed] is how much of the track it walks per
  /// second. With [reducedMotion] the only trick is the wave.
  void advance(
    double dt, {
    required bool listening,
    required bool sad,
    required bool reducedMotion,
    required double speed,
  }) {
    if (!listening || sad) {
      _activity = listening ? FoxActivity.sad : FoxActivity.sleeping;
      _trick = null;
      return;
    }
    if (_activity == FoxActivity.sad || _activity == FoxActivity.sleeping) {
      _activity = FoxActivity.walking;
      _scheduleTrick();
      return;
    }
    final trick = _trick;
    if (trick != null) {
      _trickElapsed += dt;
      if (_trickElapsed >= _trickSeconds(trick) - 1e-9) _endTrick();
      return;
    }
    _walk(dt, speed);
    _untilTrick -= dt;
    if (_untilTrick <= 1e-9) _startTrick(reducedMotion: reducedMotion);
  }

  /// A tap on the fox: a trick at once, if it is walking. Returns whether
  /// it started one.
  bool tap({required bool reducedMotion}) {
    if (_activity != FoxActivity.walking) return false;
    _startTrick(reducedMotion: reducedMotion);
    return true;
  }

  void _walk(double dt, double speed) {
    _x += _facing * speed * dt;
    if (_x >= 1) {
      _x = 1;
      _facing = -1;
    } else if (_x <= 0) {
      _x = 0;
      _facing = 1;
    }
  }

  void _startTrick({required bool reducedMotion}) {
    final FoxTrick trick;
    if (reducedMotion) {
      trick = FoxTrick.wave;
    } else {
      final choices = [
        for (final t in FoxTrick.values)
          if (t != _lastTrick) t,
      ];
      trick = choices[_random.nextInt(choices.length)];
    }
    _trick = trick;
    _lastTrick = trick;
    _trickElapsed = 0;
    _activity = FoxActivity.trick;
  }

  void _endTrick() {
    _trick = null;
    _activity = FoxActivity.walking;
    _scheduleTrick();
  }

  void _scheduleTrick() {
    _untilTrick =
        minTrickGapSeconds +
        _random.nextDouble() * (maxTrickGapSeconds - minTrickGapSeconds);
  }
}
