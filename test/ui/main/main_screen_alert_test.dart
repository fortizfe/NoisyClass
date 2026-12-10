import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/data/repositories/settings_repository.dart';
import 'package:noisyclass/domain/models/ball_theme_id.dart';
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
      settings: settings,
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

  /// Loud (or silent) samples every 0.1 s for [seconds], with frames.
  Future<void> noise(
    WidgetTester tester,
    double seconds, {
    bool loud = true,
  }) async {
    for (var i = 0; i < (seconds * 10).round(); i++) {
      clock.advance(0.1);
      microphone.emit(loud ? loudPcm(rms: 0.3) : silentPcm());
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> showTheme(WidgetTester tester, BallThemeId theme) async {
    await settings.update(settings.settings.copyWith(themeId: theme));
    await noise(tester, 1);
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

    testWidgets('at $size: the noise goes on, the message goes, the balls '
        'stay angry (plan 006)', (tester) async {
      await pumpMain(tester, size: size);
      await shout(tester);
      await noise(tester, 2.5);
      expect(find.text('Shhh!'), findsNothing);
      expect(find.text('Too noisy!'), findsNothing);
      expect(find.text('Quiet, please!'), findsNothing);
      expect(playground().mood.value, BallMood.angry);
      await noise(tester, 1.5, loud: false);
      expect(playground().mood.value, BallMood.calm);
    });

    testWidgets('at $size: from an upset fox to the balls, calm; angry with '
        'the next alert (plan 006)', (tester) async {
      await settings.update(ballDefaults.copyWith(themeId: BallThemeId.fox));
      await pumpMain(tester, size: size);
      await shout(tester);
      expect(find.byType(PlaygroundView), findsNothing);
      await showTheme(tester, BallThemeId.colorBalls);
      expect(find.byType(PlaygroundView), findsOneWidget);
      expect(playground().mood.value, BallMood.calm);
      // The next alert comes after the 5 s pause: within 10 s of noise.
      for (var i = 0; i < 100 && alert().alertSerial < 2; i++) {
        await noise(tester, 0.1);
      }
      expect(alert().alertSerial, 2);
      expect(playground().mood.value, BallMood.angry);
    });

    testWidgets('at $size: from angry Colors to Faces, still angry '
        '(plan 006)', (tester) async {
      await pumpMain(tester, size: size);
      await shout(tester);
      await showTheme(tester, BallThemeId.faces);
      expect(settings.settings.themeId, BallThemeId.faces);
      expect(playground().mood.value, BallMood.angry);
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

  for (final (from, to) in [(600.0, 1000.0), (1000.0, 600.0)]) {
    testWidgets('from $from to $to px wide while noisy: the balls stay '
        'angry (plan 006)', (tester) async {
      await pumpMain(tester, size: Size(from, 800));
      await shout(tester);
      expect(playground().mood.value, BallMood.angry);
      tester.view.physicalSize = Size(to, 800);
      await noise(tester, 0.5);
      expect(find.byType(PlaygroundView), findsOneWidget);
      expect(playground().mood.value, BallMood.angry);
    });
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
