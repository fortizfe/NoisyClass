import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/app/app.dart';
import 'package:noisyclass/data/repositories/settings_repository.dart';
import 'package:noisyclass/domain/models/app_language.dart';
import 'package:noisyclass/domain/models/app_settings.dart';
import 'package:noisyclass/l10n/app_localizations.dart';
import 'package:noisyclass/ui/settings/widgets/settings_panel.dart';
import 'package:noisyclass/ui/start/widgets/start_screen.dart';

import '../test/fakes/fake_microphone_service.dart';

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
    // A clean device.
    await (await SettingsRepository.load()).reset();

    // First run: the defaults, changed in the panel.
    await tester.pumpWidget(
      App(
        microphone: FakeMicrophoneService(),
        settings: await SettingsRepository.load(),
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
    final automatic = find.widgetWithText(
      SwitchListTile,
      l10n.settingsBallCountAutomatic,
    );
    await tester.ensureVisible(automatic);
    await tester.tap(automatic);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text(l10n.settingsLanguageEs));
    await tester.tap(find.text(l10n.settingsLanguageEs));
    await tester.pumpAndSettle();

    // The app closes.
    await tester.pumpWidget(const SizedBox());
    await tester.pumpAndSettle();

    // Second run: a new storage instance reads what the device kept.
    final reloaded = await SettingsRepository.load();
    expect(reloaded.settings.alertEnabled, isFalse);
    expect(reloaded.settings.ballCount, isNotNull);
    expect(reloaded.settings.language, AppLanguage.es);
    expect(reloaded.settings.threshold, const AppSettings().threshold);

    await tester.pumpWidget(
      App(microphone: FakeMicrophoneService(), settings: reloaded),
    );
    await tester.pumpAndSettle();
    expect(find.text('Empezar a escuchar'), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    if (!_keep) await reloaded.reset();
  });
}
