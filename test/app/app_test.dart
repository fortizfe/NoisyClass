import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/app/app.dart';
import 'package:noisyclass/data/repositories/settings_repository.dart';
import 'package:noisyclass/domain/models/app_language.dart';
import 'package:noisyclass/domain/models/app_settings.dart';
import 'package:noisyclass/domain/models/app_theme_mode.dart';
import 'package:noisyclass/domain/models/ball_theme_id.dart';
import 'package:noisyclass/ui/alert/widgets/alert_overlay.dart';
import 'package:noisyclass/ui/core/widgets/reduced_motion.dart';
import 'package:noisyclass/ui/main/widgets/main_screen.dart';
import 'package:noisyclass/ui/playground/view_models/playground_view_model.dart';
import 'package:noisyclass/ui/start/widgets/start_screen.dart';
import 'package:provider/provider.dart';

import '../fakes/fake_alert_sound_player.dart';
import '../fakes/fake_fullscreen_service.dart';
import '../fakes/fake_microphone_service.dart';
import '../fakes/fake_screen_awake_service.dart';
import '../fakes/fake_tilt_service.dart';
import '../helpers/ball_settings.dart';

void main() {
  testWidgets('opens on the start screen and moves to the meter when granted', (
    tester,
  ) async {
    final microphone = FakeMicrophoneService();
    await tester.pumpWidget(
      App(
        microphone: microphone,
        settings: ballSettingsRepository(),
        tilt: FakeTiltService(),
        sounds: FakeAlertSoundPlayer(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(StartScreen), findsOneWidget);
    expect(microphone.permissionRequests, 0);

    await tester.tap(find.text('Start listening'));
    await tester.pumpAndSettle();

    expect(find.byType(MainScreen), findsOneWidget);
    expect(find.byType(StartScreen), findsNothing);
  });

  testWidgets('stays on the start screen when the permission is denied', (
    tester,
  ) async {
    final microphone = FakeMicrophoneService()..permissionGranted = false;
    await tester.pumpWidget(
      App(
        microphone: microphone,
        settings: ballSettingsRepository(),
        tilt: FakeTiltService(),
        sounds: FakeAlertSoundPlayer(),
      ),
    );
    await tester.tap(find.text('Start listening'));
    await tester.pumpAndSettle();
    expect(find.byType(StartScreen), findsOneWidget);
  });

  testWidgets('releases the microphone when the app goes away', (tester) async {
    final microphone = FakeMicrophoneService();
    await tester.pumpWidget(
      App(
        microphone: microphone,
        settings: ballSettingsRepository(),
        tilt: FakeTiltService(),
        sounds: FakeAlertSoundPlayer(),
      ),
    );
    await tester.tap(find.text('Start listening'));
    await tester.pumpAndSettle();

    await tester.pumpWidget(const SizedBox());
    await tester.pumpAndSettle();
    expect(microphone.disposed, isTrue);
  });

  testWidgets('speaks the system language: Spanish', (tester) async {
    tester.platformDispatcher.localesTestValue = const [Locale('es', 'ES')];
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);
    await tester.pumpWidget(
      App(
        microphone: FakeMicrophoneService(),
        settings: ballSettingsRepository(),
        tilt: FakeTiltService(),
        sounds: FakeAlertSoundPlayer(),
      ),
    );
    expect(find.text('Empezar a escuchar'), findsOneWidget);
  });

  testWidgets('falls back to English for any other language', (tester) async {
    tester.platformDispatcher.localesTestValue = const [Locale('fr', 'FR')];
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);
    await tester.pumpWidget(
      App(
        microphone: FakeMicrophoneService(),
        settings: ballSettingsRepository(),
        tilt: FakeTiltService(),
        sounds: FakeAlertSoundPlayer(),
      ),
    );
    expect(find.text('Start listening'), findsOneWidget);
  });

  group('settings (HU-06)', () {
    testWidgets('a chosen language beats the system one', (tester) async {
      tester.platformDispatcher.localesTestValue = const [Locale('en', 'US')];
      addTearDown(tester.platformDispatcher.clearLocalesTestValue);
      await tester.pumpWidget(
        App(
          tilt: FakeTiltService(),
          sounds: FakeAlertSoundPlayer(),
          microphone: FakeMicrophoneService(),
          settings: SettingsRepository(
            initial: const AppSettings(
              language: AppLanguage.es,
              themeId: BallThemeId.colorBalls,
            ),
          ),
        ),
      );
      expect(find.text('Empezar a escuchar'), findsOneWidget);
    });

    testWidgets('changing the language changes every text at once; System '
        'goes back to the system one (English for others)', (tester) async {
      tester.platformDispatcher.localesTestValue = const [Locale('fr', 'FR')];
      addTearDown(tester.platformDispatcher.clearLocalesTestValue);
      final settings = ballSettingsRepository();
      await tester.pumpWidget(
        App(
          tilt: FakeTiltService(),
          sounds: FakeAlertSoundPlayer(),
          microphone: FakeMicrophoneService(),
          settings: settings,
        ),
      );
      expect(find.text('Start listening'), findsOneWidget);

      await settings.update(const AppSettings(language: AppLanguage.es));
      await tester.pumpAndSettle();
      expect(find.text('Empezar a escuchar'), findsOneWidget);

      await settings.update(const AppSettings());
      await tester.pumpAndSettle();
      expect(find.text('Start listening'), findsOneWidget);
    });

    testWidgets('choosing Español in the panel changes the texts at once', (
      tester,
    ) async {
      tester.platformDispatcher.localesTestValue = const [Locale('en', 'US')];
      addTearDown(tester.platformDispatcher.clearLocalesTestValue);
      final settings = ballSettingsRepository();
      await tester.pumpWidget(
        App(
          tilt: FakeTiltService(),
          sounds: FakeAlertSoundPlayer(),
          microphone: FakeMicrophoneService(),
          settings: settings,
        ),
      );
      await tester.tap(find.text('Start listening'));
      await tester.pumpAndSettle();
      await tester.tap(find.bySemanticsLabel('Settings'));
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('Español'));
      await tester.tap(find.text('Español'));
      await tester.pumpAndSettle();

      expect(settings.settings.language, AppLanguage.es);
      expect(find.text('Ajustes'), findsWidgets);
      expect(find.text('Restablecer ajustes'), findsOneWidget);
    });

    testWidgets('the own reduce motion switch acts as the system one', (
      tester,
    ) async {
      final settings = ballSettingsRepository();
      await tester.pumpWidget(
        App(
          tilt: FakeTiltService(),
          sounds: FakeAlertSoundPlayer(),
          microphone: FakeMicrophoneService(),
          settings: settings,
        ),
      );
      bool reduced() =>
          isReducedMotion(tester.element(find.byType(StartScreen)));
      expect(reduced(), isFalse);

      await settings.update(const AppSettings(reduceMotion: true));
      await tester.pump();
      expect(reduced(), isTrue);
      expect(
        MediaQuery.disableAnimationsOf(
          tester.element(find.byType(StartScreen)),
        ),
        isTrue,
      );
    });
  });

  testWidgets('the own reduce motion switch reaches the alert (HU-03) and '
      'the balls on the main screen', (tester) async {
    final settings = ballSettingsRepository();
    await tester.pumpWidget(
      App(
        tilt: FakeTiltService(),
        sounds: FakeAlertSoundPlayer(),
        microphone: FakeMicrophoneService(),
        settings: settings,
      ),
    );
    await tester.tap(find.text('Start listening'));
    await tester.pumpAndSettle();
    final playground = Provider.of<PlaygroundViewModel>(
      tester.element(find.byType(MainScreen)),
      listen: false,
    );
    expect(isReducedMotion(tester.element(find.byType(AlertOverlay))), isFalse);
    expect(playground.reducedMotion, isFalse);

    await settings.update(const AppSettings(reduceMotion: true));
    await tester.pump();

    expect(isReducedMotion(tester.element(find.byType(AlertOverlay))), isTrue);
    expect(playground.reducedMotion, isTrue);
  });

  testWidgets('the balls follow the settings given to the app', (tester) async {
    final settings = SettingsRepository(
      initial: const AppSettings(
        ballCount: 40,
        themeId: BallThemeId.colorBalls,
      ),
    );
    await tester.pumpWidget(
      App(
        microphone: FakeMicrophoneService(),
        settings: settings,
        tilt: FakeTiltService(),
        sounds: FakeAlertSoundPlayer(),
      ),
    );
    await tester.tap(find.text('Start listening'));
    await tester.pumpAndSettle();

    final playground = Provider.of<PlaygroundViewModel>(
      tester.element(find.byType(MainScreen)),
      listen: false,
    );
    expect(playground.world.count, 40);
  });

  testWidgets('the tilt sensor given to the app moves the balls', (
    tester,
  ) async {
    final sensor = FakeTiltService();
    await tester.pumpWidget(
      App(
        sounds: FakeAlertSoundPlayer(),
        microphone: FakeMicrophoneService(),
        settings: ballSettingsRepository(),
        tilt: sensor,
      ),
    );
    expect(sensor.opens, 0, reason: 'not on the start screen');

    await tester.tap(find.text('Start listening'));
    await tester.pumpAndSettle();
    expect(sensor.isListening, isTrue);

    await tester.pumpWidget(const SizedBox());
    await tester.pumpAndSettle();
    expect(sensor.isListening, isFalse);
  });

  testWidgets("the app's own reduced motion stops the tilt and slows throws", (
    tester,
  ) async {
    final sensor = FakeTiltService();
    final settings = ballSettingsRepository();
    await tester.pumpWidget(
      App(
        sounds: FakeAlertSoundPlayer(),
        microphone: FakeMicrophoneService(),
        settings: settings,
        tilt: sensor,
      ),
    );
    await tester.tap(find.text('Start listening'));
    await tester.pumpAndSettle();
    final playground = Provider.of<PlaygroundViewModel>(
      tester.element(find.byType(MainScreen)),
      listen: false,
    );
    expect(sensor.isListening, isTrue);
    expect(playground.reducedMotion, isFalse);

    await settings.update(settings.settings.copyWith(reduceMotion: true));
    await tester.pumpAndSettle();

    expect(sensor.isListening, isFalse);
    // The throw limit (800 px/s) follows this flag: ball_grab_controller_test.
    expect(playground.reducedMotion, isTrue);

    await settings.update(settings.settings.copyWith(reduceMotion: false));
    await tester.pumpAndSettle();
    expect(sensor.isListening, isTrue);
  });

  testWidgets('classroom mode: screen on while listening, full screen', (
    tester,
  ) async {
    final screenAwake = FakeScreenAwakeService();
    final fullscreen = FakeFullscreenService();
    await tester.pumpWidget(
      App(
        sounds: FakeAlertSoundPlayer(),
        microphone: FakeMicrophoneService(),
        settings: ballSettingsRepository(),
        tilt: FakeTiltService(),
        screenAwake: screenAwake,
        fullscreen: fullscreen,
      ),
    );
    await tester.tap(find.text('Start listening'));
    await tester.pumpAndSettle();
    expect(screenAwake.held, isTrue);

    await tester.tap(find.bySemanticsLabel('Full screen'));
    await tester.pumpAndSettle();
    expect(fullscreen.fullscreen, isTrue);

    await tester.pumpWidget(const SizedBox());
    await tester.pumpAndSettle();
    expect(screenAwake.held, isFalse);
  });

  group('light or dark (plan 002, HU-05)', () {
    Future<Brightness> brightnessWith(
      WidgetTester tester,
      AppThemeMode mode, {
      required Brightness system,
    }) async {
      tester.platformDispatcher.platformBrightnessTestValue = system;
      addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
      await tester.pumpWidget(
        App(
          tilt: FakeTiltService(),
          sounds: FakeAlertSoundPlayer(),
          microphone: FakeMicrophoneService(),
          settings: SettingsRepository(
            initial: AppSettings(
              themeMode: mode,
              themeId: BallThemeId.colorBalls,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      return Theme.of(tester.element(find.byType(StartScreen))).brightness;
    }

    for (final (mode, system, expected) in [
      (AppThemeMode.system, Brightness.light, Brightness.light),
      (AppThemeMode.system, Brightness.dark, Brightness.dark),
      (AppThemeMode.light, Brightness.dark, Brightness.light),
      (AppThemeMode.dark, Brightness.light, Brightness.dark),
    ]) {
      testWidgets('${mode.name} with a ${system.name} system: '
          '${expected.name}', (tester) async {
        expect(await brightnessWith(tester, mode, system: system), expected);
      });
    }

    testWidgets('a new choice applies at once; System follows the system '
        'again, also when it changes', (tester) async {
      tester.platformDispatcher.platformBrightnessTestValue = Brightness.light;
      addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
      final settings = ballSettingsRepository();
      await tester.pumpWidget(
        App(
          tilt: FakeTiltService(),
          sounds: FakeAlertSoundPlayer(),
          microphone: FakeMicrophoneService(),
          settings: settings,
        ),
      );
      await tester.pumpAndSettle();
      Brightness now() =>
          Theme.of(tester.element(find.byType(StartScreen))).brightness;
      expect(now(), Brightness.light);

      await settings.update(
        settings.settings.copyWith(themeMode: AppThemeMode.dark),
      );
      await tester.pumpAndSettle();
      expect(now(), Brightness.dark);

      // Chosen: the system's change does not matter.
      tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
      await settings.update(
        settings.settings.copyWith(themeMode: AppThemeMode.light),
      );
      await tester.pumpAndSettle();
      expect(now(), Brightness.light);

      await settings.update(
        settings.settings.copyWith(themeMode: AppThemeMode.system),
      );
      await tester.pumpAndSettle();
      expect(now(), Brightness.dark);
      tester.platformDispatcher.platformBrightnessTestValue = Brightness.light;
      await tester.pumpAndSettle();
      expect(now(), Brightness.light);
    });
  });
}
