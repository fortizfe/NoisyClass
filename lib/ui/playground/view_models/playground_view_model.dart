import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:noisyclass/data/repositories/settings_repository.dart';
import 'package:noisyclass/data/repositories/tilt_repository.dart';
import 'package:noisyclass/domain/alert/alert_upset.dart';
import 'package:noisyclass/domain/models/ball_theme_id.dart';
import 'package:noisyclass/domain/physics/ball_count.dart';
import 'package:noisyclass/domain/physics/ball_count.dart'
    as counts
    show maxBallCount;
import 'package:noisyclass/domain/physics/ball_world.dart';
import 'package:noisyclass/ui/alert/alert_shake.dart';
import 'package:noisyclass/ui/core/theme/motion_tokens.dart';
import 'package:noisyclass/ui/playground/skins/ball_mood.dart';
import 'package:noisyclass/ui/playground/skins/ball_skin.dart';
import 'package:noisyclass/ui/playground/skins/ball_skins.dart';
import 'package:noisyclass/ui/playground/view_models/playground_tilt.dart';

/// The balls of the main screen: owns the [world], feeds it the noise level
/// × sensitivity and says when frames are needed ([awake]). Each simulated
/// frame bumps [frame] for the painter. This notifier itself only speaks
/// when the [skin] changes. ([awake] can change during layout, from
/// [resize], so it has its own listenable that rebuilds nothing.)
///
/// It sleeps when the balls rest and the level is 5 or less (silence,
/// microphone off, app hidden): no frames, no CPU. Noise, a new size, a
/// new ball count or an alert's jump ([react]) wakes it up.
///
/// The [mood] follows the pets' rule ([AlertUpset], plan 006): angry from
/// an alert until the level has been under the threshold for 1 s, timed by
/// the level samples ([updateMood]), not by frames, so it may sleep angry.
/// The rule runs under a pet too; from a pet to a ball theme the balls come
/// back calm, between two ball themes they stay as they are.
class PlaygroundViewModel extends ChangeNotifier {
  new({
    required ValueListenable<double> level,
    required SettingsRepository settings,
    required math.Random random,
    TiltRepository? tilt,
  }) : _level = level,
       _settings = settings,
       world = BallWorld(random: random) {
    _themeId = settings.settings.themeId;
    _skin = BallSkins.of(_themeId);
    _applyGravity();
    if (tilt != null) {
      _tilt = PlaygroundTilt(repository: tilt, onDirection: _onTilt);
    }
    level.addListener(_onLevel);
    settings.addListener(_onSettings);
  }

  /// Rise time of the level with reduced motion: no sudden jumps.
  static const double _reducedRiseSeconds = 0.3;

  final ValueListenable<double> _level;
  final SettingsRepository _settings;
  final BallWorld world;
  final ValueNotifier<int> _frame = ValueNotifier<int>(0);
  final ValueNotifier<bool> _awake = ValueNotifier<bool>(false);
  final ValueNotifier<BallMood> _mood = ValueNotifier<BallMood>(BallMood.calm);
  final ValueNotifier<double> _shake = ValueNotifier<double>(0);

  late BallThemeId _themeId;
  late BallSkin _skin;
  bool _reducedMotion = false;
  double _drive = 0;
  double _width = 0;
  double _height = 0;

  /// Angry from an alert until 1 s of calm (plan 006).
  final AlertUpset _upset = AlertUpset();

  /// Seconds left of the shake (HU-03).
  double _shakeLeft = 0;

  /// The look of the balls (theme from the settings).
  BallSkin get skin => _skin;

  /// Frames are needed.
  ValueListenable<bool> get awake => _awake;
  bool get isAwake => _awake.value;

  /// Counts simulated frames: the painter repaints on each.
  ValueListenable<int> get frame => _frame;

  /// Calm, or angry from an alert until 1 s under the threshold (plan
  /// 006). Read by the painter on each paint.
  ValueListenable<BallMood> get mood => _mood;

  /// Sideways offset (logical px) of the play area while it shakes after an
  /// alert; 0 otherwise. Read by the painter on each frame.
  ValueListenable<double> get shake => _shake;

  /// Reduced motion (system or app setting): lower, smoother jumps.
  bool get reducedMotion => _reducedMotion;
  set reducedMotion(bool value) {
    _reducedMotion = value;
    world.reducedMotion = value;
    _tilt?.reducedMotion = value;
  }

  // HU-07: tilting the device.
  PlaygroundTilt? _tilt;
  ({double x, double y})? _tiltDirection;

  /// The play area is shown, in an interface in [landscape] or portrait:
  /// tilting can start (Android and iOS, without reduced motion).
  void showTilt({required bool landscape}) => _tilt?.show(landscape: landscape);

  /// The play area went away: the accelerometer is closed.
  void hideTilt() => _tilt?.hide();

