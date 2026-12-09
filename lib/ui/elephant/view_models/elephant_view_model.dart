import 'dart:math' as math;

import 'package:noisyclass/domain/elephant/elephant_trick.dart';
import 'package:noisyclass/domain/pet/pet_activity.dart';
import 'package:noisyclass/ui/core/theme/motion_tokens.dart';
import 'package:noisyclass/ui/elephant/view_models/elephant_pose.dart';
import 'package:noisyclass/ui/elephant/widgets/elephant_drawing.dart';
import 'package:noisyclass/ui/pet/view_models/pet_view_model.dart';

/// The elephant of the "Little elephant" theme (plan 004, HU-02): walks on
/// with heavy steps, its body swaying and its trunk swinging, never off
/// the floor (slowly, without swaying, with reduced motion); sits to cry
/// with its ears and trunk down, lies down to sleep with its trunk curled;
/// its tricks are spraying water, flapping its ears, rearing up and the
/// trunk wave. Turns the shared pet state into a [pose] for the painter.
class ElephantViewModel extends PetViewModel<ElephantTrick> {
  new({
    required super.listening,
    required super.alert,
    required super.settings,
    required super.random,
  }) : super(
         tricks: ElephantTrick.values,
         gentleTrick: ElephantTrick.trunkWave,
       );

  static final double _stride = PetViewModel.seconds(
    MotionTokens.elephantStride,
  );

  double _sit = 0;
  double _lie = 0;
  double _droop = 0;
  double _raise = 0;

  /// Rearing up and the open ears follow their trick, blended: an alert
  /// that cuts the trick short never snaps them back.
  double _rear = 0;
  double _spread = 0;

  /// Its own clock for the steps: it only runs while it walks, and starts
  /// again from a still stance when it walks on.
  double _strideTime = 0;

  /// How much of the steps show (0–1): they fade out when it stops and back
  /// in when it walks on, so nothing jumps from one frame to the next.
  double _walkWeight = 0;

  bool get _stepping => activity == PetActivity.walking && !reducedMotion;

  @override
  double get aspectRatio => ElephantDrawing.aspectRatio;

  /// Reared up, its ears go highest.
  @override
  double get maxLift => MotionTokens.elephantRearRise;

  @override
  double trickSeconds(ElephantTrick trick) =>
      PetViewModel.seconds(switch (trick) {
        ElephantTrick.spray => MotionTokens.elephantSpray,
        ElephantTrick.earFlap => MotionTokens.elephantEarFlap,
        ElephantTrick.rearUp => MotionTokens.elephantRearUp,
        ElephantTrick.trunkWave => MotionTokens.petWave,
      });

  /// A steady walk; the steps keep their own time.
  @override
  double gait(double dt) {
    if (_stepping) _strideTime += dt;
    return 1;
  }

  @override
  void resetPosture() {
    _sit = 0;
    _lie = 0;
    _droop = 0;
    _raise = 0;
    _rear = 0;
    _spread = 0;
    _strideTime = 0;
    _walkWeight = 0;
  }

  @override
  void blendPosture(double share) {
    final sad = activity == PetActivity.sad;
    final asleep = activity == PetActivity.sleeping;
    final raised = switch (trick) {
      ElephantTrick.spray ||
      ElephantTrick.rearUp ||
      ElephantTrick.trunkWave => true,
      _ => false,
    };
    _sit += ((sad ? 1 : 0) - _sit) * share;
    _lie += ((asleep ? 1 : 0) - _lie) * share;
    _droop += ((sad ? 1 : 0) - _droop) * share;
    _raise += ((raised ? 1 : 0) - _raise) * share;
    final progress = trickProgress;
    _rear +=
        ((trick == ElephantTrick.rearUp ? _rise(progress) : 0) - _rear) * share;
    // The ears beat fast: they follow more closely.
    final quick = 1 - math.pow(1 - share, 2.5);
    _spread +=
        ((trick == ElephantTrick.earFlap
                ? _rise(MotionTokens.elephantEarFlaps * progress)
                : 0) -
            _spread) *
        quick;
    _walkWeight = reducedMotion
        ? 0
        : _walkWeight + ((_stepping ? 1 : 0) - _walkWeight) * share;
    if (!_stepping && _walkWeight < 0.01) _strideTime = 0;
  }

  /// 0 at the start of [phase]'s cycle, 1 halfway, 0 again: smooth.
  static double _rise(double phase) =>
      0.5 * (1 - math.cos(2 * math.pi * phase));

  /// The elephant as it looks now.
  ElephantPose get pose {
    final progress = trickProgress;
    final stride = 2 * math.pi * _strideTime / _stride;
    final steps = _walkWeight;

    var swing = steps * MotionTokens.elephantTrunkSwing * math.sin(stride);
    if (trick == ElephantTrick.trunkWave) {
      swing +=
          (reducedMotion ? 0.4 : 1) *
          MotionTokens.elephantTrunkWave *
          math.sin(2 * math.pi * MotionTokens.petWaveStrokes * progress);
    }

    return ElephantPose(
      rect: petRect,
      facing: facing,
      sway: steps * MotionTokens.elephantSway * math.sin(stride),
      bob: steps * _rise(2 * _strideTime / _stride),
      trunkSwing: swing,
      trunkRaise: _raise,
      trunkHang: _droop,
      trunkCurl: _lie,
      earSpread: _spread,
      earDroop: _droop,
      sit: _sit,
      lie: _lie,
      rear: _rear,
      legLift: [
        for (var leg = 0; leg < 4; leg++)
          steps *
              MotionTokens.elephantStepHeight *
              math.max(0, math.sin(2 * stride + math.pi * (leg % 2))),
      ],
      activity: activity,
      eyeOpen: eyeOpen(),
      smile: switch (trick) {
        ElephantTrick.spray ||
        ElephantTrick.earFlap ||
        ElephantTrick.rearUp => true,
        _ => false,
      },
      tears: activity == PetActivity.sad,
      tearPhase: tearPhase,
      sprayPhase: trick == ElephantTrick.spray ? progress : null,
      snorePhase: snorePhase,
      breath: breath,
      shake: shake,
    );
  }
}
