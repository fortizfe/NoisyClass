import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/data/repositories/settings_repository.dart';
import 'package:noisyclass/domain/alert/over_threshold.dart';
import 'package:noisyclass/domain/fox/fox_activity.dart';
import 'package:noisyclass/domain/fox/fox_brain.dart';
import 'package:noisyclass/domain/fox/fox_height.dart';
import 'package:noisyclass/domain/fox/fox_sadness.dart';
import 'package:noisyclass/domain/fox/fox_sky.dart';
import 'package:noisyclass/domain/fox/fox_trick.dart';
import 'package:noisyclass/domain/models/listening_status.dart';
import 'package:noisyclass/ui/alert/alert_shake.dart';
import 'package:noisyclass/ui/alert/view_models/alert_view_model.dart';
import 'package:noisyclass/ui/core/theme/app_spacing.dart';
import 'package:noisyclass/ui/core/theme/motion_tokens.dart';
import 'package:noisyclass/ui/fox/view_models/fox_pose.dart';
import 'package:noisyclass/ui/fox/widgets/fox_drawing.dart';
import 'package:noisyclass/ui/listening/view_models/listening_view_model.dart';

/// The fox of the "Little fox" theme (HU-13): ties a [FoxBrain] and a
/// [FoxSadness] to the microphone, the alert and the threshold, and turns
/// them, frame by frame ([advance]), into a [pose] for the painter. Each
/// frame bumps [frame]; nothing else notifies (no widget rebuilds).
///
/// Sad from an alert until the level has been under the threshold for a
/// second; asleep while not listening; an alert also shakes the area, as
/// in the themes of balls (not with reduced motion).
class FoxViewModel {
  new({
    required this._listening,
    required AlertViewModel alert,
    required this._settings,
    required math.Random random,
  }) : _alert = alert,
       _brain = FoxBrain(random: random, trickSeconds: _trickSeconds) {
    _seenAlert = alert.alertSerial;
    alert.addListener(_onAlert);
  }

  final ListeningViewModel _listening;

  /// Read on every frame for the "Fox size" (plan 002, HU-02), so a slider
  /// on the move resizes the fox at once.
  final SettingsRepository _settings;
  final AlertViewModel _alert;
  final FoxBrain _brain;
  final FoxSadness _sadness = FoxSadness();
  final ValueNotifier<int> _frame = ValueNotifier<int>(0);
  final FoxSky _sky = FoxSky(
    faceSeconds: _seconds(MotionTokens.skyFace),
    nightSeconds: _seconds(MotionTokens.skyNight),
  );
  final ValueNotifier<int> _skyFrame = ValueNotifier<int>(0);
  final ValueNotifier<int> _nightFrame = ValueNotifier<int>(0);

  int _seenAlert = 0;
  bool _reducedMotion = false;
  double _width = 0;
  double _height = 0;
  double _time = 0;
  double _sit = 0;
  double _earDroop = 0;

  /// Seconds since the last alert's shake began; null without one.
  double? _shakeElapsed;

  /// Counts frames: the painter repaints on each.
  ValueListenable<int> get frame => _frame;

  /// The landscape's living sky (plan 002, HU-04): the sun's faces, the
  /// night while the fox sleeps, the clouds.
  FoxSky get sky => _sky;

  /// Counts the frames in which the sky changed (sun, clouds, night): the
  /// sky and the sun repaint on each. Silent while the sky is still.
  ValueListenable<int> get skyFrame => _skyFrame;

  /// Counts the frames in which the night moved: the hills repaint on each.
  ValueListenable<int> get nightFrame => _nightFrame;

  /// The sky comes alive: the "Animated background" setting, and no
  /// reduced motion.
  bool get _animated =>
      _settings.settings.animatedBackground && !_reducedMotion;

  FoxActivity get activity => _brain.activity;
  FoxTrick? get trick => _brain.trick;

  /// Reduced motion (system or app setting): slower walk without hops, the
  /// wave as the only trick, still tears and "z", no shake.
  bool get reducedMotion => _reducedMotion;
  set reducedMotion(bool value) {
    _reducedMotion = value;
    if (value) _shakeElapsed = null;
  }

