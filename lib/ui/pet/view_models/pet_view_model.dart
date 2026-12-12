import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/data/repositories/settings_repository.dart';
import 'package:noisyclass/domain/alert/alert_upset.dart';
import 'package:noisyclass/domain/alert/over_threshold.dart';
import 'package:noisyclass/domain/models/listening_status.dart';
import 'package:noisyclass/domain/pet/pet_activity.dart';
import 'package:noisyclass/domain/pet/pet_brain.dart';
import 'package:noisyclass/domain/pet/pet_height.dart' as sizing;
import 'package:noisyclass/domain/pet/pet_sky.dart';
import 'package:noisyclass/ui/alert/alert_shake.dart';
import 'package:noisyclass/ui/alert/view_models/alert_view_model.dart';
import 'package:noisyclass/ui/core/theme/app_spacing.dart';
import 'package:noisyclass/ui/core/theme/motion_tokens.dart';
import 'package:noisyclass/ui/listening/view_models/listening_view_model.dart';

/// What every pet of the pet themes shares (the fox, HU-13; the bunny,
/// plan 003): ties a [PetBrain] and a [AlertUpset] to the microphone, the
/// alert and the threshold, sizes the pet with the "Pet size", runs the
/// living sky and the alert's shake, and advances frame by frame
/// ([advance]). Each frame bumps [frame]; nothing else notifies (no widget
/// rebuilds). Each pet adds its proportions, its tricks' timing, its
/// posture and its pose for the painter.
///
/// Sad from an alert until the level has been under the threshold for a
/// second; asleep while not listening; an alert also shakes the area, as
/// in the themes of balls (not with reduced motion).
///
/// It counts the views that show it ([show], [hide]): only the first one
/// brings it on screen. Crossing the layout breakpoint mounts a new view
/// before the old one goes, and leaves the pet as it was (plan 006, HU-02).
abstract class PetViewModel<T extends Object> {
  new({
    required this._listening,
    required AlertViewModel alert,
    required this._settings,
    required math.Random random,
    required List<T> tricks,
    required T? gentleTrick,
  }) : _alert = alert {
    _brain = PetBrain<T>(
      random: random,
      tricks: tricks,
      gentleTrick: gentleTrick,
      trickSeconds: trickSeconds,
    );
    _seenAlert = alert.alertSerial;
    alert.addListener(_onAlert);
  }

  final ListeningViewModel _listening;

  /// Read on every frame for the "Pet size" (plan 002, HU-02; plan 003),
  /// so a slider on the move resizes the pet at once.
  final SettingsRepository _settings;
  final AlertViewModel _alert;
  late final PetBrain<T> _brain;
  final AlertUpset _sadness = AlertUpset();
  final ValueNotifier<int> _frame = ValueNotifier<int>(0);
  final PetSky _sky = PetSky(
    faceSeconds: seconds(MotionTokens.skyFace),
    nightSeconds: seconds(MotionTokens.skyNight),
  );
  final ValueNotifier<int> _skyFrame = ValueNotifier<int>(0);
  final ValueNotifier<int> _nightFrame = ValueNotifier<int>(0);

  int _seenAlert = 0;

  /// The views mounted now ([show] minus [hide]).
  int _views = 0;
  bool _reducedMotion = false;
  double _width = 0;
  double _height = 0;
  double _time = 0;

  /// Seconds since the last alert's shake began; null without one.
  double? _shakeElapsed;

  /// Width / height of the pet's drawing.
  @protected
  double get aspectRatio;

  /// Its highest jump, as a share of its height: it never leaves the area.
  @protected
  double get maxLift;

  /// How long [trick] lasts, in seconds.
  @protected
  double trickSeconds(T trick);

  /// How fast it moves along its track on average over the next [dt]
  /// seconds, as a share of its walking speed: 1 always for a steady walk.
  @protected
  double gait(double dt) => 1;

  /// Its posture (sitting, ears…) moves this share (0–1) of the way to
  /// where [activity] and [trick] want it: smooth, never a jump.
  @protected
  void blendPosture(double share);

  /// Back to a happy posture at once (it comes on screen).
  @protected
  void resetPosture();

