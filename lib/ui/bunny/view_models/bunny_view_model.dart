import 'dart:math' as math;

import 'package:noisyclass/domain/bunny/bunny_hops.dart';
import 'package:noisyclass/domain/bunny/bunny_trick.dart';
import 'package:noisyclass/domain/pet/pet_activity.dart';
import 'package:noisyclass/ui/bunny/view_models/bunny_pose.dart';
import 'package:noisyclass/ui/bunny/widgets/bunny_drawing.dart';
import 'package:noisyclass/ui/core/theme/motion_tokens.dart';
import 'package:noisyclass/ui/pet/view_models/pet_view_model.dart';

/// The bunny of the "Little bunny" theme (plan 003, HU-01): moves on in
/// short hops with a rest after each (slowly, without hopping, with reduced
/// motion), hunches down to cry with its ears drooping, curls up to sleep
/// with its ears laid back; its tricks are the binky, washing its face,
/// wiggling its ears and nose, and the wave. Turns the shared pet state
/// into a [pose] for the painter.
class BunnyViewModel extends PetViewModel<BunnyTrick> {
  new({
    required super.listening,
    required super.alert,
    required super.settings,
    required super.random,
  }) : super(tricks: BunnyTrick.values, gentleTrick: BunnyTrick.wave);

  static final BunnyHops _hops = BunnyHops(
    hopSeconds: PetViewModel.seconds(MotionTokens.bunnyHop),
    restSeconds: PetViewModel.seconds(MotionTokens.bunnyHopRest),
  );

  /// Drooping sideways when sad, laid back asleep: ears turn this far.
  static const double _droopAngle = 1.83;
  static const double _layLeft = 1;
  static const double _layRight = 1.3;

  double _sit = 0;
  double _droop = 0;
  double _lay = 0;

  bool get _hopping => activity == PetActivity.walking && !reducedMotion;

  @override
  double get aspectRatio => BunnyDrawing.aspectRatio;

  @override
  double get maxLift =>
      math.max(MotionTokens.bunnyBinkyHeight, MotionTokens.bunnyHopHeight);

  @override
  double trickSeconds(BunnyTrick trick) => PetViewModel.seconds(switch (trick) {
    BunnyTrick.binky => MotionTokens.bunnyBinky,
    BunnyTrick.faceWash => MotionTokens.bunnyFaceWash,
    BunnyTrick.earsNose => MotionTokens.bunnyEarsNose,
    BunnyTrick.wave => MotionTokens.petWave,
  });

  /// It only moves forward in the air: still while resting between hops.
  @override
  double gait(double from, double to) => _hops.gait(from, to);

  @override
  void resetPosture() {
    _sit = 0;
    _droop = 0;
    _lay = 0;
  }

  /// Hunching and the ears move towards where the activity wants them.
  @override
  void blendPosture(double share) {
    final sad = activity == PetActivity.sad;
    final asleep = activity == PetActivity.sleeping;
    _sit += ((sad || asleep ? 1 : 0) - _sit) * share;
    _droop += ((sad ? 1 : 0) - _droop) * share;
    _lay += ((asleep ? 1 : 0) - _lay) * share;
  }

  /// The bunny as it looks now.
  BunnyPose get pose {
    final progress = trickProgress;
    final height = petHeight;

    var lift = 0.0;
    var stretch = 1.0;
    var sway = 0.0;
    if (_hopping) {
      final up = _hops.height(time);
      lift = up * MotionTokens.bunnyHopHeight * height;
      sway = up * MotionTokens.bunnyHopEarSway;
      if (_hops.restPhase(time) case final rest?) {
        stretch =
            MotionTokens.bunnyLandingSquash +
            (1 - MotionTokens.bunnyLandingSquash) * rest;
      }
    } else if (trick == BunnyTrick.binky) {
      lift =
          math.sin(math.pi * progress) * MotionTokens.bunnyBinkyHeight * height;
    }

    final wiggle = trick == BunnyTrick.earsNose
        ? MotionTokens.bunnyEarWiggle *
              math.sin(2 * math.pi * MotionTokens.bunnyEarWiggles * progress)
        : 0.0;
    final washing = trick == BunnyTrick.faceWash;

    return BunnyPose(
      rect: petRect,
      facing: facing,
      lift: lift,
      stretch: stretch,
      twist: trick == BunnyTrick.binky
          ? MotionTokens.bunnyBinkyTwist * math.sin(2 * math.pi * progress)
          : 0,
      sit: _sit,
      leftEar: -_droopAngle * _droop + _layLeft * _lay - sway - wiggle,
      rightEar: _droopAngle * _droop + _layRight * _lay + sway + wiggle,
      noseTwitch: trick == BunnyTrick.earsNose
          ? 1 +
                0.2 *
                    math
                        .sin(
                          math.pi * MotionTokens.bunnyNoseTwitches * progress,
                        )
                        .abs()
          : 1,
      pawsToFace: washing ? math.min(1, 3 * math.sin(math.pi * progress)) : 0,
      rub: washing
          ? math.sin(2 * math.pi * MotionTokens.bunnyFaceRubs * progress)
          : 0,
      armRaise: trick == BunnyTrick.wave ? wave(progress) : 0,
      activity: activity,
      eyeOpen: eyeOpen(),
      tears: activity == PetActivity.sad,
      tearPhase: tearPhase,
      heartPhase: trick == BunnyTrick.binky ? progress : null,
      snorePhase: snorePhase,
      breath: breath,
      shake: shake,
    );
  }
}
