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

  /// Its own clock for the hops: it only runs while it hops, so a trick,
  /// tears or sleep never cut a hop short, and it starts again from the
  /// floor when it walks on.
  double _hopTime = 0;

  /// How much of the hop shows (0–1): it fades out when it stops hopping
  /// and back in when it walks on, so the height, the ears and the squash
  /// never jump from one frame to the next (PR #20 review).
  double _hopWeight = 0;

  bool get _hopping => activity == PetActivity.walking && !reducedMotion;

  @override
  double get aspectRatio => BunnyDrawing.aspectRatio;

  /// A binky can start while a hop is still fading out: room for both.
  @override
  double get maxLift =>
      MotionTokens.bunnyBinkyHeight + MotionTokens.bunnyHopHeight;

  @override
  double trickSeconds(BunnyTrick trick) => PetViewModel.seconds(switch (trick) {
    BunnyTrick.binky => MotionTokens.bunnyBinky,
    BunnyTrick.faceWash => MotionTokens.bunnyFaceWash,
    BunnyTrick.earsNose => MotionTokens.bunnyEarsNose,
    BunnyTrick.wave => MotionTokens.petWave,
  });

  /// It only moves forward in the air: still while resting between hops.
  @override
  double gait(double dt) {
    if (!_hopping) return 1;
    final from = _hopTime;
    _hopTime += dt;
    return _hops.gait(from, _hopTime);
  }

  @override
  void resetPosture() {
    _sit = 0;
    _droop = 0;
    _lay = 0;
    _hopTime = 0;
    _hopWeight = 0;
  }

  /// Hunching and the ears move towards where the activity wants them.
  @override
  void blendPosture(double share) {
    final sad = activity == PetActivity.sad;
    final asleep = activity == PetActivity.sleeping;
    _sit += ((sad || asleep ? 1 : 0) - _sit) * share;
    _droop += ((sad ? 1 : 0) - _droop) * share;
    _lay += ((asleep ? 1 : 0) - _lay) * share;
    // With reduced motion there is no hop at all, not even a fading one.
    _hopWeight = reducedMotion
        ? 0
        : _hopWeight + ((_hopping ? 1 : 0) - _hopWeight) * share;
    // Faded out: the next hop starts on the floor.
    if (!_hopping && _hopWeight < 0.01) _hopTime = 0;
  }

  /// The bunny as it looks now.
  BunnyPose get pose {
    final progress = trickProgress;
    final height = petHeight;

    // The hop, as much as it shows, plus the binky's jump.
    final up = _hopWeight * _hops.height(_hopTime);
    var lift = up * MotionTokens.bunnyHopHeight * height;
    final sway = up * MotionTokens.bunnyHopEarSway;
    var stretch = 1.0;
    if (_hops.restPhase(_hopTime) case final rest?) {
      stretch =
          1 - _hopWeight * (1 - MotionTokens.bunnyLandingSquash) * (1 - rest);
    }
    if (trick == BunnyTrick.binky) {
      lift +=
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