  /// The fox comes on screen (its theme was chosen, or the main screen
  /// opened). It only advances while shown, so whatever alerts fired while
  /// another theme was on screen are forgotten: no crying, no shake, sitting
  /// and ears back to happy.
  void show() {
    _sadness.reset();
    _shakeElapsed = null;
    _sit = 0;
    _earDroop = 0;
    _sky.settle(activity: _brain.activity, animated: _animated);
  }

  /// The play area is [width] × [height] logical px.
  void resize(double width, double height) {
    _width = width;
    _height = height;
  }

  /// Height of the fox: the "Fox size" share of the area, never under the
  /// minimum, never so big that its highest jump or its width leave it.
  double get _foxHeight => foxHeight(
    areaWidth: _width,
    areaHeight: _height,
    share: _settings.settings.foxSize,
    minHeight: AppSpacing.foxMinHeight,
    aspectRatio: FoxDrawing.aspectRatio,
    maxLift: math.max(
      MotionTokens.foxHeartJumpHeight,
      MotionTokens.foxHopHeight,
    ),
  );

  /// Width of the fox, in the drawing's proportion.
  double get _foxWidth => _foxHeight * FoxDrawing.aspectRatio;

  /// Where the fox stands now (before it hops), feet on the floor.
  Rect get foxRect {
    final height = _foxHeight;
    final width = _foxWidth;
    final track = math.max(0, _width - width);
    final left = _width < width ? (_width - width) / 2 : _brain.x * track;
    return Rect.fromLTWH(left, _height - height, width, height);
  }

  /// A tap at [at] (area coordinates): on the fox, a trick if it is
  /// walking. Returns whether it started one.
  bool tap(Offset at) {
    if (!foxRect.contains(at)) return false;
    return _brain.tap(reducedMotion: _reducedMotion);
  }

  void _onAlert() {
    if (_alert.alertSerial == _seenAlert) return;
    _seenAlert = _alert.alertSerial;
    _sadness.alertFired();
    if (!_reducedMotion) _shakeElapsed = 0;
  }

  /// [dt] seconds went by (one frame of the view's ticker).
  void advance(double dt) {
    _time += dt;
    final listening = _listening.status == ListeningStatus.listening;
    _sadness.update(
      dt,
      over: isOverThreshold(_listening.level.value, _alert.threshold),
      alertEnabled: _alert.alertEnabled,
      listening: listening,
    );
    final track = _width - _foxWidth;
    final speed =
        (_reducedMotion
            ? MotionTokens.foxReducedWalkSpeed
            : MotionTokens.foxWalkSpeed) *
        _foxHeight;
    _brain.advance(
      dt,
      listening: listening,
      sad: _sadness.isSad,
      reducedMotion: _reducedMotion,
      // A big fox in a narrow area has a short track: crossing it takes
      // at least as long as walking its own width, so it never turns round
      // several times a second (plan 002, HU-02).
      speed: track > 0 ? speed / math.max(track, _foxWidth) : 0,
    );
    _blendPosture(dt);
    final skyChanged = _sky.advance(
      dt,
      activity: _brain.activity,
      animated: _animated,
      // A trip across is about the area's width.
      cloudRate: _width > 0
          ? MotionTokens.cloudDriftShare *
                MotionTokens.foxWalkSpeed *
                _foxHeight /
                _width
          : 0,
    );
    if (skyChanged) _skyFrame.value++;
    if (_sky.nightChanged) _nightFrame.value++;
    final shake = _shakeElapsed;
    if (shake != null) {
      _shakeElapsed = shake + dt > _seconds(MotionTokens.alertShake)
          ? null
          : shake + dt;
    }
    _frame.value++;
  }

  /// Sitting and the ears move towards where the activity wants them,
  /// smoothly (never a jump).
  void _blendPosture(double dt) {
    final activity = _brain.activity;
    final sitting =
        activity == FoxActivity.sad ||
        activity == FoxActivity.sleeping ||
        _brain.trick == FoxTrick.sitWag;
    final droop = switch (activity) {
      FoxActivity.sad => 1.0,
      FoxActivity.sleeping => 0.25,
      _ => 0.0,
    };
    final k = 1 - math.exp(-dt / _seconds(MotionTokens.foxPoseBlend));
    _sit += ((sitting ? 1 : 0) - _sit) * k;
    _earDroop += (droop - _earDroop) * k;
  }

