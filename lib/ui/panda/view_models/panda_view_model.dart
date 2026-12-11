import 'dart:math' as math;

import 'package:noisyclass/domain/panda/panda_trick.dart';
import 'package:noisyclass/domain/pet/pet_activity.dart';
import 'package:noisyclass/domain/pet/pet_stride.dart';
import 'package:noisyclass/ui/core/theme/motion_tokens.dart';
import 'package:noisyclass/ui/panda/view_models/panda_pose.dart';
import 'package:noisyclass/ui/panda/widgets/panda_drawing.dart';
import 'package:noisyclass/ui/pet/view_models/pet_view_model.dart';

/// The panda of the "Little panda" theme (plan 008, HU-01): waddles on,
/// slow and clumsy, rocking from side to side without leaving the floor
/// and lurching a little (as fast as the fox on average; slowly, without
/// waddling, with reduced motion); sits to cry with its ears down, curls up
/// to sleep; its tricks are eating its own bamboo, rolling over in a ball,
/// lying belly up kicking its legs and the paw wave. Turns the shared pet
/// state into a [pose] for the painter.
class PandaViewModel extends PetViewModel<PandaTrick> {
  new({
    required super.listening,
    required super.alert,
    required super.settings,
    required super.random,
  }) : super(tricks: PandaTrick.values, gentleTrick: PandaTrick.pawWave);

  static final double _stride = PetViewModel.seconds(MotionTokens.pandaStride);
  static const double _turn = 2 * math.pi;

  /// How short of a whole turn (radians) a ball cut short starts to unfold.
  static const double _unfoldWithin = 0.2;

  /// How tucked in (0–1) a ball cut short must be to turn on.
  static const double _tuckedFrom = 0.9;

  /// Its own clock for the waddle and how much of it shows.
  final PetStride _steps = PetStride();

  double _sit = 0;
  double _tuck = 0;
  double _back = 0;
  double _curl = 0;
  double _droop = 0;
  double _stalk = 0;
  double _paw = 0;
  double _shift = 0;

  /// How far the ball has rolled; it only ever goes forwards, and it is
  /// upright again at each whole turn ([_turn]).
  double _spin = 0;

  /// The whole turn a roll starts from.
  double _spinFrom = 0;
  bool _rolling = false;

  /// The kicks keep their place when they stop: the legs settle as it
  /// turns over, without a jump.
  double _kickPhase = 0;

  bool get _stepping => activity == PetActivity.walking && !reducedMotion;

  @override
  double get aspectRatio => PandaDrawing.aspectRatio;

  /// Every pose fits in its own box: nothing goes over it.
  @override
  double get maxLift => 0;

  @override
  double trickSeconds(PandaTrick trick) => PetViewModel.seconds(switch (trick) {
    PandaTrick.eatBamboo => MotionTokens.pandaEatBamboo,
    PandaTrick.roll => MotionTokens.pandaRoll,
    PandaTrick.bellyUp => MotionTokens.pandaBellyUp,
    PandaTrick.pawWave => MotionTokens.petWave,
  });

  /// The lurch: faster and slower twice a stride, the exact average over
  /// [dt] of 1 + weight × lurch × cos(2 × stride phase), so its mean over a
  /// whole stride is 1, as fast as the fox.
  @override
  double gait(double dt) {
    final from = _steps.time;
    _steps.advance(dt, stepping: _stepping);
    if (!_stepping || dt <= 0) return 1;
    final k = 2 * _turn / _stride;
    return 1 +
        _steps.weight *
            MotionTokens.pandaLurch *
            (math.sin(k * (from + dt)) - math.sin(k * from)) /
            (k * dt);
  }

  @override
  void resetPosture() {
    _sit = 0;
    _tuck = 0;
    _back = 0;
    _curl = 0;
    _droop = 0;
    _stalk = 0;
    _paw = 0;
    _shift = 0;
    _spin = 0;
    _spinFrom = 0;
    _rolling = false;
    _kickPhase = 0;
    _steps.reset();
  }

