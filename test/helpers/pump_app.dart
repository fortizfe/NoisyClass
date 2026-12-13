import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/app/localization_delegates.dart';
import 'package:noisyclass/data/repositories/alert_sound_repository.dart';
import 'package:noisyclass/data/repositories/noise_level_repository.dart';
import 'package:noisyclass/data/repositories/screen_repository.dart';
import 'package:noisyclass/data/repositories/settings_repository.dart';
import 'package:noisyclass/domain/models/ball_theme_id.dart';
import 'package:noisyclass/l10n/app_localizations.dart';
import 'package:noisyclass/ui/alert/view_models/alert_view_model.dart';
import 'package:noisyclass/ui/classroom/view_models/classroom_mode_view_model.dart';
import 'package:noisyclass/ui/core/theme/app_theme.dart';
import 'package:noisyclass/ui/countdown/view_models/countdown_view_model.dart';
import 'package:noisyclass/ui/listening/view_models/listening_view_model.dart';
import 'package:noisyclass/ui/pet/pet_entry.dart';
import 'package:noisyclass/ui/pet/pet_models.dart';
import 'package:noisyclass/ui/pet/view_models/pet_view_model.dart';
import 'package:noisyclass/ui/playground/view_models/playground_view_model.dart';
import 'package:noisyclass/ui/settings/view_models/settings_view_model.dart';
import 'package:noisyclass/ui/stars/view_models/stars_view_model.dart';
import 'package:provider/provider.dart';

import '../fakes/fake_alert_sound_player.dart';
import '../fakes/fake_fullscreen_service.dart';
import '../fakes/fake_microphone_service.dart';
import '../fakes/fake_screen_awake_service.dart';
import 'ball_settings.dart';

/// Phone in portrait.
const compactSize = Size(390, 844);

/// Laptop, desktop window or classroom board.
const expandedSize = Size(1280, 800);

/// A wide classroom board: the expanded meter strip has room for its
/// labelled buttons (plan 007 HU-02) even in the test font, which draws
/// every glyph a full em wide, about twice as wide as a real font.
const boardSize = Size(2048, 800);

ListeningViewModel listeningViewModel(
  FakeMicrophoneService microphone, {
  SettingsRepository? settings,
}) => ListeningViewModel(
  repository: NoiseLevelRepository(microphone: microphone),
  settings: settings ?? ballSettingsRepository(),
);

/// Balls that follow [listening]'s level, with a fixed seed.
PlaygroundViewModel playgroundViewModel(
  ListeningViewModel listening, {
  SettingsRepository? settings,
}) => PlaygroundViewModel(
  level: listening.level,
  settings: settings ?? ballSettingsRepository(),
  random: math.Random(1),
);

/// The alert of [listening]'s level (HU-03), timed by [clock] (seconds),
/// with its sounds played by [player] (HU-04; by default, a fake one).
AlertViewModel alertViewModel(
  ListeningViewModel listening,
  PlaygroundViewModel playground,
  SettingsRepository settings, {
  double Function()? clock,
  FakeAlertSoundPlayer? player,
}) => AlertViewModel(
  listening: listening,
  settings: settings,
  playground: playground,
  sounds: AlertSoundRepository(player: player ?? FakeAlertSoundPlayer()),
  random: math.Random(1),
  clock: clock ?? () => 0,
);

/// The settings panel's view model over [settings], listing [microphone]'s
/// devices, with the ball counts of [playground]; sound previews go to
/// [alert] (HU-04; without one, nowhere).
SettingsViewModel settingsViewModel(
  SettingsRepository settings,
  FakeMicrophoneService microphone,
  PlaygroundViewModel playground, {
  AlertViewModel? alert,
}) => SettingsViewModel(
  settings: settings,
  microphones: NoiseLevelRepository(microphone: microphone),
  currentBallCount: () => playground.ballCount,
  maxBallCount: () => playground.maxBallCount,
  previewSound: alert?.previewSound ?? (_) {},
);

/// The pet of [pet] (plan 004, HU-02) for [listening] and [alert], sized by
/// [settings], with a fixed seed.
PetViewModel<Object> petViewModel(
  PetEntry pet,
  ListeningViewModel listening,
  AlertViewModel alert,
  SettingsRepository settings,
) => pet.create(
  listening: listening,
  alert: alert,
  settings: settings,
  random: math.Random(1),
);

/// Classroom mode over fake services (HU-10).
ClassroomModeViewModel classroomViewModel(
  ListeningViewModel listening, {
  FakeScreenAwakeService? screenAwake,
  FakeFullscreenService? fullscreen,
}) => ClassroomModeViewModel(
  listening: listening,
  screen: ScreenRepository(
    screenAwake: screenAwake ?? FakeScreenAwakeService(),
    fullscreen: fullscreen ?? FakeFullscreenService(),
  ),
);

