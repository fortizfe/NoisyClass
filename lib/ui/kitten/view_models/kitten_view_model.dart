import 'dart:math' as math;

import 'package:noisyclass/domain/kitten/kitten_trick.dart';
import 'package:noisyclass/domain/pet/pet_activity.dart';
import 'package:noisyclass/domain/pet/pet_stride.dart';
import 'package:noisyclass/ui/core/theme/motion_tokens.dart';
import 'package:noisyclass/ui/kitten/view_models/kitten_pose.dart';
import 'package:noisyclass/ui/kitten/widgets/kitten_drawing.dart';
import 'package:noisyclass/ui/pet/view_models/pet_view_model.dart';

/// The kitten of the "Kitten" theme (plan 009, HU-01): trots on lightly
/// with its tail up and swinging (as fast as the fox; slowly, without
/// bobbing or swinging, with reduced motion); sits to cry with its ears
/// flat and its tail down, curls up to sleep; its tricks are chasing its
/// own ball of yarn, washing its face, stretching and chasing its tail.
/// Turns the shared pet state into a [pose] for the painter.
class KittenViewModel extends PetViewModel<KittenTrick> {
  new({
    required super.listening,
    required super.alert,
    required super.settings,
    required super.random,
  }) : super(tricks: KittenTrick.values, gentleTrick: KittenTrick.washFace);

  static final double _stride = PetViewModel.seconds(MotionTokens.kittenStride);
  static const double _turnAround = 2 * math.pi;

  /// The radius of its ball of yarn (sketch units): it rolls without
  /// slipping.
  static const double _yarnRadius = 14;

  /// Its own clock for the trot and how much of it shows.
  final PetStride _steps = PetStride();

  double _sit = 0;
  double _stretch = 0;
  double _curl = 0;
  double _chase = 0;
  double _droop = 0;
  double _yarn = 0;
  double _wash = 0;
  double _yawn = 0;

  /// How much the tail swings (0–1), and where its swing is (radians): it
  /// keeps its place when the swing speeds up, so nothing jumps.
  double _tail = 0;
  double _tailPhase = 0;

  /// How far it has turned round; it only ever goes forwards, and it faces
  /// the way it walks again at each whole turn.
  double _turn = 0;
  double _turnFrom = 0;
  bool _chasing = false;

  bool get _stepping => activity == PetActivity.walking && !reducedMotion;

  bool get _swinging =>
      !reducedMotion &&
      (activity == PetActivity.walking || activity == PetActivity.trick);

  @override
  double get aspectRatio => KittenDrawing.aspectRatio;

  /// Every pose fits in its own box: nothing goes over it.
  @override
  double get maxLift => 0;

  @override
  double trickSeconds(KittenTrick trick) =>
      PetViewModel.seconds(switch (trick) {
        KittenTrick.chaseYarn => MotionTokens.kittenChaseYarn,
        KittenTrick.washFace => MotionTokens.kittenWashFace,
        KittenTrick.stretch => MotionTokens.kittenStretch,
        KittenTrick.chaseTail => MotionTokens.kittenChaseTail,
      });

  /// A steady trot, as fast as the fox; its own clocks (the steps, the
  /// tail) run here, on every frame without reduced motion.
  @override
  double gait(double dt) {
    _steps.advance(dt, stepping: _stepping);
    final wag = trick == KittenTrick.chaseYarn
        ? MotionTokens.kittenFastTailWag
        : MotionTokens.kittenTailWag;
    _tailPhase =
        (_tailPhase + dt * _turnAround / PetViewModel.seconds(wag)) %
        _turnAround;
    return 1;
  }

  @override
  void resetPosture() {
    _sit = 0;
    _stretch = 0;
    _curl = 0;
    _chase = 0;
    _droop = 0;
    _yarn = 0;
    _wash = 0;
    _yawn = 0;
    _tail = 0;
    _tailPhase = 0;
    _turn = 0;
    _turnFrom = 0;
    _chasing = false;
    _steps.reset();
  }

