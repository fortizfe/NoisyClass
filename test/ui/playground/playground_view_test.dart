import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/data/repositories/settings_repository.dart';
import 'package:noisyclass/domain/models/app_settings.dart';
import 'package:noisyclass/domain/models/ball_theme_id.dart';
import 'package:noisyclass/ui/core/widgets/glass_surface.dart';
import 'package:noisyclass/ui/listening/view_models/listening_view_model.dart';
import 'package:noisyclass/ui/main/widgets/main_controls.dart';
import 'package:noisyclass/ui/main/widgets/main_screen.dart';
import 'package:noisyclass/ui/main/widgets/meter_bar.dart';
import 'package:noisyclass/ui/main/widgets/mic_toggle_button.dart';
import 'package:noisyclass/ui/playground/skins/ball_mood.dart';
import 'package:noisyclass/ui/playground/skins/ball_skin.dart';
import 'package:noisyclass/ui/playground/skins/ball_skins.dart';
import 'package:noisyclass/ui/playground/skins/color_ball_skin.dart';
import 'package:noisyclass/ui/playground/skins/face_ball_skin.dart';
import 'package:noisyclass/ui/playground/view_models/playground_view_model.dart';
import 'package:noisyclass/ui/playground/widgets/playground_painter.dart';
import 'package:noisyclass/ui/playground/widgets/playground_view.dart';

import '../../fakes/fake_microphone_service.dart';
import '../../fakes/pcm.dart';
import '../../helpers/ball_settings.dart';
import '../../helpers/pump_app.dart';