/// Pumps [child] inside the app's theme and localizations, with
/// [listening], [playground] and [alert] provided (by default, balls that
/// follow [listening] and an alert that never fires), at [size],
/// [devicePixelRatio] and [textScale]. [settings] (default: in memory,
/// shared by the balls, the alert and the panel) and [settingsModel]
/// (default: one over [settings] with a single fake microphone) are
/// provided too, and [classroom] (default: a classroom mode over fake
/// services), [stars] (plan 005; default: over [listening] and the alert)
/// [countdown] (plan 012; default: over [settings], on the wall clock)
/// and the pets' view models (plan 004, HU-02): those in [pets],
/// by theme, and any other made over [listening] and the alert when its
/// theme is shown.
Future<void> pumpApp(
  WidgetTester tester,
  Widget child, {
  required ListeningViewModel listening,
  PlaygroundViewModel? playground,
  AlertViewModel? alert,
  SettingsRepository? settings,
  SettingsViewModel? settingsModel,
  ClassroomModeViewModel? classroom,
  StarsViewModel? stars,
  CountdownViewModel? countdown,
  Map<BallThemeId, PetViewModel<Object>> pets = const {},
  Size size = compactSize,
  double devicePixelRatio = 1,
  double textScale = 1,
  bool disableAnimations = false,
  Locale locale = const Locale('en'),
  Brightness brightness = Brightness.light,
}) async {
  tester.view
    ..physicalSize = size * devicePixelRatio
    ..devicePixelRatio = devicePixelRatio;
  addTearDown(tester.view.reset);
  final repository = settings ?? ballSettingsRepository();
  final balls =
      playground ?? playgroundViewModel(listening, settings: repository);
  if (playground == null) addTearDown(balls.dispose);
  final alerts = alert ?? alertViewModel(listening, balls, repository);
  if (alert == null) addTearDown(alerts.dispose);
  final panel =
      settingsModel ??
      settingsViewModel(
        repository,
        FakeMicrophoneService(),
        balls,
        alert: alerts,
      );
  if (settingsModel == null) addTearDown(panel.dispose);
  final screen = classroom ?? classroomViewModel(listening);
  if (classroom == null) addTearDown(screen.dispose);
  final starsModel =
      stars ??
      StarsViewModel(listening: listening, alert: alerts, settings: repository);
  if (stars == null) addTearDown(starsModel.dispose);
  final countdownModel = countdown ?? CountdownViewModel(settings: repository);
  if (countdown == null) addTearDown(countdownModel.dispose);
  // The pets made here are disposed here; the given ones, by their tests.
  // One tear-down for all, registered now: it runs after the tree is
  // unmounted below, even for a pet first shown late in the test.
  final madePets = <PetViewModel<Object>>[];
  addTearDown(() {
    for (final model in madePets) {
      model.dispose();
    }
  });
  final petModels = PetModels(
    create: (pet) {
      if (pets[pet.id] case final model?) return model;
      final model = petViewModel(pet, listening, alerts, repository);
      madePets.add(model);
      return model;
    },
  );

  await tester.pumpWidget(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<ListeningViewModel>.value(value: listening),
        ChangeNotifierProvider<PlaygroundViewModel>.value(value: balls),
        ChangeNotifierProvider<AlertViewModel>.value(value: alerts),
        ChangeNotifierProvider<SettingsRepository>.value(value: repository),
        ChangeNotifierProvider<SettingsViewModel>.value(value: panel),
        ChangeNotifierProvider<ClassroomModeViewModel>.value(value: screen),
        ChangeNotifierProvider<StarsViewModel>.value(value: starsModel),
        ChangeNotifierProvider<CountdownViewModel>.value(value: countdownModel),
        Provider<PetModels>.value(value: petModels),
      ],
      child: MaterialApp(
        theme: brightness == Brightness.light
            ? AppTheme.light()
            : AppTheme.dark(),
        locale: locale,
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, app) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: TextScaler.linear(textScale),
            // Like App: the system setting or the one asked for.
            disableAnimations:
                disableAnimations || MediaQuery.disableAnimationsOf(context),
          ),
          child: app!,
        ),
        home: child,
      ),
    ),
  );
  // Tear-downs run last-registered first: the tree goes before any view
  // model above or in the test's tearDown is disposed. A failed test
  // leaves its tree mounted, and its tickers would otherwise run once more
  // over disposed view models when the next test starts.
  addTearDown(() => tester.pumpWidget(const SizedBox.shrink()));
}

/// The four built-in accessibility guidelines every screen must meet.
Future<void> expectAccessibilityGuidelines(WidgetTester tester) async {
  await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
  await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
  await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
  await expectLater(tester, meetsGuideline(textContrastGuideline));
}

/// The `material_ui` [Tooltip] with [message]. (`find.byTooltip` looks for
/// the Tooltip of `package:flutter/material.dart`.)
Finder findTooltip(String message) => find.byWidgetPredicate(
  (widget) => widget is Tooltip && widget.message == message,
);
