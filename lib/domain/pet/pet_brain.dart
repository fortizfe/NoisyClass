import 'dart:math' as math;

import 'package:noisyclass/domain/pet/pet_activity.dart';

/// A pet of the pet themes (the fox, HU-13; the bunny, plan 003), without
/// any drawing: what it does and where it is on its track. Asleep while not
/// listening, else sad while told so, else walking from side to side with
/// one of its [_tricks] every [minTrickGapSeconds] to [maxTrickGapSeconds]
/// (never the same twice in a row), or when tapped; with reduced motion
/// only its [_gentleTrick]. How long each trick lasts is the caller's
/// (`trickSeconds`): it is animation timing.
///
/// A pet whose tricks come later (a pet sheet that is still loading, plan
/// 010) starts with none and is taught them with [teach]: until then it
/// walks, gets sad and sleeps, but does no trick.
class PetBrain<T extends Object> {
  new({
    required this._random,
    required this._tricks,
    required this._gentleTrick,
    required this._trickSeconds,
  }) : assert(
         _tricks.isEmpty
             ? _gentleTrick == null
             : _tricks.length > 1 && _tricks.contains(_gentleTrick),
         'never twice in a row needs two tricks, the gentle one among them',
       ) {
    _scheduleTrick();
  }

  /// Gap between timed tricks, in seconds (user decision 2026-12-08).
  static const double minTrickGapSeconds = 20;
  static const double maxTrickGapSeconds = 40;

  final math.Random _random;
  List<T> _tricks;
  T? _gentleTrick;
  final double Function(T trick) _trickSeconds;

  PetActivity _activity = PetActivity.walking;
  T? _trick;
  T? _lastTrick;
  double _trickElapsed = 0;
  double _untilTrick = 0;
  double _x = 0.5;
  int _facing = 1;

  PetActivity get activity => _activity;

  /// The trick being done; null unless [activity] is [PetActivity.trick].
  T? get trick => _trick;

  /// How far the trick is, 0 to 1.
  double get trickProgress =>
      _trick == null ? 0 : _trickElapsed / _trickSeconds(_trick!);

  /// Where it is on its track: 0 the left end, 1 the right end.
  double get x => _x;

  /// 1 facing right, −1 facing left.
  int get facing => _facing;

  /// Its tricks, from now on (for a pet that started without them).
  void teach(List<T> tricks, T gentleTrick) {
    assert(
      tricks.length > 1 && tricks.contains(gentleTrick),
      'never twice in a row needs two tricks, the gentle one among them',
    );
    _tricks = tricks;
    _gentleTrick = gentleTrick;
    _lastTrick = null;
  }

  /// [dt] seconds went by. [speed] is how much of the track it walks per
  /// second. With [reducedMotion] the only trick is the gentle one.
  void advance(
    double dt, {
    required bool listening,
    required bool sad,
    required bool reducedMotion,
    required double speed,
  }) {
    if (!listening || sad) {
      _activity = listening ? PetActivity.sad : PetActivity.sleeping;
      _trick = null;
      return;
    }
    if (_activity == PetActivity.sad || _activity == PetActivity.sleeping) {
      _activity = PetActivity.walking;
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
    if (_untilTrick > 1e-9) return;
    if (_tricks.isEmpty) {
      _scheduleTrick();
    } else {
      _startTrick(reducedMotion: reducedMotion);
    }
  }

  /// A tap on the pet: a trick at once, if it is walking. Returns whether
  /// it started one.
  bool tap({required bool reducedMotion}) {
    if (_activity != PetActivity.walking || _tricks.isEmpty) return false;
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
    final T trick;
    if (reducedMotion) {
      trick = _gentleTrick!;
    } else {
      final choices = [
        for (final t in _tricks)
          if (t != _lastTrick) t,
      ];
      trick = choices[_random.nextInt(choices.length)];
    }
    _trick = trick;
    _lastTrick = trick;
    _trickElapsed = 0;
    _activity = PetActivity.trick;
  }

  void _endTrick() {
    _trick = null;
    _activity = PetActivity.walking;
    _scheduleTrick();
  }

  void _scheduleTrick() {
    _untilTrick =
        minTrickGapSeconds +
        _random.nextDouble() * (maxTrickGapSeconds - minTrickGapSeconds);
  }
}