  void _onTilt(({double x, double y})? direction) {
    _tiltDirection = direction;
    _applyGravity();
    wake();
  }

  /// The theme's gravity, turned to where the device leans (bubbles rise
  /// against it).
  void _applyGravity() {
    final pull = _skin.profile.gravityDirection;
    final tilt = _tiltDirection;
    if (tilt == null) {
      world.setGravityDirection(0, pull);
    } else {
      world.setGravityDirection(tilt.x * pull, tilt.y * pull);
    }
  }

  /// Balls there are now.
  int get ballCount => world.count;

  /// Most balls this play area fits (the settings' slider goes up to it).
  int get maxBallCount => counts.maxBallCount(
    _width,
    _height,
    sizeFactor: _skin.profile.sizeFactor,
  );

  /// Something moved the balls (a hand, the tilt): frames are needed.
  void wake() {
    if (world.count > 0) _awake.value = true;
  }

  /// The play area is [width] × [height] logical px.
  void resize(double width, double height) {
    if (width == _width && height == _height) return;
    _width = width;
    _height = height;
    _layOut();
  }

  /// An alert fired (HU-03): the balls look angry (until [updateMood] says
  /// 1 s of calm went by), jump against gravity at full speed and the area
  /// shakes. With reduced motion, only the angry look.
  void react() {
    _upset.alertFired();
    _mood.value = BallMood.angry;
    if (_reducedMotion) return;
    final speed = world.jumpSpeed;
    world.impulseAll(-world.gravityX * speed, -world.gravityY * speed);
    _shakeLeft = _seconds(MotionTokens.alertShake);
    _awake.value = world.count > 0;
  }

  /// [dt] seconds of noise went by after the last call (plan 006): the
  /// level was [over] the threshold or not, with the alert [alertEnabled]
  /// and the microphone [listening] or not.
  void updateMood(
    double dt, {
    required bool over,
    required bool alertEnabled,
    required bool listening,
  }) {
    _upset.update(
      dt,
      over: over,
      alertEnabled: alertEnabled,
      listening: listening,
    );
    _mood.value = _upset.isUpset ? BallMood.angry : BallMood.calm;
  }

  /// The balls come back after a pet: calm and still, whatever alerts they
  /// never showed (plan 006).
  void _calmDown() {
    _upset.reset();
    _mood.value = BallMood.calm;
    _shakeLeft = 0;
    _shake.value = 0;
  }

  /// Simulates [dt] seconds (one frame of the view's ticker).
  void advance(double dt) {
    if (!_awake.value) return;
    _advanceReaction(dt);
    final target = _level.value;
    _drive = _reducedMotion && target > _drive
        ? _drive + (target - _drive) * (1 - math.exp(-dt / _reducedRiseSeconds))
        : target;
    world.advance(
      dt,
      level: _drive,
      sensitivity: _settings.settings.sensitivity,
    );
    _frame.value++;
    if (world.isResting && _drive <= BallWorld.minLevel) {
      _awake.value = false;
    }
  }

  void _advanceReaction(double dt) {
    if (_shakeLeft > 0) {
      _shakeLeft = math.max(0, _shakeLeft - dt);
      _shake.value = alertShakeOffset(
        _seconds(MotionTokens.alertShake) - _shakeLeft,
      );
    }
  }

  static double _seconds(Duration duration) =>
      duration.inMicroseconds / Duration.microsecondsPerSecond;

  void _layOut() {
    if (_width <= 0 || _height <= 0) return;
    final sizeFactor = _skin.profile.sizeFactor;
    final count = effectiveBallCount(
      _width,
      _height,
      manual: _settings.settings.ballCount,
      sizeFactor: sizeFactor,
    );
    final meanRadius = meanBallRadius(_width, _height, sizeFactor: sizeFactor);
    if (count == world.count &&
        _width == world.width &&
        _height == world.height &&
        meanRadius == world.meanRadius) {
      return;
    }
    world.resize(_width, _height, count: count, meanRadius: meanRadius);
    _awake.value = true;
  }

  void _onLevel() {
    if (_level.value > BallWorld.minLevel && world.count > 0) {
      _awake.value = true;
    }
  }

  void _onSettings() {
    final themeId = _settings.settings.themeId;
    if (_themeId.isPet && !themeId.isPet) _calmDown();
    _themeId = themeId;
    final skin = BallSkins.of(themeId);
    if (!identical(skin, _skin)) {
      _skin = skin;
      _applyGravity();
      notifyListeners();
    }
    _layOut();
  }

  @override
  void dispose() {
    _level.removeListener(_onLevel);
    _settings.removeListener(_onSettings);
    _tilt?.dispose();
    _frame.dispose();
    _awake.dispose();
    _mood.dispose();
    _shake.dispose();
    super.dispose();
  }
}