  @override
  void blendPosture(double share) {
    final sad = activity == PetActivity.sad;
    final progress = trickProgress;
    final trick = this.trick;
    final rolling = trick == PandaTrick.roll;
    double blend(double from, double to) => from + (to - from) * share;

    // The ball rolls forwards through one whole turn; cut short, it goes
    // on to the next whole turn ahead, never back.
    if (rolling && !_rolling) _spinFrom = _wholeTurnAhead(_spin);
    _rolling = rolling;
    final spinTo = rolling
        ? _spinFrom + _turn * _smooth((progress - 0.15) / 0.7)
        : _wholeTurnAhead(_spin);
    // Cut short, it tucks in fully before it turns on, stays a ball until
    // the turn is nearly done, and only then unfolds into its next
    // posture: half unfolded and upside down it pokes out of its box.
    final left = spinTo - _spin;
    final ball = rolling ? 0.0 : _smooth(left / _unfoldWithin);
    final free = 1 - ball;
    final turning = rolling
        ? 1.0
        : math.max(free, _smooth((_tuck - _tuckedFrom) / (1 - _tuckedFrom)));
    _spin += math.min(math.max(0, left), math.pi) * share * turning;

    _tuck = blend(
      _tuck,
      math.max(rolling ? _hold(progress, 0.15, 0.85) : 0, ball),
    );
    _sit = blend(
      _sit,
      sad || trick == PandaTrick.eatBamboo || trick == PandaTrick.pawWave
          ? free
          : 0,
    );
    _curl = blend(_curl, activity == PetActivity.sleeping ? free : 0);
    _droop = blend(_droop, sad ? 1 : 0);
    _back = blend(
      _back,
      trick == PandaTrick.bellyUp ? _hold(progress, 0.1, 0.85) : 0,
    );
    _stalk = blend(
      _stalk,
      trick == PandaTrick.eatBamboo ? _hold(progress, 0.12, 0.88) : 0,
    );
    _paw = blend(_paw, trick == PandaTrick.pawWave ? wave(progress) : 0);
    _shift = blend(
      _shift,
      rolling ? MotionTokens.pandaRollShift * math.sin(math.pi * progress) : 0,
    );
    if (trick == PandaTrick.bellyUp) {
      _kickPhase = _turn * MotionTokens.pandaKicks * progress;
    }

    _steps.blend(share, stepping: _stepping, reducedMotion: reducedMotion);
  }

  static double _wholeTurnAhead(double angle) =>
      (angle / _turn - 1e-6).ceil() * _turn;

  /// 0 to 1 over [start] of the trick, 1 until [end], back to 0 by its end:
  /// smooth.
  static double _hold(double progress, double start, double end) =>
      progress < start
      ? _smooth(progress / start)
      : _smooth((1 - progress) / (1 - end));

  static double _smooth(double t) {
    final x = t.clamp(0.0, 1.0);
    return x * x * (3 - 2 * x);
  }

  /// 0 at the start of [phase]'s cycle, 1 halfway, 0 again: smooth.
  static double _rise(double phase) =>
      0.5 * (1 - math.cos(2 * math.pi * phase));

  /// The panda as it looks now.
  PandaPose get pose {
    final stride = _steps.phase(_stride);
    final steps = _steps.weight;
    final trick = this.trick;
    return PandaPose(
      rect: petRect,
      facing: facing,
      sway: steps * MotionTokens.pandaSway * math.sin(stride),
      bob: steps * _rise(2 * _steps.time / _stride),
      legLift: [
        for (var leg = 0; leg < 4; leg++)
          steps *
              MotionTokens.pandaStepHeight *
              math.max(0, math.sin(2 * stride + math.pi * (leg % 2))),
      ],
      sit: _sit,
      tuck: _tuck,
      rollAngle: _spin,
      rollShift: _shift,
      back: _back,
      kick: math.sin(_kickPhase) * _back,
      curl: _curl,
      earDroop: _droop,
      stalk: _stalk,
      chew: trick == PandaTrick.eatBamboo
          ? (MotionTokens.pandaBites * trickProgress) % 1
          : null,
      pawRaise: _paw,
      activity: activity,
      eyeOpen: eyeOpen(),
      smile: activity == PetActivity.trick,
      tears: activity == PetActivity.sad,
      tearPhase: tearPhase,
      snorePhase: snorePhase,
      // A ball does not breathe: stretched upside down, it would poke
      // under the floor.
      breath: 1 + (breath - 1) * (1 - _tuck),
      shake: shake,
    );
  }
}