  /// The fox as it looks now.
  FoxPose get pose {
    final activity = _brain.activity;
    final trick = _brain.trick;
    final progress = _brain.trickProgress;
    final height = _foxHeight;
    final walking = activity == FoxActivity.walking;

    var lift = 0.0;
    var stretch = 1.0;
    if (walking && !_reducedMotion) {
      final hop = math
          .sin(math.pi * _time / _seconds(MotionTokens.foxHop))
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
      rect: foxRect,
      facing: _brain.facing,
      turn: trick == FoxTrick.spin ? math.cos(2 * math.pi * progress) : 1,
      lift: lift,
      stretch: stretch,
      sit: _sit,
      earDroop: _earDroop,
      tailAngle: _tailAngle(activity, trick),
      activity: activity,
      eyeOpen: _eyeOpen(),
      armRaise: trick == FoxTrick.wave ? _wave(progress) : 0,
      tears: activity == FoxActivity.sad,
      tearPhase: _reducedMotion
          ? MotionTokens.foxStillTear
          : _cycle(MotionTokens.foxTear),
      heartPhase: trick == FoxTrick.heartJump ? progress : null,
      snorePhase: activity == FoxActivity.sleeping
          ? (_reducedMotion
                ? MotionTokens.foxStillSnore
                : _cycle(MotionTokens.foxSnore))
          : null,
      breath: activity == FoxActivity.sleeping && !_reducedMotion
          ? 1 + 0.03 * math.sin(2 * math.pi * _cycle(MotionTokens.foxBreath))
          : 1,
      shake: switch (_shakeElapsed) {
        final elapsed? => alertShakeOffset(elapsed),
        null => 0,
      },
    );
  }

  double _tailAngle(FoxActivity activity, FoxTrick? trick) {
    if (_reducedMotion || activity == FoxActivity.sleeping) return 0;
    final fast = trick == FoxTrick.sitWag;
    final swing = switch (activity) {
      FoxActivity.sad => MotionTokens.foxTailSwing / 3,
      _ when fast => MotionTokens.foxFastTailSwing,
      _ => MotionTokens.foxTailSwing,
    };
    final period = fast ? MotionTokens.foxFastTailWag : MotionTokens.foxTailWag;
    return swing * math.sin(2 * math.pi * _cycle(period));
  }

  /// 1 open; down to 0.1 in a blink, every few seconds.
  double _eyeOpen() {
    final every = _seconds(MotionTokens.foxBlinkEvery);
    final blink = _seconds(MotionTokens.foxBlink);
    final t = _time % every;
    return t < every - blink ? 1 : 0.1;
  }

  /// The waving paw: strokes up and down, gentle with reduced motion.
  double _wave(double progress) {
    final stroke = math.sin(
      2 * math.pi * MotionTokens.foxWaveStrokes * progress,
    );
    // Always raised high (as in the approved sketch), waving from there.
    return _reducedMotion ? 0.75 + 0.1 * stroke : 0.75 + 0.25 * stroke;
  }

  /// Where [period] is in its cycle, 0–1.
  double _cycle(Duration period) => (_time / _seconds(period)) % 1;

  static double _seconds(Duration duration) =>
      duration.inMicroseconds / Duration.microsecondsPerSecond;

  static double _trickSeconds(FoxTrick trick) => _seconds(switch (trick) {
    FoxTrick.wave => MotionTokens.foxWave,
    FoxTrick.spin => MotionTokens.foxSpin,
    FoxTrick.heartJump => MotionTokens.foxHeartJump,
    FoxTrick.sitWag => MotionTokens.foxSitWag,
  });

  void dispose() {
    _alert.removeListener(_onAlert);
    _frame.dispose();
    _skyFrame.dispose();
    _nightFrame.dispose();
  }
}
