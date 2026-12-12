import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/app/app.dart';
import 'package:noisyclass/data/repositories/settings_repository.dart';
import 'package:noisyclass/domain/models/app_language.dart';
import 'package:noisyclass/domain/models/app_settings.dart';
import 'package:noisyclass/domain/models/app_theme_mode.dart';
import 'package:noisyclass/domain/models/ball_theme_id.dart';
import 'package:noisyclass/l10n/app_localizations.dart';
import 'package:noisyclass/ui/main/widgets/main_screen.dart';
import 'package:noisyclass/ui/pet/widgets/sheet_pet_view.dart';
import 'package:noisyclass/ui/settings/widgets/settings_panel.dart';
import 'package:noisyclass/ui/settings/widgets/settings_slider_row.dart';
import 'package:noisyclass/ui/start/widgets/start_screen.dart';

import '../test/fakes/fake_alert_sound_player.dart';
import '../test/fakes/fake_microphone_service.dart';
import '../test/fakes/fake_tilt_service.dart';

/// HU-06: settings changed in the panel are on the device after the app
/// starts again. Real `shared_preferences` (NSUserDefaults, a JSON file on
/// Linux and Windows…); fake microphone.
///
/// With `--dart-define=NOISYCLASS_KEEP_SETTINGS=true` the changed settings
/// stay saved at the end, to open the real app afterwards and see them.
const bool _keep = bool.fromEnvironment('NOISYCLASS_KEEP_SETTINGS');

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('settings changed in the panel survive a restart', (
    tester,
  ) async {
    // A clean device, and clean again at the end even if the test fails.
    // (It shares the installed app's storage: same bundle id.)
    await (await SettingsRepository.load()).reset();
    if (!_keep) {
      addTearDown(() async => await (await SettingsRepository.load()).reset());
    }

    // First run: the fox is the default theme (plan 002, HU-01).
    final first = await SettingsRepository.load();
    expect(first.settings.themeId, BallThemeId.fox);
    // The balls, to see the ball settings; then the defaults, changed in
    // the panel.
    await first.update(
      first.settings.copyWith(themeId: BallThemeId.colorBalls),
    );
    await tester.pumpWidget(
      App(
        tilt: FakeTiltService(),
        sounds: FakeAlertSoundPlayer(),
        microphone: FakeMicrophoneService(),
        settings: first,
      ),
    );
    await tester.pumpAndSettle();
    final l10n = AppLocalizations.of(tester.element(find.byType(StartScreen)));
    await tester.tap(find.text(l10n.startButton));
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel(l10n.settingsTitle).first);
    await tester.pumpAndSettle();
    expect(find.byType(SettingsPanel), findsOneWidget);

    await tester.tap(
      find.widgetWithText(SwitchListTile, l10n.settingsAlertEnabled),
    );
    await tester.pumpAndSettle();
    // Plan 005, HU-02: a star every minute, then the stars off.
    final interval = find.descendant(
      of: find.byWidgetPredicate(
        (widget) =>
            widget is SettingsSliderRow &&
            widget.label == l10n.settingsStarInterval,
      ),
      matching: find.byType(Slider),
    );
    await tester.ensureVisible(interval);
    await tester.pumpAndSettle();
    await tester.drag(interval, const Offset(-1000, 0));
    await tester.pumpAndSettle();
    final starsSwitch = find.widgetWithText(
      SwitchListTile,
      l10n.settingsStarsEnabled,
    );
    await tester.ensureVisible(starsSwitch);
    await tester.pumpAndSettle();
    await tester.tap(starsSwitch);
    await tester.pumpAndSettle();
    final automatic = find.widgetWithText(
      SwitchListTile,
      l10n.settingsBallCountAutomatic,
    );
    await tester.ensureVisible(automatic);
    await tester.tap(automatic);
    await tester.pumpAndSettle();
    // The language the system does not use, so the change shows.
    final systemSpanish = l10n.localeName == 'es';
    final chosen = systemSpanish ? AppLanguage.en : AppLanguage.es;
    final chosenName = systemSpanish
        ? l10n.settingsLanguageEn
        : l10n.settingsLanguageEs;
    await tester.ensureVisible(find.text(chosenName));
    await tester.tap(find.text(chosenName));
    await tester.pumpAndSettle();

    // The app closes.
    await tester.pumpWidget(const SizedBox());
    await tester.pumpAndSettle();

    // Second run: a new storage instance reads what the device kept.
    final reloaded = await SettingsRepository.load();
    expect(reloaded.settings.alertEnabled, isFalse);
    expect(reloaded.settings.starIntervalMinutes, 1);
    expect(reloaded.settings.starsEnabled, isFalse);
    expect(reloaded.settings.ballCount, isNotNull);
    expect(reloaded.settings.language, chosen);
    expect(reloaded.settings.threshold, const AppSettings().threshold);
    // The migration ran once: the theme chosen afterwards is kept.
    expect(reloaded.settings.themeId, BallThemeId.colorBalls);

    await tester.pumpWidget(
      App(
        tilt: FakeTiltService(),
        sounds: FakeAlertSoundPlayer(),
        microphone: FakeMicrophoneService(),
        settings: reloaded,
      ),
    );
    await tester.pumpAndSettle();
    expect(
      find.text(systemSpanish ? 'Start listening' : 'Empezar a escuchar'),
      findsOneWidget,
    );

    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the fox size changed in the panel survives a restart, and '
      'the fox grows with it (plan 002, HU-02)', (tester) async {
    await (await SettingsRepository.load()).reset();
    if (!_keep) {
      addTearDown(() async => await (await SettingsRepository.load()).reset());
    }

    final first = await SettingsRepository.load();
    expect(first.settings.themeId, BallThemeId.fox);
    await tester.pumpWidget(
      App(
        tilt: FakeTiltService(),
        sounds: FakeAlertSoundPlayer(),
        microphone: FakeMicrophoneService(),
        settings: first,
      ),
    );
    // The fox never stops walking: pump for a while instead of settling.
    Future<void> wait() => tester.pump(const Duration(milliseconds: 600));
    await wait();
    final l10n = AppLocalizations.of(tester.element(find.byType(StartScreen)));
    await tester.tap(find.text(l10n.startButton));
    await wait();
    await wait();
    final small = tester
        .widget<SheetPetView>(find.byType(SheetPetView))
        .viewModel;
    final before = small.petRect.height;

    await tester.tap(find.bySemanticsLabel(l10n.settingsTitle).first);
    await wait();
    final slider = find.descendant(
      of: find.byWidgetPredicate(
        (w) => w is SettingsSliderRow && w.label == l10n.settingsPetSize,
      ),
      matching: find.byType(Slider),
    );
    await tester.ensureVisible(slider);
    await wait();
    // All the way to the right: 60 %, saved when let go.
    await tester.drag(slider, const Offset(2000, 0));
    await wait();
    expect(first.settings.petSize, AppSettings.maxPetSize);
    expect(small.petRect.height, greaterThan(before));

    await tester.pumpWidget(const SizedBox());
    await tester.pump();
    final reloaded = await SettingsRepository.load();
    expect(reloaded.settings.petSize, AppSettings.maxPetSize);
    expect(reloaded.settings.themeId, BallThemeId.fox);
  });

  testWidgets('Dark chosen in the panel turns the whole app dark at once, '
      'and it opens dark after a restart (plan 002, HU-05)', (tester) async {
    await (await SettingsRepository.load()).reset();
    if (!_keep) {
      addTearDown(() async => await (await SettingsRepository.load()).reset());
    }
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.light;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);

    Future<void> wait() => tester.pump(const Duration(milliseconds: 600));
    Brightness brightness(Type screen) =>
        Theme.of(tester.element(find.byType(screen))).brightness;

    final first = await SettingsRepository.load();
    expect(first.settings.themeMode, AppThemeMode.system);
    await tester.pumpWidget(
      App(
        tilt: FakeTiltService(),
        sounds: FakeAlertSoundPlayer(),
        microphone: FakeMicrophoneService(),
        settings: first,
      ),
    );
    await wait();
    final l10n = AppLocalizations.of(tester.element(find.byType(StartScreen)));
    expect(brightness(StartScreen), Brightness.light);
    await tester.tap(find.text(l10n.startButton));
    await wait();
    await wait();

    await tester.tap(find.bySemanticsLabel(l10n.settingsTitle).first);
    await wait();
    final dark = find.widgetWithText(
      RadioListTile<AppThemeMode>,
      l10n.settingsAppearanceDark,
    );
    await tester.ensureVisible(dark);
    await wait();
    await tester.tap(dark);
    await wait();
    expect(first.settings.themeMode, AppThemeMode.dark);
    expect(brightness(MainScreen), Brightness.dark);

    await tester.pumpWidget(const SizedBox());
    await tester.pump();
    final reloaded = await SettingsRepository.load();
    expect(reloaded.settings.themeMode, AppThemeMode.dark);
    await tester.pumpWidget(
      App(
        tilt: FakeTiltService(),
        sounds: FakeAlertSoundPlayer(),
        microphone: FakeMicrophoneService(),
        settings: reloaded,
      ),
    );
    await tester.pump();
    expect(brightness(StartScreen), Brightness.dark, reason: 'first frame');
    await tester.pumpWidget(const SizedBox());
    await tester.pump();
  });
}
