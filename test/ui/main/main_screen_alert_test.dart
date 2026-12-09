import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/data/repositories/settings_repository.dart';
import 'package:noisyclass/ui/alert/view_models/alert_view_model.dart';
import 'package:noisyclass/ui/core/widgets/glass_surface.dart';
import 'package:noisyclass/ui/listening/view_models/listening_view_model.dart';
import 'package:noisyclass/ui/main/widgets/main_screen.dart';
import 'package:noisyclass/ui/main/widgets/meter_bar.dart';
import 'package:noisyclass/ui/playground/skins/ball_mood.dart';
import 'package:noisyclass/ui/playground/view_models/playground_view_model.dart';
import 'package:noisyclass/ui/playground/widgets/playground_view.dart';

import '../../fakes/fake_clock.dart';
import '../../fakes/fake_microphone_service.dart';
import '../../fakes/pcm.dart';
import '../../helpers/ball_settings.dart';
import '../../helpers/pump_app.dart';

/// The alert on the real main screen (HU-03).
void main() {
  late FakeMicrophoneService microphone;
  late FakeClock clock;
  late SettingsRepository settings;
  ListeningViewModel? listeningCreated;
  PlaygroundViewModel? playgroundCreated;
  AlertViewModel? alertCreated;

  ListeningViewModel listening() =>
      listeningCreated ??= listeningViewModel(microphone);
  PlaygroundViewModel playground() => playgroundCreated ??= playgroundViewModel(
    listening(),
    settings: settings,
  );
  AlertViewModel alert() => alertCreated ??= alertViewModel(
    listening(),
    playground(),
    settings,
    clock: clock.call,
  );

  setUp(() {
    microphone = FakeMicrophoneService();
    clock = FakeClock();
    settings = ballSettingsRepository();
    listeningCreated = null;
    playgroundCreated = null;
    alertCreated = null;
  });

  tearDown(() {
    alertCreated?.dispose();
    playgroundCreated?.dispose();
    listeningCreated?.dispose();
  });

  Future<void> pumpMain(
    WidgetTester tester, {
    Size size = compactSize,
    Brightness brightness = Brightness.light,
    double textScale = 1,
  }) async {
    await listening().start();
    await pumpApp(
      tester,
      const MainScreen(),
      listening: listening(),
      playground: playground(),
      alert: alert(),
      size: size,
      brightness: brightness,
      textScale: textScale,
    );
  }

  /// Loud for 2 s (fake clock): the alert fires and settles on screen.
  Future<void> shout(WidgetTester tester) async {
    while (alert().alertSerial == 0) {
      clock.advance(0.1);
      microphone.emit(loudPcm(rms: 0.3));
      await tester.pump(const Duration(milliseconds: 16));
    }
    for (var i = 0; i < 40; i++) {
      await tester.pump(const Duration(milliseconds: 16));
    }
  }

  Finder message() => find.text('Shhh!').evaluate().isNotEmpty
      ? find.text('Shhh!')
      : find.text('Too noisy!').evaluate().isNotEmpty
      ? find.text('Too noisy!')
      : find.text('Quiet, please!');

  for (final size in [compactSize, expandedSize]) {
    testWidgets('at $size: in the middle of the play area, not on the meter', (
      tester,
    ) async {
      await pumpMain(tester, size: size);
      await shout(tester);
      expect(message(), findsOneWidget);
      expect(playground().mood.value, BallMood.angry);

      final area = tester.getRect(find.byType(PlaygroundView));
      final capsule = tester.getRect(
        find.ancestor(of: message(), matching: find.byType(GlassSurface)),
      );
      final strip = tester.getRect(
        find
            .ancestor(
              of: find.byType(MeterBar),
              matching: find.byType(GlassSurface),
            )
            .last,
      );
      expect(area.contains(capsule.topLeft), isTrue);
      expect(area.contains(capsule.bottomRight), isTrue);
      expect(capsule.overlaps(strip), isFalse);
      expect(capsule.center.dx, closeTo(area.center.dx, 1));
      expect(capsule.width, lessThanOrEqualTo(area.width * 0.9 + 0.5));
    });

    for (final brightness in Brightness.values) {
      testWidgets('a11y guidelines with the alert on screen, $size, '
          '${brightness.name}', (tester) async {
        final handle = tester.ensureSemantics();
        await pumpMain(tester, size: size, brightness: brightness);
        await shout(tester);
        await expectAccessibilityGuidelines(tester);
        handle.dispose();
      });
    }
  }

  testWidgets('text at 200 %: nothing overflows with the alert shown', (
    tester,
  ) async {
    await pumpMain(tester, textScale: 2);
    await shout(tester);
    expect(tester.takeException(), isNull);
    expect(message(), findsOneWidget);
  });
}
