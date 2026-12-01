import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:noisyclass/app/app.dart';
import 'package:noisyclass/data/repositories/settings_repository.dart';
import 'package:noisyclass/l10n/app_localizations.dart';
import 'package:noisyclass/ui/start/widgets/start_screen.dart';
import 'package:wakelock_plus/wakelock_plus.dart';
import 'package:window_manager/window_manager.dart';

import '../test/fakes/fake_alert_sound_player.dart';
import '../test/fakes/fake_microphone_service.dart';
import '../test/fakes/fake_tilt_service.dart';

/// HU-10 with the real plugins: the app window goes full screen and back
/// (window_manager) and the screen stays on only while listening
/// (wakelock_plus). macOS only: the Linux runner of the CI has no window
/// manager to go full screen, and Windows is checked by its build.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  /// Waits (real time) until [done], pumping frames: the macOS full-screen
  /// animation takes about a second.
  Future<void> waitFor(WidgetTester tester, bool Function() done) async {
    for (var i = 0; i < 100 && !done(); i++) {
      await tester.pump(const Duration(milliseconds: 100));
      await Future<void>.delayed(const Duration(milliseconds: 100));
    }
    expect(done(), isTrue);
  }

  testWidgets('full screen in and out; screen on only while listening', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    final window = WindowManager.instance.getCurrent()!;
    await tester.pumpWidget(
      App(
        sounds: FakeAlertSoundPlayer(),
        microphone: FakeMicrophoneService(),
        settings: SettingsRepository(),
        tilt: FakeTiltService(),
      ),
    );
    await tester.pumpAndSettle();
    final l10n = AppLocalizations.of(tester.element(find.byType(StartScreen)));
    expect(await WakelockPlus.enabled, isFalse);

    await tester.tap(find.text(l10n.startButton));
    await tester.pump();
    await waitFor(tester, () => find.byType(StartScreen).evaluate().isEmpty);
    expect(await WakelockPlus.enabled, isTrue);

    // The button.
    await tester.tap(find.bySemanticsLabel(l10n.classroomFullscreen));
    await waitFor(tester, () => window.isFullScreen);
    await waitFor(
      tester,
      () => find
          .bySemanticsLabel(l10n.classroomExitFullscreen)
          .evaluate()
          .isNotEmpty,
    );

    // Esc leaves. (Simulated key: the full-screen transition must be over.)
    await Future<void>.delayed(const Duration(seconds: 1));
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await waitFor(tester, () => !window.isFullScreen);

    // Outside the app (green button / View menu): the button follows.
    await Future<void>.delayed(const Duration(seconds: 1));
    window.isFullScreen = true;
    await waitFor(
      tester,
      () => find
          .bySemanticsLabel(l10n.classroomExitFullscreen)
          .evaluate()
          .isNotEmpty,
    );
    await Future<void>.delayed(const Duration(seconds: 1));
    await tester.tap(find.bySemanticsLabel(l10n.classroomExitFullscreen));
    await waitFor(tester, () => !window.isFullScreen);

    // Microphone off: the screen may turn off again.
    await tester.tap(find.bySemanticsLabel(l10n.micTurnOff));
    await tester.pump();
    await Future<void>.delayed(const Duration(milliseconds: 300));
    expect(await WakelockPlus.enabled, isFalse);
    semantics.dispose();
  }, skip: !Platform.isMacOS);
}