  @override
  void blendPosture(double share) {
    final sad = activity == PetActivity.sad;
    final progress = trickProgress;
    final trick = this.trick;
    final chasing = trick == KittenTrick.chaseTail;
    double blend(double from, double to) => from + (to - from) * share;

    // It turns round forwards through its whole turns; cut short, it goes
    // on to the next whole turn ahead, never back.
    if (chasing && !_chasing) _turnFrom = _wholeTurnAhead(_turn);
    _chasing = chasing;
    final turnTo = chasing
        ? _turnFrom +
              _turnAround *
                  MotionTokens.kittenChaseTurns *
                  _smooth((progress - 0.1) / 0.8)
        : _wholeTurnAhead(_turn);
    _turn += math.min(math.max(0, turnTo - _turn), math.pi) * share;

    _sit = blend(_sit, sad || trick == KittenTrick.washFace ? 1 : 0);
    _stretch = blend(
      _stretch,
      trick == KittenTrick.stretch ? _hold(progress, 0.2, 0.8) : 0,
    );
    _yawn = blend(
      _yawn,
      trick == KittenTrick.stretch ? _hold(progress, 0.35, 0.7) : 0,
    );
    _curl = blend(_curl, activity == PetActivity.sleeping ? 1 : 0);
    _chase = blend(_chase, chasing ? _hold(progress, 0.1, 0.9) : 0);
    _droop = blend(_droop, sad ? 1 : 0);
    _yarn = blend(
      _yarn,
      trick == KittenTrick.chaseYarn ? _hold(progress, 0.12, 0.88) : 0,
    );
    _wash = blend(
      _wash,
      trick == KittenTrick.washFace ? _hold(progress, 0.12, 0.88) : 0,
    );
    _tail = reducedMotion ? 0 : blend(_tail, _swinging ? 1 : 0);
    if (!_swinging && _tail < 0.01) _tail = 0;

    _steps.blend(share, stepping: _stepping, reducedMotion: reducedMotion);
  }

  static double _wholeTurnAhead(double angle) =>
      (angle / _turnAround - 1e-6).ceil() * _turnAround;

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

  /// Where the bat of the yarn is, 0–1 of one bat: the paw goes up and
  /// down in its first 40 %, then the ball rolls out and back.
  double get _batCycle => trick == KittenTrick.chaseYarn
      ? (MotionTokens.kittenBats * trickProgress) % 1
      : 0;

  /// The kitten as it looks now.
  KittenPose get pose {
    final stride = _steps.phase(_stride);
    final steps = _steps.weight;
    final trick = this.trick;
    final bat = _batCycle;
    final roll = bat < 0.3
        ? 0.0
        : 0.5 * (1 - math.cos(_turnAround * (bat - 0.3) / 0.7));
    final shift = MotionTokens.kittenYarnRoll * roll * _yarn;
    final washing = trick == KittenTrick.washFace;
    final rubs = MotionTokens.kittenRubs * trickProgress;
    return KittenPose(
      rect: petRect,
      facing: facing,
      bob: steps * rise(2 * _steps.time / _stride),
      legLift: [
        for (var leg = 0; leg < 4; leg++)
          steps *
              MotionTokens.kittenStepHeight *
              math.max(0, math.sin(2 * stride + math.pi * (leg % 2))),
      ],
      tailSwing: _tail * MotionTokens.kittenTailSwing * math.sin(_tailPhase),
      sit: _sit,
      stretch: _stretch,
      curl: _curl,
      chase: _chase,
      turn: _turn,
      earDroop: _droop,
      yarn: _yarn,
      yarnShift: shift,
      yarnSpin: shift / _yarnRadius,
      bat: (bat < 0.4 ? math.sin(math.pi * bat / 0.4) : 0) * _yarn,
      wash: _wash,
      rub: washing
          ? math.sin(_turnAround * rubs) * (reducedMotion ? 0.3 : 1) * _wash
          : 0,
      lick: washing && _wash > 0.5 && (2 * rubs) % 1 < 0.5,
      yawn: _yawn,
      activity: activity,
      eyeOpen: eyeOpen(),
      smile: activity == PetActivity.trick,
      tears: activity == PetActivity.sad,
      tearPhase: tearPhase,
      snorePhase: snorePhase,
      breath: breath,
      shake: shake,
    );
  }
}