void main() {
  late FakeMicrophoneService microphone;
  late SettingsRepository settings;
  ListeningViewModel? listeningCreated;
  PlaygroundViewModel? playgroundCreated;

  // Created inside the test body: their streams live in its fake-async zone.
  ListeningViewModel listening() =>
      listeningCreated ??= listeningViewModel(microphone);
  PlaygroundViewModel playground() => playgroundCreated ??= playgroundViewModel(
    listening(),
    settings: settings,
  );

  setUp(() {
    microphone = FakeMicrophoneService();
    settings = ballSettingsRepository();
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

  FadeTransition fade(WidgetTester tester) => tester.widget(
    find.descendant(
      of: find.byType(PlaygroundView),
      matching: find.byType(FadeTransition),
    ),
  );
  PlaygroundPainter painter(WidgetTester tester) =>
      tester
              .widget<CustomPaint>(
                find.descendant(
                  of: find.byType(PlaygroundView),
                  matching: find.byType(CustomPaint),
                ),
              )
              .painter!
          as PlaygroundPainter;

  /// What the alert says after 1 s under the threshold (plan 006).
  void calmDown() => playground().updateMood(
    1,
    over: false,
    alertEnabled: true,
    listening: true,
  );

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

      // At rest and still angry (plan 006: no frames while angry); back to
      // calm once the alert says the noise is over.
      await tester.pumpAndSettle();
      expect(playground().mood.value, BallMood.angry);
      expect(tester.binding.hasScheduledFrame, isFalse);
      calmDown();
      await tester.pump();
      expect(painter(tester).mood.value, BallMood.calm);
      expect(tester.binding.hasScheduledFrame, isFalse);
    });

    testWidgets('asleep and angry: calming down paints once, the ticker '
        'stays stopped (plan 006)', (tester) async {
      await pumpMain(tester);
      playground().react();
      await tester.pumpAndSettle();
      expect(playground().isAwake, isFalse);
      expect(playground().mood.value, BallMood.angry);
      expect(tester.binding.hasScheduledFrame, isFalse);
      final frames = playground().frame.value;
      final render = tester.renderObject<RenderCustomPaint>(
        find.descendant(
          of: find.byType(PlaygroundView),
          matching: find.byType(CustomPaint),
        ),
      );

      calmDown();
      expect(tester.binding.hasScheduledFrame, isTrue);
      expect(render.debugNeedsPaint, isTrue);
      await tester.pump();
      expect(render.debugNeedsPaint, isFalse);
      expect(painter(tester).mood.value, BallMood.calm);
      expect(playground().frame.value, frames);
      expect(playground().isAwake, isFalse);
      expect(tester.binding.hasScheduledFrame, isFalse);
    });

    testWidgets('angry balls come on screen calm (show(), plan 006)', (
      tester,
    ) async {
      playground().react();
      expect(playground().mood.value, BallMood.angry);
      await pumpMain(tester);
      expect(playground().mood.value, BallMood.calm);
      expect(playground().shake.value, 0);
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

  group('theme change (HU-08)', () {
    for (final reduced in [false, true]) {
      testWidgets('a short fade of the balls only, without flashes '
          '(reduced motion: $reduced)', (tester) async {
        await pumpMain(tester, disableAnimations: reduced);
        await tester.pumpAndSettle();
        expect(fade(tester).opacity.value, 1);
        expect(painter(tester).atlas.skin, isA<ColorBallSkin>());

        await settings.update(const AppSettings(themeId: BallThemeId.faces));
        final frames = <({double opacity, BallSkin skin})>[];
        for (var i = 0; i < 25; i++) {
          await tester.pump(const Duration(milliseconds: 16));
          frames.add((
            opacity: fade(tester).opacity.value,
            skin: painter(tester).atlas.skin,
          ));
        }

        // Out with the old theme, swapped while invisible, in with the new.
        final swap = frames.indexWhere((f) => f.skin is FaceBallSkin);
        expect(swap, greaterThan(3));
        expect(frames[swap].opacity, lessThan(0.05));
        expect(
          frames.take(swap).map((f) => f.skin),
          everyElement(isA<ColorBallSkin>()),
        );
        expect(frames[swap - 4].opacity, inExclusiveRange(0, 1));
        // Gradual, never a jump (no flash), and over in ~250 ms.
        for (var i = 1; i < frames.length; i++) {
          expect(
            (frames[i].opacity - frames[i - 1].opacity).abs(),
            lessThanOrEqualTo(0.3),
            reason: 'frame $i',
          );
        }
        final done = frames.indexWhere(
          (f) => f.skin is FaceBallSkin && f.opacity == 1,
        );
        expect(done, isNot(-1));
        expect((done + 1) * 16, lessThanOrEqualTo(250 + 3 * 16));
        expect(painter(tester).rolls, isTrue);
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('starting with a saved theme: no fade', (tester) async {
      await settings.update(const AppSettings(themeId: BallThemeId.eyes));
      await pumpMain(tester);
      expect(fade(tester).opacity.value, 1);
      expect(painter(tester).atlas.skin.id, BallThemeId.eyes);
    });

    testWidgets('changing back half way fades the old theme back in', (
      tester,
    ) async {
      await pumpMain(tester);
      await tester.pumpAndSettle();
      await settings.update(const AppSettings(themeId: BallThemeId.numbers));
      await tester.pump(const Duration(milliseconds: 16));
      await tester.pump(const Duration(milliseconds: 48));
      await settings.update(const AppSettings());
      await tester.pumpAndSettle();
      expect(fade(tester).opacity.value, 1);
      expect(painter(tester).atlas.skin, isA<ColorBallSkin>());
    });
  });

  group('every theme behaves as in HU-02 and HU-03', () {
    for (final skin in BallSkins.all) {
      for (final brightness in Brightness.values) {
        testWidgets('${skin.id.name}, ${brightness.name}: jumps with noise, '
            'angry and shaking on an alert', (tester) async {
          await settings.update(AppSettings(themeId: skin.id));
          await pumpMain(tester, brightness: brightness, devicePixelRatio: 3);
          await tester.pumpAndSettle();
          final world = playground().world;
          final floor = List.generate(world.count, (i) => world.y[i]);

          await makeNoise(tester, frames: 10);
          var rose = 0;
          for (var i = 0; i < world.count; i++) {
            if (world.y[i] < floor[i] - 5) rose++;
          }
          expect(rose, greaterThan(0));

          playground().react();
          await tester.pump(const Duration(milliseconds: 16));
          await tester.pump(const Duration(milliseconds: 16));
          expect(playground().mood.value, BallMood.angry);
          expect(playground().shake.value, isNot(0));
          expect(painter(tester).atlas.skin, same(skin));
          expect(painter(tester).rolls, skin.profile.rolls);
          // Still angry once the message (2 s) is gone; calm again when
          // the alert says the noise is over (plan 006).
          for (var i = 0; i < 130; i++) {
            await tester.pump(const Duration(milliseconds: 16));
          }
          expect(playground().mood.value, BallMood.angry);
          calmDown();
          await tester.pump();
          expect(painter(tester).mood.value, BallMood.calm);
          expect(tester.takeException(), isNull);
        });
      }

      testWidgets('${skin.id.name}, reduced motion: angry look, no shake', (
        tester,
      ) async {
        await settings.update(AppSettings(themeId: skin.id));
        await pumpMain(tester, disableAnimations: true);
        playground().react();
        for (var i = 0; i < 20; i++) {
          await tester.pump(const Duration(milliseconds: 16));
          expect(playground().shake.value, 0);
        }
        expect(playground().mood.value, BallMood.angry);
        expect(playground().world.reducedMotion, isTrue);
      });
    }
  });
}
