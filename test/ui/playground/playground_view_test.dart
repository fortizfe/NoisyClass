import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/ui/core/widgets/glass_surface.dart';
import 'package:noisyclass/ui/listening/view_models/listening_view_model.dart';
import 'package:noisyclass/ui/main/widgets/main_controls.dart';
import 'package:noisyclass/ui/main/widgets/main_screen.dart';
import 'package:noisyclass/ui/main/widgets/meter_bar.dart';
import 'package:noisyclass/ui/main/widgets/mic_toggle_button.dart';
import 'package:noisyclass/ui/playground/skins/ball_mood.dart';
import 'package:noisyclass/ui/playground/view_models/playground_view_model.dart';
import 'package:noisyclass/ui/playground/widgets/playground_view.dart';

import '../../fakes/fake_microphone_service.dart';
import '../../fakes/pcm.dart';
import '../../helpers/pump_app.dart';

void main() {
  late FakeMicrophoneService microphone;
  ListeningViewModel? listeningCreated;
  PlaygroundViewModel? playgroundCreated;

  // Created inside the test body: their streams live in its fake-async zone.
  ListeningViewModel listening() =>
      listeningCreated ??= listeningViewModel(microphone);
  PlaygroundViewModel playground() =>
      playgroundCreated ??= playgroundViewModel(listening());

  setUp(() {
    microphone = FakeMicrophoneService();
    listeningCreated = null;
    playgroundCreated = null;
  });

  tearDown(() {
    playgroundCreated?.dispose();
    listeningCreated?.dispose();
  });

  Future<void> pumpMain(
    WidgetTester tester, {
    Size size = compactSize,
    double devicePixelRatio = 1,
    Brightness brightness = Brightness.light,
    bool disableAnimations = false,
    Locale locale = const Locale('en'),
  }) async {
    await listening().start();
    await pumpApp(
      tester,
      const MainScreen(),
      listening: listening(),
      playground: playground(),
      size: size,
      devicePixelRatio: devicePixelRatio,
      brightness: brightness,
      disableAnimations: disableAnimations,
      locale: locale,
    );
  }

  /// Loud sound for [frames] frames of 1/60 s.
  Future<void> makeNoise(WidgetTester tester, {int frames = 30}) async {
    microphone.emit(loudPcm(rms: 0.3));
    for (var i = 0; i < frames; i++) {
      await tester.pump(const Duration(milliseconds: 16));
    }
  }

  Rect playArea(WidgetTester tester) =>
      tester.getRect(find.byType(PlaygroundView));

  group('screen readers', () {
    testWidgets('the play area is one decorative node, balls are not read', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pumpMain(tester);
      await makeNoise(tester);

      const label =
          'Decorative animation: balls bouncing with the noise. '
          'The level is on the meter.';
      expect(find.bySemanticsLabel(label), findsOneWidget);
      final node = tester.getSemantics(find.bySemanticsLabel(label));
      expect(node.childrenCount, 0);
      expect(node.flagsCollection.isLiveRegion, isFalse);
      handle.dispose();
    });

    testWidgets('in Spanish', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpMain(tester, locale: const Locale('es'));
      expect(
        find.bySemanticsLabel(
          'Animación decorativa: bolas que saltan con el ruido. '
          'El nivel se lee en el medidor.',
        ),
        findsOneWidget,
      );
      handle.dispose();
    });
  });

  group('layout', () {
    for (final size in [compactSize, expandedSize]) {
      testWidgets('at $size the balls stay clear of the meter and controls', (
        tester,
      ) async {
        await pumpMain(tester, size: size);
        await tester.pump();

        final area = playArea(tester);
        final strip = tester.getRect(
          find.ancestor(
            of: find.byType(MeterBar),
            matching: find.byType(GlassSurface),
          ),
        );
        final controls = tester.getRect(
          size == compactSize
              ? find.byType(MainControls)
              : find.byType(MicToggleButton),
        );
        expect(area.overlaps(strip), isFalse);
        expect(area.overlaps(controls), isFalse);
        // The play area fills what is left of the screen.
        expect(area.height, greaterThan(size.height * 0.5));
        expect(area.width, size.width);

        // The world is exactly the play area.
        expect(playground().world.width, area.width);
        expect(playground().world.height, area.height);
        expect(playground().world.count, greaterThanOrEqualTo(25));
      });
    }

    testWidgets('after a window resize the balls are inside the new area', (
      tester,
    ) async {
      await pumpMain(tester, size: expandedSize);
      await makeNoise(tester);
      tester.view.physicalSize = compactSize;
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 16));

      final world = playground().world;
      final area = playArea(tester);
      expect(world.width, area.width);
      expect(world.height, area.height);
      for (var i = 0; i < world.count; i++) {
        expect(world.x[i], inInclusiveRange(0, area.width));
        expect(world.y[i], inInclusiveRange(0, area.height));
      }
    });
  });

  group('animation', () {
    testWidgets('silence: the balls settle and no more frames are drawn', (
      tester,
    ) async {
      await pumpMain(tester);
      await tester.pumpAndSettle();
      expect(playground().isAwake, isFalse);
      expect(tester.binding.hasScheduledFrame, isFalse);
    });

    testWidgets('noise wakes the animation up and the balls jump', (
      tester,
    ) async {
      await pumpMain(tester);
      await tester.pumpAndSettle();
      final world = playground().world;
      final floor = List.generate(world.count, (i) => world.y[i]);

      await makeNoise(tester, frames: 10);
      expect(tester.binding.hasScheduledFrame, isTrue);
      var rose = 0;
      for (var i = 0; i < world.count; i++) {
        if (world.y[i] < floor[i] - 5) rose++;
      }
      expect(rose, greaterThan(0));
    });

    testWidgets('microphone off: the balls rest and the ticker stops', (
      tester,
    ) async {
      await pumpMain(tester);
      await makeNoise(tester);
      await listening().toggleMicrophone();
      await tester.pumpAndSettle();
      expect(playground().isAwake, isFalse);
      expect(tester.binding.hasScheduledFrame, isFalse);
    });

    testWidgets('reduced motion: in silence the ticker stops too', (
      tester,
    ) async {
      await pumpMain(tester, disableAnimations: true);
      await tester.pumpAndSettle();
      expect(playground().isAwake, isFalse);
      expect(tester.binding.hasScheduledFrame, isFalse);
    });

    testWidgets('reduced motion from the system reaches the balls', (
      tester,
    ) async {
      await pumpMain(tester, disableAnimations: true);
      expect(playground().world.reducedMotion, isTrue);
    });
  });

  group('alert reaction (HU-03)', () {
    testWidgets('wakes the resting balls and paints them angry and shaking', (
      tester,
    ) async {
      await pumpMain(tester);
      await tester.pumpAndSettle();
      expect(tester.binding.hasScheduledFrame, isFalse);

      playground().react();
      await tester.pump();
      expect(tester.binding.hasScheduledFrame, isTrue);
      await tester.pump(const Duration(milliseconds: 16));
      await tester.pump(const Duration(milliseconds: 16));
      expect(playground().mood.value, BallMood.angry);
      expect(playground().shake.value, isNot(0));
      expect(tester.takeException(), isNull);

      // Back to calm and at rest once the message is gone.
      await tester.pumpAndSettle();
      expect(playground().mood.value, BallMood.calm);
      expect(tester.binding.hasScheduledFrame, isFalse);
    });

    testWidgets('reduced motion from the system: angry look, no shake', (
      tester,
    ) async {
      await pumpMain(tester, disableAnimations: true);
      playground().react();
      for (var i = 0; i < 20; i++) {
        await tester.pump(const Duration(milliseconds: 16));
        expect(playground().shake.value, 0);
      }
      expect(playground().mood.value, BallMood.angry);
    });
  });

  group('painting', () {
    for (final brightness in Brightness.values) {
      for (final ratio in [1.0, 3.0]) {
        testWidgets('paints in ${brightness.name} at ×$ratio', (tester) async {
          await pumpMain(
            tester,
            brightness: brightness,
            devicePixelRatio: ratio,
          );
          await makeNoise(tester);
          expect(tester.takeException(), isNull);
          expect(find.byType(PlaygroundView), findsOneWidget);
        });
      }
    }
  });
}