  /// Its tricks, for a pet that started without them because they come
  /// later (a pet sheet that is still loading, plan 010).
  @protected
  void teachTricks(List<T> tricks, T gentleTrick) =>
      _brain.teach(tricks, gentleTrick);

  /// Counts frames: the painter repaints on each.
  ValueListenable<int> get frame => _frame;

  /// The landscape's living sky (plan 002, HU-04): the sun's faces, the
  /// night while the pet sleeps, the clouds.
  PetSky get sky => _sky;

  /// Counts the frames in which the sky changed (sun, clouds, night): the
  /// sky and the sun repaint on each. Silent while the sky is still.
  ValueListenable<int> get skyFrame => _skyFrame;

  /// Counts the frames in which the night moved: the hills repaint on each.
  ValueListenable<int> get nightFrame => _nightFrame;

  /// The sky comes alive: the "Animated background" setting, and no
  /// reduced motion.
  bool get _animated =>
      _settings.settings.animatedBackground && !_reducedMotion;

  PetActivity get activity => _brain.activity;
  T? get trick => _brain.trick;

  /// How far the trick is, 0 to 1.
  @protected
  double get trickProgress => _brain.trickProgress;

  /// 1 facing right, −1 facing left.
  @protected
  int get facing => _brain.facing;

  /// Seconds since it was created.
  @protected
  double get time => _time;

  /// Reduced motion (system or app setting): slower walk without hops, the
  /// gentle trick only, still tears and "z", no shake.
  bool get reducedMotion => _reducedMotion;
  set reducedMotion(bool value) {
    _reducedMotion = value;
    if (value) _shakeElapsed = null;
  }

  /// A view of the pet was mounted. Only the first one brings it on screen
  /// (its theme was chosen, or the main screen opened): it only advances
  /// while shown, so whatever alerts fired while another theme was on
  /// screen are forgotten: no crying, no shake, its posture back to happy,
  /// the sky where it leads. Another view mounted while it is still shown
  /// (the layout crossed the breakpoint, plan 006 HU-02) leaves it as it
  /// is.
  void show() {
    if (_views++ > 0) return;
    _sadness.reset();
    _shakeElapsed = null;
    resetPosture();
    _sky.settle(activity: _brain.activity, animated: _animated);
    onShown();
  }

  /// A view of the pet went away (it calls this from its dispose).
  void hide() {
    assert(_views > 0, 'hide() without show()');
    if (--_views == 0) onHidden();
  }

  /// The pet came on screen (its first view was mounted).
  @protected
  void onShown() {}

  /// The pet left the screen (its last view went away).
  @protected
  void onHidden() {}

  /// The play area is [width] × [height] logical px.
  void resize(double width, double height) {
    _width = width;
    _height = height;
  }

  /// Height of the pet: the "Pet size" share of the area, never under the
  /// minimum, never so big that its highest jump or its width leave it.
  @protected
  double get petHeight => sizing.petHeight(
    areaWidth: _width,
    areaHeight: _height,
    share: _settings.settings.petSize,
    minHeight: AppSpacing.petMinHeight,
    aspectRatio: aspectRatio,
    maxLift: maxLift,
  );

  double get _petWidth => petHeight * aspectRatio;

  /// Where the pet stands now (before it jumps), feet on the floor.
  Rect get petRect {
    final height = petHeight;
    final width = _petWidth;
    final track = math.max(0, _width - width);
    final left = _width < width ? (_width - width) / 2 : _brain.x * track;
    return Rect.fromLTWH(left, _height - height, width, height);
  }

