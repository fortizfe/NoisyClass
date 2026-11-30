import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/app/localization_delegates.dart';
import 'package:noisyclass/data/repositories/noise_level_repository.dart';
import 'package:noisyclass/data/repositories/settings_repository.dart';
import 'package:noisyclass/l10n/app_localizations.dart';
import 'package:noisyclass/ui/alert/view_models/alert_view_model.dart';
import 'package:noisyclass/ui/core/theme/app_theme.dart';
import 'package:noisyclass/ui/listening/view_models/listening_view_model.dart';
import 'package:noisyclass/ui/playground/view_models/playground_view_model.dart';
import 'package:provider/provider.dart';

import '../fakes/fake_microphone_service.dart';

/// Phone in portrait.
const compactSize = Size(390, 844);

/// Laptop, desktop window or classroom board.
const expandedSize = Size(1280, 800);

ListeningViewModel listeningViewModel(
  FakeMicrophoneService microphone, {
  SettingsRepository? settings,
}) => ListeningViewModel(
  repository: NoiseLevelRepository(microphone: microphone),
  settings: settings ?? SettingsRepository(),
);

/// Balls that follow [listening]'s level, with a fixed seed.
PlaygroundViewModel playgroundViewModel(
  ListeningViewModel listening, {
  SettingsRepository? settings,
}) => PlaygroundViewModel(
  level: listening.level,
  settings: settings ?? SettingsRepository(),
  random: math.Random(1),
);

/// The alert of [listening]'s level (HU-03), timed by [clock] (seconds).
AlertViewModel alertViewModel(
  ListeningViewModel listening,
  PlaygroundViewModel playground,
  SettingsRepository settings, {
  double Function()? clock,
}) => AlertViewModel(
  listening: listening,
  settings: settings,
  playground: playground,
  random: math.Random(1),
  clock: clock ?? () => 0,
);

/// Pumps [child] inside the app's theme and localizations, with
/// [listening], [playground] and [alert] provided (by default, balls that
/// follow [listening] and an alert that never fires), at [size],
/// [devicePixelRatio] and [textScale].
Future<void> pumpApp(
  WidgetTester tester,
  Widget child, {
  required ListeningViewModel listening,
  PlaygroundViewModel? playground,
  AlertViewModel? alert,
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
  final balls = playground ?? playgroundViewModel(listening);
  if (playground == null) addTearDown(balls.dispose);
  final alerts =
      alert ?? alertViewModel(listening, balls, SettingsRepository());
  if (alert == null) addTearDown(alerts.dispose);

  await tester.pumpWidget(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<ListeningViewModel>.value(value: listening),
        ChangeNotifierProvider<PlaygroundViewModel>.value(value: balls),
        ChangeNotifierProvider<AlertViewModel>.value(value: alerts),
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
            disableAnimations: disableAnimations,
          ),
          child: app!,
        ),
        home: child,
      ),
    ),
  );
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
