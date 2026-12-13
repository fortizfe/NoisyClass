import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/data/repositories/settings_repository.dart';
import 'package:noisyclass/domain/models/app_settings.dart';
import 'package:noisyclass/ui/listening/view_models/listening_view_model.dart';
import 'package:noisyclass/ui/settings/widgets/settings_panel.dart';

import '../../fakes/fake_microphone_service.dart';
import '../../helpers/ball_settings.dart';
import '../../helpers/pump_app.dart';

/// The countdown's switch in the settings (plan 012, HU-01).
void main() {
  late SettingsRepository settings;
  late ListeningViewModel listening;

  Future<void> pumpPanel(
    WidgetTester tester, {
    Locale locale = const Locale('en'),
  }) async {
    settings = ballSettingsRepository();
    listening = listeningViewModel(FakeMicrophoneService(), settings: settings);
    addTearDown(listening.dispose);
    await pumpApp(
      tester,
      const Scaffold(body: SettingsPanel()),
      listening: listening,
      settings: settings,
      size: const Size(400, 3000),
      locale: locale,
    );
    await tester.pumpAndSettle();
  }

  Finder header(String text) => find.descendant(
    of: find.byType(SettingsPanel),
    matching: find.text(text),
  );

  testWidgets('a Countdown section after Stars and before Animation, off', (
    tester,
  ) async {
    await pumpPanel(tester);
    final countdown = tester.getTopLeft(header('COUNTDOWN')).dy;
    expect(countdown, greaterThan(tester.getTopLeft(header('STARS')).dy));
    expect(countdown, lessThan(tester.getTopLeft(header('ANIMATION')).dy));
    final toggle = find.widgetWithText(SwitchListTile, 'Countdown');
    expect(tester.widget<SwitchListTile>(toggle).value, isFalse);
  });

  testWidgets('the switch saves; read as a labelled toggle', (tester) async {
    await pumpPanel(tester);
    final toggle = find.widgetWithText(SwitchListTile, 'Countdown');
    final semantics = tester.ensureSemantics();
    expect(
      tester.getSemantics(toggle),
      isSemantics(
        label: 'Countdown',
        hasToggledState: true,
        isToggled: false,
        hasEnabledState: true,
        isEnabled: true,
        isFocusable: true,
        hasTapAction: true,
        hasFocusAction: true,
      ),
    );
    await tester.tap(toggle);
    await tester.pumpAndSettle();
    expect(settings.saved.value.countdownEnabled, isTrue);
    expect(tester.widget<SwitchListTile>(toggle).value, isTrue);
    await tester.tap(toggle);
    await tester.pumpAndSettle();
    expect(settings.saved.value.countdownEnabled, isFalse);
    semantics.dispose();
  });

  testWidgets('Spanish: «Cuenta atrás»', (tester) async {
    await pumpPanel(tester, locale: const Locale('es'));
    expect(header('CUENTA ATRÁS'), findsOneWidget);
    expect(find.widgetWithText(SwitchListTile, 'Cuenta atrás'), findsOneWidget);
  });

  test('the default is off', () {
    expect(const AppSettings().countdownEnabled, isFalse);
  });
}
