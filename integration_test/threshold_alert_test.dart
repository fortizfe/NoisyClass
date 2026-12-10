import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/app/app.dart';
import 'package:noisyclass/l10n/app_localizations.dart';
import 'package:noisyclass/ui/main/widgets/main_screen.dart';
import 'package:noisyclass/ui/playground/skins/ball_mood.dart';
import 'package:noisyclass/ui/playground/view_models/playground_view_model.dart';
import 'package:noisyclass/ui/start/widgets/start_screen.dart';
import 'package:provider/provider.dart';

import '../test/fakes/fake_alert_sound_player.dart';
import '../test/fakes/fake_microphone_service.dart';
import '../test/fakes/fake_tilt_service.dart';
import '../test/fakes/pcm.dart';
import '../test/helpers/ball_settings.dart';

/// HU-03 end to end, in real time: noise over the threshold for 2 s fires
/// the alert (message + angry balls). The message goes away by itself after
/// 2 s, but the balls stay angry while the noise goes on and calm down after
/// 1 s under the threshold (plan 006, HU-01). Noise under a raised threshold
/// fires nothing.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('loud for 2 s → alert; under a raised threshold → none', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    final microphone = FakeMicrophoneService();
    final settings = ballSettingsRepository();
    await tester.pumpWidget(
      App(
        tilt: FakeTiltService(),
        sounds: FakeAlertSoundPlayer(),
        microphone: microphone,
        settings: settings,
      ),
    );
    await tester.pumpAndSettle();

    final l10n = AppLocalizations.of(tester.element(find.byType(StartScreen)));
    await tester.tap(find.text(l10n.startButton));
    await tester.pumpAndSettle();
    expect(find.byType(MainScreen), findsOneWidget);

    // The threshold control is on the meter, at 60.
    final slider = find.byType(Slider);
    expect(tester.widget<Slider>(slider).value, 60);
    expect(find.text(l10n.thresholdLabel(60)), findsOneWidget);

    final messages = {
      l10n.alertMessageShh,
      l10n.alertMessageTooNoisy,
      l10n.alertMessageQuiet,
    };
    Finder message() => find.byWidgetPredicate(
      (widget) => widget is Text && messages.contains(widget.data),
    );

    // Level ≈ 80 for up to 3.5 s of real time, a chunk every 100 ms.
    Future<bool> loud(Duration upTo) async {
      final stopwatch = Stopwatch()..start();
      while (stopwatch.elapsed < upTo) {
        microphone.emit(loudPcm());
        await tester.pump(const Duration(milliseconds: 100));
        if (message().evaluate().isNotEmpty) return true;
      }
      return false;
    }

    expect(await loud(const Duration(milliseconds: 3500)), isTrue);
    final playground = Provider.of<PlaygroundViewModel>(
      tester.element(find.byType(MainScreen)),
      listen: false,
    );
    expect(playground.mood.value, BallMood.angry);
    expect(find.text(l10n.thresholdAbove), findsOneWidget);

    // Plan 006: 2.5 s more of noise (under the 5 s pause, so no second
    // alert). The message has left by itself; the balls are still angry.
    final noisy = Stopwatch()..start();
    while (noisy.elapsed < const Duration(milliseconds: 2500)) {
      microphone.emit(loudPcm());
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(message(), findsNothing);
    expect(playground.mood.value, BallMood.angry);

    // Quiet for 3 s (≥ 1 s under the threshold): calm again.
    for (var i = 0; i < 30; i++) {
      microphone.emit(silentPcm());
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(message(), findsNothing);
    expect(playground.mood.value, BallMood.calm);

    // Raise the threshold to 90 the way a screen reader does (thirty
    // "increase" actions on the slider).
    final sliderNode = find.semantics.byPredicate(
      (node) => node.flagsCollection.isSlider,
    );
    for (var i = 0; i < 30; i++) {
      tester.semantics.increase(sliderNode);
      await tester.pump();
    }
    expect(settings.settings.threshold, 90);

    // Level ≈ 80 stays under 90: no alert, after the 5 s pause too.
    await tester.pump(const Duration(seconds: 3));
    expect(await loud(const Duration(seconds: 3)), isFalse);
    semantics.dispose();
  });
}
