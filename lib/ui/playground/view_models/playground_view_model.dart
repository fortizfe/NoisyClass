import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:noisyclass/data/repositories/settings_repository.dart';
import 'package:noisyclass/domain/physics/ball_count.dart';
import 'package:noisyclass/domain/physics/ball_world.dart';
import 'package:noisyclass/ui/playground/skins/ball_skin.dart';
import 'package:noisyclass/ui/playground/skins/ball_skins.dart';

/// The balls of the main screen: owns the [world], feeds it the noise level
/// × sensitivity and says when frames are needed ([awake]). Each simulated
/// frame bumps [frame] for the painter. This notifier itself only speaks
/// when the [skin] changes. ([awake] can change during layout, from
/// [resize], so it has its own listenable that rebuilds nothing.)
///
/// It sleeps when the balls rest and the level is 5 or less (silence,
/// microphone off, app hidden): no frames, no CPU. Noise, a new size or a
/// new ball count wakes it up.
class PlaygroundViewModel extends ChangeNotifier {
  new({
    required ValueListenable<double> level,
    required SettingsRepository settings,
    required math.Random random,
  }) : _level = level,
       _settings = settings,
       world = BallWorld(random: random) {
    _skin = BallSkins.of(settings.settings.themeId);
    world.setGravityDirection(0, _skin.profile.gravityDirection);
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

  late BallSkin _skin;
  bool _reducedMotion = false;
  double _drive = 0;
  double _width = 0;
  double _height = 0;

  /// The look of the balls (theme from the settings).
  BallSkin get skin => _skin;

  /// Frames are needed.
  ValueListenable<bool> get awake => _awake;
  bool get isAwake => _awake.value;

  /// Counts simulated frames: the painter repaints on each.
  ValueListenable<int> get frame => _frame;

  /// Reduced motion (system or app setting): lower, smoother jumps.
  bool get reducedMotion => _reducedMotion;
  set reducedMotion(bool value) {
    _reducedMotion = value;
    world.reducedMotion = value;
  }

  /// The play area is [width] × [height] logical px.
  void resize(double width, double height) {
    if (width == _width && height == _height) return;
    _width = width;
    _height = height;
    _layOut();
  }

  /// Simulates [dt] seconds (one frame of the view's ticker).
  void advance(double dt) {
    if (!_awake.value) return;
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
    if (world.isResting && _drive <= BallWorld.minLevel) _awake.value = false;
  }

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
    final skin = BallSkins.of(_settings.settings.themeId);
    if (!identical(skin, _skin)) {
      _skin = skin;
      world.setGravityDirection(0, skin.profile.gravityDirection);
      notifyListeners();
    }
    _layOut();
  }

  @override
  void dispose() {
    _level.removeListener(_onLevel);
    _settings.removeListener(_onSettings);
    _frame.dispose();
    _awake.dispose();
    super.dispose();
  }
}
