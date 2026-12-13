import 'dart:async';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
// HU-04
import 'package:noisyclass/data/repositories/alert_sound_repository.dart';
// /HU-04
import 'package:noisyclass/data/repositories/noise_level_repository.dart';
import 'package:noisyclass/data/repositories/screen_repository.dart';
import 'package:noisyclass/data/repositories/settings_repository.dart';
import 'package:noisyclass/data/repositories/tilt_repository.dart';
// HU-04
import 'package:noisyclass/data/services/alert_sound_player.dart';
import 'package:noisyclass/data/services/fullscreen_service.dart';
// /HU-04
import 'package:noisyclass/data/services/microphone_service.dart';
import 'package:noisyclass/data/services/screen_awake_service.dart';
import 'package:noisyclass/data/services/tilt_service.dart';
import 'package:noisyclass/ui/alert/view_models/alert_view_model.dart';
import 'package:noisyclass/ui/classroom/view_models/classroom_mode_view_model.dart';
import 'package:noisyclass/ui/countdown/view_models/countdown_view_model.dart';
import 'package:noisyclass/ui/listening/view_models/listening_view_model.dart';
import 'package:noisyclass/ui/pet/pet_models.dart';
import 'package:noisyclass/ui/playground/view_models/playground_view_model.dart';
import 'package:noisyclass/ui/settings/view_models/settings_view_model.dart';
import 'package:noisyclass/ui/stars/view_models/stars_view_model.dart';
import 'package:provider/provider.dart';

/// Wires services → repositories → view models (the only place that does).
class AppDependencies extends StatelessWidget {
  const new({
    required this.microphone,
    required this.settings,
    required this.tilt,
    // HU-04
    required this.sounds,
    // /HU-04
    required this.child,
    this.screenAwake,
    this.fullscreen,
    this.starsClock,
    this.countdownClock,
    super.key,
  });

  final MicrophoneService microphone;

  /// Created and loaded from the device by `main()`.
  final SettingsRepository settings;

  /// The accelerometer (HU-07).
  final TiltService tilt;

  /// HU-10. Null: the real one.
  final ScreenAwakeService? screenAwake;
  final FullscreenService? fullscreen;
  // HU-04
  /// The alert sounds.
  final AlertSoundPlayer sounds;
  // /HU-04

  /// The stars' clock in seconds (plan 005). Null: a real stopwatch.
  final double Function()? starsClock;

  /// The countdown's clock in seconds (plan 012). Null: the wall clock.
  final double Function()? countdownClock;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<MicrophoneService>(
          create: (_) => microphone,
          dispose: (_, microphone) => microphone.dispose(),
        ),
        Provider<NoiseLevelRepository>(
          create: (context) => NoiseLevelRepository(
            microphone: context.read<MicrophoneService>(),
          ),
        ),
        ChangeNotifierProvider<SettingsRepository>.value(value: settings),
        Provider<TiltRepository>(create: (_) => TiltRepository(service: tilt)),
        // HU-04: the alert sounds.
        Provider<AlertSoundPlayer>(
          create: (_) => sounds,
          dispose: (_, sounds) => unawaited(sounds.dispose()),
        ),
        Provider<AlertSoundRepository>(
          create: (context) =>
              AlertSoundRepository(player: context.read<AlertSoundPlayer>()),
        ),
        // /HU-04
        ChangeNotifierProvider<ListeningViewModel>(
          create: (context) => ListeningViewModel(
            repository: context.read<NoiseLevelRepository>(),
            settings: context.read<SettingsRepository>(),
          ),
        ),
        ChangeNotifierProvider<PlaygroundViewModel>(
          create: (context) => PlaygroundViewModel(
            level: context.read<ListeningViewModel>().level,
            settings: context.read<SettingsRepository>(),
            random: math.Random(),
            tilt: context.read<TiltRepository>(),
          ),
        ),
        // HU-03: the noise alert and the threshold control.
        ChangeNotifierProvider<AlertViewModel>(
          create: (context) => AlertViewModel(
            listening: context.read<ListeningViewModel>(),
            settings: context.read<SettingsRepository>(),
            playground: context.read<PlaygroundViewModel>(),
            // HU-04
            sounds: context.read<AlertSoundRepository>(),
            // /HU-04
            random: math.Random(),
          ),
        ),
        // Plan 005: the stars for calm time.
        ChangeNotifierProvider<StarsViewModel>(
          create: (context) => StarsViewModel(
            listening: context.read<ListeningViewModel>(),
            alert: context.read<AlertViewModel>(),
            settings: context.read<SettingsRepository>(),
            clock: starsClock,
          ),
        ),
        // Plan 012: the countdown, on its own (not tied to the microphone).
        ChangeNotifierProvider<CountdownViewModel>(
          create: (context) => CountdownViewModel(
            settings: context.read<SettingsRepository>(),
            clock: countdownClock,
          ),
        ),
        // The pets of the pet themes (HU-13, plans 003 and 004), from the
        // registry: each made the first time its theme is shown.
        Provider<PetModels>(
          create: (context) => PetModels(
            create: (pet) => pet.create(
              listening: context.read<ListeningViewModel>(),
              alert: context.read<AlertViewModel>(),
              // Plan 002, HU-02: the "Pet size".
              settings: context.read<SettingsRepository>(),
              random: math.Random(),
            ),
          ),
          dispose: (_, pets) => pets.dispose(),
        ),
        // HU-06: the settings panel.
        ChangeNotifierProvider<SettingsViewModel>(
          create: (context) {
            final playground = context.read<PlaygroundViewModel>();
            // HU-04
            final alert = context.read<AlertViewModel>();
            // /HU-04
            return SettingsViewModel(
              settings: context.read<SettingsRepository>(),
              microphones: context.read<NoiseLevelRepository>(),
              currentBallCount: () => playground.ballCount,
              maxBallCount: () => playground.maxBallCount,
              // HU-04
              previewSound: alert.previewSound,
              // /HU-04
            );
          },
        ),
        // HU-10
        Provider<ScreenRepository>(
          create: (_) => ScreenRepository(
            screenAwake: screenAwake ?? ScreenAwakeService(),
            fullscreen: fullscreen ?? FullscreenService(),
          ),
          dispose: (_, screen) => screen.dispose(),
        ),
        ChangeNotifierProvider<ClassroomModeViewModel>(
          create: (context) => ClassroomModeViewModel(
            listening: context.read<ListeningViewModel>(),
            screen: context.read<ScreenRepository>(),
          ),
        ),
      ],
      child: child,
    );
  }
}