  /// A tap at [at] (area coordinates): on the pet, a trick if it is
  /// walking. Returns whether it started one.
  bool tap(Offset at) {
    if (!petRect.contains(at)) return false;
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
    final track = _width - _petWidth;
    final speed = _reducedMotion
        ? MotionTokens.petReducedWalkSpeed * petHeight
        : MotionTokens.petWalkSpeed * petHeight * gait(dt);
    _brain.advance(
      dt,
      listening: listening,
      sad: _sadness.isUpset,
      reducedMotion: _reducedMotion,
      // A big pet in a narrow area has a short track: crossing it takes
      // at least as long as walking its own width, so it never turns round
      // several times a second (plan 002, HU-02).
      speed: track > 0 ? speed / math.max(track, _petWidth) : 0,
    );
    blendPosture(1 - math.exp(-dt / seconds(MotionTokens.petPoseBlend)));
    final skyChanged = _sky.advance(
      dt,
      activity: _brain.activity,
      animated: _animated,
      // A trip across is about the area's width.
      cloudRate: _width > 0
          ? MotionTokens.cloudDriftShare *
                MotionTokens.petWalkSpeed *
                petHeight /
                _width
          : 0,
    );
    if (skyChanged) _skyFrame.value++;
    if (_sky.nightChanged) _nightFrame.value++;
    final shake = _shakeElapsed;
    if (shake != null) {
      _shakeElapsed = shake + dt > seconds(MotionTokens.alertShake)
          ? null
          : shake + dt;
    }
    _frame.value++;
  }

  /// Sideways offset of the area after an alert (HU-03); 0 without one.
  @protected
  double get shake => switch (_shakeElapsed) {
    final elapsed? => alertShakeOffset(elapsed),
    null => 0,
  };

  /// 1 open; down to 0.1 in a blink, every few seconds.
  @protected
  double eyeOpen() {
    final every = seconds(MotionTokens.petBlinkEvery);
    final blink = seconds(MotionTokens.petBlink);
    final t = _time % every;
    return t < every - blink ? 1 : 0.1;
  }

  /// The waving paw at [progress] of the wave: always raised high (as in
  /// the approved sketches), waving from there; gentle with reduced motion.
  @protected
  double wave(double progress) {
    final stroke = math.sin(
      2 * math.pi * MotionTokens.petWaveStrokes * progress,
    );
    return _reducedMotion ? 0.75 + 0.1 * stroke : 0.75 + 0.25 * stroke;
  }

  /// 0 at the start of [phase]'s cycle, 1 halfway, 0 again: smooth.
  @protected
  double rise(double phase) => 0.5 * (1 - math.cos(2 * math.pi * phase));

  /// 0 to 1, eased in and out (smoothstep); clamped outside 0–1.
  @protected
  double smooth(double t) {
    final x = t.clamp(0.0, 1.0);
    return x * x * (3 - 2 * x);
  }

  /// 0 to 1 over [start] of a trick's [progress], 1 until [end], back to 0
  /// by its end: smooth.
  @protected
  double hold(double progress, double start, double end) => progress < start
      ? smooth(progress / start)
      : smooth((1 - progress) / (1 - end));

  /// The first whole turn (a multiple of 2π) at or after [angle]: where a
  /// spin cut short ends, always forwards.
  @protected
  double wholeTurnAhead(double angle) =>
      (angle / (2 * math.pi) - 1e-6).ceil() * 2 * math.pi;

  /// Where a falling tear is: still with reduced motion.
  @protected
  double get tearPhase =>
      _reducedMotion ? MotionTokens.petStillTear : cycle(MotionTokens.petTear);

  /// Where the "z" of the sleeping pet is; null awake. Still with reduced
  /// motion.
  @protected
  double? get snorePhase => _brain.activity == PetActivity.sleeping
      ? (_reducedMotion
            ? MotionTokens.petStillSnore
            : cycle(MotionTokens.petSnore))
      : null;

  /// Breathing while asleep: vertical scale of the body (1 = none).
  @protected
  double get breath =>
      _brain.activity == PetActivity.sleeping && !_reducedMotion
      ? 1 + 0.03 * math.sin(2 * math.pi * cycle(MotionTokens.petBreath))
      : 1;

  /// Where [period] is in its cycle, 0–1.
  @protected
  double cycle(Duration period) => (_time / seconds(period)) % 1;

  /// [duration] in seconds.
  static double seconds(Duration duration) =>
      duration.inMicroseconds / Duration.microsecondsPerSecond;

  void dispose() {
    _alert.removeListener(_onAlert);
    _frame.dispose();
    _skyFrame.dispose();
    _nightFrame.dispose();
  }
}
