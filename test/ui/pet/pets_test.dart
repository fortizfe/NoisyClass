import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/data/repositories/settings_repository.dart';
import 'package:noisyclass/domain/models/app_settings.dart';
import 'package:noisyclass/domain/models/ball_theme_id.dart';
import 'package:noisyclass/domain/pet/pet_activity.dart';
import 'package:noisyclass/domain/pet/sky_mood.dart';
import 'package:noisyclass/l10n/app_localizations.dart';
import 'package:noisyclass/l10n/app_localizations_en.dart';
import 'package:noisyclass/l10n/app_localizations_es.dart';
import 'package:noisyclass/ui/alert/view_models/alert_view_model.dart';
import 'package:noisyclass/ui/core/theme/motion_tokens.dart';
import 'package:noisyclass/ui/listening/view_models/listening_view_model.dart';
import 'package:noisyclass/ui/main/widgets/main_screen.dart';
import 'package:noisyclass/ui/pet/pet_models.dart';
import 'package:noisyclass/ui/pet/pets.dart';
import 'package:noisyclass/ui/pet/view_models/pet_view_model.dart';
import 'package:noisyclass/ui/pet/view_models/sheet_pet_view_model.dart';
import 'package:noisyclass/ui/pet/widgets/pet_view.dart';
import 'package:noisyclass/ui/playground/view_models/playground_view_model.dart';
import 'package:noisyclass/ui/playground/widgets/playground_view.dart';

import '../../fakes/fake_clock.dart';
import '../../fakes/fake_microphone_service.dart';
import '../../fakes/pcm.dart';
import '../../helpers/pump_app.dart';

