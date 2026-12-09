import 'dart:math' as math;

import 'package:noisyclass/domain/fox/fox_trick.dart';
import 'package:noisyclass/domain/pet/pet_activity.dart';
import 'package:noisyclass/ui/core/theme/motion_tokens.dart';
import 'package:noisyclass/ui/fox/view_models/fox_pose.dart';
import 'package:noisyclass/ui/fox/widgets/fox_drawing.dart';
import 'package:noisyclass/ui/pet/view_models/pet_view_model.dart';

/// The fox of the "Little fox" theme (HU-13): walks with little hops, sits
/// to cry or to sleep, and wags its tail; its tricks are the wave, the
/// spin, the heart jump and sitting to wag. Turns the shared pet state
/// into a [pose] for the painter.
class FoxViewModel extends PetViewModel<FoxTrick> {
  new({
    required super.listening,
    required super.alert,
    required super.settings,
    required super.random,
  }) : super(tricks: FoxTrick.values, gentleTrick: FoxTrick.wave);

  double _sit = 0;
  double _earDroop = 0;

  @override
  double get aspectRatio => FoxDrawing.aspectRatio;

  @override
  double get maxLift =>
      math.max(MotionTokens.foxHeartJumpHeight, MotionTokens.foxHopHeight);

  @override
  double trickSeconds(FoxTrick trick) => PetViewModel.seconds(switch (trick) {
    FoxTrick.wave => MotionTokens.petWave,
    FoxTrick.spin => MotionTokens.foxSpin,
    FoxTrick.heartJump => MotionTokens.foxHeartJump,
    FoxTrick.sitWag => MotionTokens.foxSitWag,
  });

  @override
  void resetPosture() {
    _sit = 0;
    _earDroop = 0;
  }

  /// Sitting and the ears move towards where the activity wants them.
  @override
  void blendPosture(double share) {
    final sitting =
        activity == PetActivity.sad ||
        activity == PetActivity.sleeping ||
        trick == FoxTrick.sitWag;
    final droop = switch (activity) {
      PetActivity.sad => 1.0,
      PetActivity.sleeping => 0.25,
      _ => 0.0,
    };
    _sit += ((sitting ? 1 : 0) - _sit) * share;
    _earDroop += (droop - _earDroop) * share;
  }

  /// The fox as it looks now.
  FoxPose get pose {
    final progress = trickProgress;
    final height = petHeight;
    final walking = activity == PetActivity.walking;

    var lift = 0.0;
    var stretch = 1.0;
    if (walking && !reducedMotion) {
      final hop = math
          .sin(math.pi * time / PetViewModel.seconds(MotionTokens.foxHop))
          .abs();
      lift = hop * MotionTokens.foxHopHeight * height;
      stretch =
          MotionTokens.foxLandingSquash +
          (1 - MotionTokens.foxLandingSquash) * hop;
    } else if (trick == FoxTrick.heartJump) {
      lift =
          math.sin(math.pi * progress) *
          MotionTokens.foxHeartJumpHeight *
          height;
    }

    return FoxPose(
      rect: petRect,
      facing: facing,
      turn: trick == FoxTrick.spin ? math.cos(2 * math.pi * progress) : 1,
      lift: lift,
      stretch: stretch,
      sit: _sit,
      earDroop: _earDroop,
      tailAngle: _tailAngle(),
      activity: activity,
      eyeOpen: eyeOpen(),
      armRaise: trick == FoxTrick.wave ? wave(progress) : 0,
      tears: activity == PetActivity.sad,
      tearPhase: tearPhase,
      heartPhase: trick == FoxTrick.heartJump ? progress : null,
      snorePhase: snorePhase,
      breath: breath,
      shake: shake,
    );
  }

  double _tailAngle() {
    if (reducedMotion || activity == PetActivity.sleeping) return 0;
    final fast = trick == FoxTrick.sitWag;
    final swing = switch (activity) {
      PetActivity.sad => MotionTokens.foxTailSwing / 3,
      _ when fast => MotionTokens.foxFastTailSwing,
      _ => MotionTokens.foxTailSwing,
    };
    final period = fast ? MotionTokens.foxFastTailWag : MotionTokens.foxTailWag;
    return swing * math.sin(2 * math.pi * cycle(period));
  }
}
