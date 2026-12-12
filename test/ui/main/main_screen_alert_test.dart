import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/data/repositories/settings_repository.dart';
import 'package:noisyclass/domain/models/ball_theme_id.dart';
import 'package:noisyclass/domain/pet/pet_activity.dart';
import 'package:noisyclass/domain/pet/sky_mood.dart';
import 'package:noisyclass/ui/alert/view_models/alert_view_model.dart';
import 'package:noisyclass/ui/bunny/view_models/bunny_view_model.dart';
import 'package:noisyclass/ui/core/widgets/glass_surface.dart';
import 'package:noisyclass/ui/elephant/view_models/elephant_view_model.dart';
import 'package:noisyclass/ui/fox/view_models/fox_view_model.dart';
import 'package:noisyclass/ui/kitten/view_models/kitten_view_model.dart';
import 'package:noisyclass/ui/listening/view_models/listening_view_model.dart';
import 'package:noisyclass/ui/main/widgets/main_screen.dart';
import 'package:noisyclass/ui/main/widgets/meter_bar.dart';
import 'package:noisyclass/ui/panda/view_models/panda_view_model.dart';
import 'package:noisyclass/ui/pet/pet_models.dart';
import 'package:noisyclass/ui/pet/pets.dart';
import 'package:noisyclass/ui/pet/view_models/pet_view_model.dart';
import 'package:noisyclass/ui/pet/view_models/sheet_pet_view_model.dart';
import 'package:noisyclass/ui/pet/widgets/pet_view.dart';
import 'package:noisyclass/ui/playground/skins/ball_mood.dart';
import 'package:noisyclass/ui/playground/view_models/playground_view_model.dart';
import 'package:noisyclass/ui/playground/widgets/playground_view.dart';
import 'package:provider/provider.dart';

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
    bool disableAnimations = false,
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
      disableAnimations: disableAnimations,
    );
  }

  /// The view model of the pet of [id], as the main screen has it.
  PetViewModel<Object> petModel(WidgetTester tester, BallThemeId id) =>
      tester.element(find.byType(MainScreen)).read<PetModels>().of(id);

  /// The alert's sideways shake of [model]'s pet now; 0 without one.
  double shakeOf(PetViewModel<Object> model) => switch (model) {
    FoxViewModel(:final pose) => pose.shake,
    BunnyViewModel(:final pose) => pose.shake,
    ElephantViewModel(:final pose) => pose.shake,
    PandaViewModel(:final pose) => pose.shake,
    KittenViewModel(:final pose) => pose.shake,
    // Plan 010: nothing drawn until its sheet loads, and nothing shakes.
    SheetPetViewModel(:final pose) => pose?.shake ?? 0,
    _ => throw StateError('Unknown pet: $model'),
  };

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

  // Plan 006, HU-02: crossing the breakpoint mounts the pet's view again;
  // it must not come on screen again (happy in the middle of the noise).
  for (final pet in Pets.all) {
    final name = pet.id.name;
    for (final (from, to) in [(600.0, 1000.0), (1000.0, 600.0)]) {
      testWidgets('$name, from $from to $to px wide while noisy: still sad, '
          'under a sad sun; happy after a quiet second (plan 006 HU-02)', (
        tester,
      ) async {
        await settings.update(ballDefaults.copyWith(themeId: pet.id));
        await pumpMain(tester, size: Size(from, 800));
        await shout(tester);
        final model = petModel(tester, pet.id);
        expect(model.activity, PetActivity.sad);
        expect(model.sky.weight(SkyMood.sad), 1);
        tester.view.physicalSize = Size(to, 800);
        await noise(tester, 0.5);
        expect(find.byType(PetView), findsOneWidget);
        expect(model.activity, PetActivity.sad);
        expect(model.sky.weight(SkyMood.sad), 1);
        // The meter falls under the threshold in ~0.4 s; then 1 s more.
        await noise(tester, 2, loud: false);
        expect(model.activity, PetActivity.walking);
      });
    }

    testWidgets('$name with reduced motion, across the breakpoint and back '
        'while noisy: still sad (plan 006 HU-02)', (tester) async {
      await settings.update(ballDefaults.copyWith(themeId: pet.id));
      await pumpMain(
        tester,
        size: const Size(600, 800),
        disableAnimations: true,
      );
      await shout(tester);
      final model = petModel(tester, pet.id);
      expect(model.activity, PetActivity.sad);
      for (final width in [1000.0, 600.0]) {
        tester.view.physicalSize = Size(width, 800);
        await noise(tester, 0.5);
        expect(model.activity, PetActivity.sad, reason: 'at $width px');
        expect(shakeOf(model), 0, reason: 'no shake at $width px');
      }
    });

    testWidgets('from noisy balls to the $name: happy, it forgets the alert '
        'it never showed; sad with the next one (plan 006 HU-02)', (
      tester,
    ) async {
      await pumpMain(tester);
      await shout(tester);
      await showTheme(tester, pet.id);
      final model = petModel(tester, pet.id);
      expect(model.activity, PetActivity.walking);
      // The next alert comes after the 5 s pause: within 10 s of noise.
      for (var i = 0; i < 100 && alert().alertSerial < 2; i++) {
        await noise(tester, 0.1);
      }
      expect(alert().alertSerial, 2);
      expect(model.activity, PetActivity.sad);
    });

    final next = Pets.all[(Pets.all.indexOf(pet) + 1) % Pets.all.length];
    testWidgets('from a sad $name to the ${next.id.name}: the new one comes '
        'happy (plan 006 HU-02)', (tester) async {
      await settings.update(ballDefaults.copyWith(themeId: pet.id));
      await pumpMain(tester);
      await shout(tester);
      expect(petModel(tester, pet.id).activity, PetActivity.sad);
      await showTheme(tester, next.id);
      expect(petModel(tester, next.id).activity, PetActivity.walking);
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