/// The registry of pets (plan 004, HU-02) and what every pet in it shares,
/// checked for each: a new pet in the registry gets these tests for free.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('the registry has every pet theme, in the order of BallThemeId', () {
    expect(
      [for (final pet in Pets.all) pet.id],
      [
        for (final id in BallThemeId.values)
          if (id.isPet) id,
      ],
    );
    for (final pet in Pets.all) {
      expect(Pets.of(pet.id), same(pet));
    }
  });

  test('the fox is the first pet, and still the default theme', () {
    expect(Pets.all.first.id, BallThemeId.fox);
    expect(const AppSettings().themeId, BallThemeId.fox);
  });

  group('PetModels', () {
    test('makes each pet once, the first time it is asked for, and disposes '
        'them all', () {
      final made = <BallThemeId>[];
      final disposed = <BallThemeId>[];
      final models = PetModels(
        create: (pet) {
          made.add(pet.id);
          return _SpyModel(pet.id, disposed);
        },
      );
      expect(made, isEmpty);
      final first = models.of(Pets.all.last.id);
      expect(models.of(Pets.all.last.id), same(first));
      expect(made, [Pets.all.last.id]);
      models.dispose();
      expect(disposed, [Pets.all.last.id]);
    });
  });

  for (final pet in Pets.all) {
    group('${pet.id.name} (shared rules)', () {
      test('a name in English and in Spanish, unlike the other pets', () {
        final en = AppLocalizationsEn();
        final es = AppLocalizationsEs();
        for (final l10n in <AppLocalizations>[en, es]) {
          final names = {for (final p in Pets.all) p.label(l10n)};
          expect(names, hasLength(Pets.all.length));
          expect(pet.label(l10n), isNotEmpty);
        }
      });

      test('its preview paints by day and by night, and repaints only for '
          'another night', () {
        for (final night in [0.0, 1.0]) {
          final recorder = ui.PictureRecorder();
          pet
              .preview(night: night)
              .paint(Canvas(recorder), const Size(160, 72));
          recorder.endRecording().dispose();
        }
        expect(
          pet.preview(night: 0).shouldRepaint(pet.preview(night: 0)),
          isFalse,
        );
        expect(
          pet.preview(night: 0).shouldRepaint(pet.preview(night: 1)),
          isTrue,
        );
      });

      group('its view model', () {
        late FakeMicrophoneService microphone;
        late FakeClock clock;
        late SettingsRepository settings;
        late ListeningViewModel listening;
        late PlaygroundViewModel playground;
        late AlertViewModel alert;
        late PetViewModel<Object> model;

        setUp(() async {
          microphone = FakeMicrophoneService();
          clock = FakeClock();
          settings = SettingsRepository(
            initial: AppSettings(
              themeId: pet.id,
              sustainSeconds: 0.5,
              cooldownSeconds: 0,
            ),
          );
          listening = listeningViewModel(microphone, settings: settings);
          playground = playgroundViewModel(listening, settings: settings);
          alert = alertViewModel(
            listening,
            playground,
            settings,
            clock: clock.call,
          );
          model = petViewModel(pet, listening, alert, settings)
            ..resize(800, 600);
          // A pet drawn from its sheet learns its tricks with it (plan 010).
          if (model case final SheetPetViewModel sheetPet) {
            await sheetPet.sheet.load();
          }
          await listening.start();
        });

        tearDown(() {
          model.dispose();
          alert.dispose();
          playground.dispose();
          listening.dispose();
        });

        Future<void> run(double seconds, {bool loud = false}) async {
          for (var i = 0; i < (seconds / 0.1).round(); i++) {
            clock.advance(0.1);
            microphone.emit(loud ? loudPcm(rms: 0.3) : silentPcm());
            await pumpEventQueue();
            model.advance(0.1);
          }
        }

        test('happy and walking; a tap on it does a trick, elsewhere '
            'nothing', () async {
          expect(model.activity, PetActivity.walking);
          await run(0.5);
          expect(model.tap(const Offset(1, 1)), isFalse);
          expect(model.tap(model.petRect.center), isTrue);
          expect(model.activity, PetActivity.trick);
        });

        test('its feet on the floor, inside the area, at every size', () async {
          for (final size in [AppSettings.minPetSize, AppSettings.maxPetSize]) {
            await settings.update(settings.settings.copyWith(petSize: size));
            for (final (w, h) in [(390.0, 500.0), (1280.0, 560.0)]) {
              model.resize(w, h);
              await run(1);
              final rect = model.petRect;
              expect(rect.bottom, closeTo(h, 0.01));
              expect(rect.left, greaterThanOrEqualTo(-0.01));
              expect(rect.right, lessThanOrEqualTo(w + 0.01));
            }
          }
        });

        test('sad with an alert, happy again after a quiet second; never '
            'sad with the alert off', () async {
          await run(1.5, loud: true);
          expect(model.activity, PetActivity.sad);
          expect(model.tap(model.petRect.center), isFalse);
          await run(2);
          expect(model.activity, PetActivity.walking);
          await settings.update(
            settings.settings.copyWith(alertEnabled: false),
          );
          await run(3, loud: true);
          expect(model.activity, PetActivity.walking);
        });

        test('asleep with the microphone off; a tap does nothing; awake '
            'again with it on', () async {
          await listening.toggleMicrophone();
          for (var i = 0; i < 10; i++) {
            model.advance(0.1);
          }
          expect(model.activity, PetActivity.sleeping);
          expect(model.tap(model.petRect.center), isFalse);
          await listening.toggleMicrophone();
          await run(0.3);
          expect(model.activity, PetActivity.walking);
        });

        /// On screen and sad since the alert's first frame: the sun only
        /// started to look sad (its face takes 0.4 s).
        Future<void> saddenOnScreen() async {
          model.show();
          for (var i = 0; i < 20 && model.activity != PetActivity.sad; i++) {
            await run(0.1, loud: true);
          }
          expect(model.activity, PetActivity.sad);
          expect(model.sky.weight(SkyMood.sad), inExclusiveRange(0, 1));
        }

        Map<SkyMood, double> skyWeights() => {
          for (final mood in SkyMood.values) mood: model.sky.weight(mood),
        };

        test('sad, a second view comes (the layout crossed the breakpoint): '
            'still sad, the sky where it was (plan 006 HU-02)', () async {
          await saddenOnScreen();
          final sky = skyWeights();
          model.show();
          expect(skyWeights(), sky);
          model.advance(0.016);
          expect(model.activity, PetActivity.sad);
        });

        test('sad with two views, the first one goes: still sad '
            '(plan 006 HU-02)', () async {
          await saddenOnScreen();
          model
            ..show()
            ..hide()
            ..advance(0.016);
          expect(model.activity, PetActivity.sad);
        });

        test('every view gone, it comes on screen again: happy, the sky '
            'settled (plan 006 HU-02)', () async {
          await saddenOnScreen();
          model
            ..show()
            ..hide()
            ..hide()
            ..show();
          // Settled: each face all or nothing, no change half way.
          for (final weight in skyWeights().values) {
            expect(weight, anyOf(0, 1));
          }
          model.advance(0.016);
          expect(model.activity, PetActivity.walking);
        });

        test('with reduced motion, always the same gentle trick', () async {
          model.reducedMotion = true;
          final tricks = <Object?>{};
          for (var i = 0; i < 6; i++) {
            model.tap(model.petRect.center);
            tricks.add(model.trick);
            await run(3);
          }
          expect(tricks, hasLength(1));
        });

        test('the snow falls at its own pace while the background is '
            'animated, and stays still with reduced motion (plan 019, '
            'HU-02)', () {
          model.show();
          for (var i = 0; i < 10; i++) {
            model.advance(0.1);
          }
          expect(
            model.sky.snowShift,
            closeTo(1 / MotionTokens.snowFallSeconds, 1e-9),
          );
          final snow = model.sky.snowShift;
          model.reducedMotion = true;
          for (var i = 0; i < 10; i++) {
            model.advance(0.1);
          }
          expect(model.sky.snowShift, snow);
        });
      });

      testWidgets('on the main screen: its own view on a landscape, no balls; '
          'a decorative label that points to the meter', (tester) async {
        final handle = tester.ensureSemantics();
        final microphone = FakeMicrophoneService();
        final settings = SettingsRepository(
          initial: AppSettings(themeId: pet.id),
        );
        final listening = listeningViewModel(microphone, settings: settings);
        addTearDown(listening.dispose);
        await listening.start();
        await pumpApp(
          tester,
          const MainScreen(),
          listening: listening,
          settings: settings,
        );
        await tester.pump(const Duration(milliseconds: 300));
        expect(find.byType(PetView), findsOneWidget);
        expect(find.byType(PlaygroundView), findsNothing);
        final view = tester.widget(
          find.ancestor(
            of: find.byType(PetView),
            matching: find.byKey(ValueKey(pet.id)),
          ),
        );
        expect(view.runtimeType, isNot(PetView));
        expect(find.bySemanticsLabel(RegExp('meter')), findsWidgets);
        handle.dispose();
      });
    });
  }
}

/// A pet view model that only records when it is disposed.
class _SpyModel implements PetViewModel<Object> {
  new(this.id, this.disposed);

  final BallThemeId id;
  final List<BallThemeId> disposed;

  @override
  void dispose() => disposed.add(id);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
