import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/data/repositories/pet_sheet_repository.dart';
import 'package:noisyclass/data/repositories/settings_repository.dart';
import 'package:noisyclass/domain/models/ball_theme_id.dart';
import 'package:noisyclass/domain/pet/pet_activity.dart';
import 'package:noisyclass/l10n/app_localizations.dart';
import 'package:noisyclass/ui/alert/view_models/alert_view_model.dart';
import 'package:noisyclass/ui/core/theme/motion_tokens.dart';
import 'package:noisyclass/ui/listening/view_models/listening_view_model.dart';
import 'package:noisyclass/ui/main/widgets/main_screen.dart';
import 'package:noisyclass/ui/pet/view_models/sheet_pet_view_model.dart';
import 'package:noisyclass/ui/pet/widgets/sheet_pet_painter.dart';
import 'package:noisyclass/ui/playground/view_models/playground_view_model.dart';

import '../../fakes/fake_clock.dart';
import '../../fakes/fake_microphone_service.dart';
import '../../fakes/pcm.dart';
import '../../helpers/pump_app.dart';
import '../../helpers/sample_pet_sheet.dart';

/// Back to a pet already seen (plan 013, HU-01): on the real main screen,
/// the fox (A) and the bunny (B), each on its own repository of the
/// synthetic sheet. Leaving, a pet's view goes and its sheet is released;
/// back, its sheet loads again and the pet is drawn, inside its sheet.
void main() {
  late FakeMicrophoneService microphone;
  late FakeClock clock;
  late SettingsRepository settings;
  late ListeningViewModel listening;
  late PlaygroundViewModel playground;
  late AlertViewModel alert;
  late PetSheetRepository sheetA;
  late PetSheetRepository sheetB;
  late SheetPetViewModel a;
  late SheetPetViewModel b;

  setUp(PetSheetRepository.resetCounts);

  SheetPetViewModel pet(PetSheetRepository sheet) => SheetPetViewModel(
    listening: listening,
    alert: alert,
    settings: settings,
    random: math.Random(1),
    sheet: sheet,
  );

  /// The main screen with the fox on screen, at [size].
  Future<void> pumpMain(
    WidgetTester tester, {
    Size size = compactSize,
    bool disableAnimations = false,
  }) async {
    microphone = FakeMicrophoneService();
    clock = FakeClock();
    // The default theme is the fox.
    settings = SettingsRepository();
    listening = listeningViewModel(microphone, settings: settings);
    playground = playgroundViewModel(listening, settings: settings);
    alert = alertViewModel(listening, playground, settings, clock: clock.call);
    // Exporting the synthetic sheet runs on the engine: outside the fake
    // zone.
    sheetA = (await tester.runAsync(SamplePetSheet.repository))!;
    sheetB = (await tester.runAsync(SamplePetSheet.repository))!;
    // Tear-downs run last first: the tree (pumpApp's), then the pets, then
    // their sheets and the rest.
    addTearDown(() {
      sheetA.dispose();
      sheetB.dispose();
      alert.dispose();
      playground.dispose();
      listening.dispose();
    });
    a = pet(sheetA);
    b = pet(sheetB);
    addTearDown(() {
      a.dispose();
      b.dispose();
    });
    await listening.start();
    await pumpApp(
      tester,
      const MainScreen(),
      listening: listening,
      playground: playground,
      alert: alert,
      settings: settings,
      pets: {BallThemeId.fox: a, BallThemeId.bunny: b},
      size: size,
      disableAnimations: disableAnimations,
    );
  }

  /// Waits (in real time, a bounded number of times) until [sheet] has
  /// loaded: its image is decoded by the engine, outside the fake zone.
  Future<void> untilLoaded(
    WidgetTester tester,
    PetSheetRepository sheet,
  ) async {
    for (var i = 0; i < 200 && sheet.sheet == null; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 5)),
      );
      await tester.pump();
    }
    expect(sheet.sheet, isNotNull, reason: 'its sheet loads');
    await tester.pump(const Duration(milliseconds: 16));
  }

  /// [model]'s pet is drawn: a pose cut from inside its sheet, painted by
  /// its painter on screen.
  void expectDrawn(SheetPetViewModel model) {
    final pose = model.pose;
    expect(pose, isNotNull, reason: 'a pose to draw');
    final image = pose!.image;
    final bounds =
        Offset.zero & Size(image.width.toDouble(), image.height.toDouble());
    expect(pose.source.top, greaterThanOrEqualTo(0));
    expect(bounds.intersect(pose.source), pose.source);
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is CustomPaint &&
            widget.painter is SheetPetPainter &&
            (widget.painter! as SheetPetPainter).viewModel == model,
      ),
      findsOneWidget,
    );
  }

  /// Chooses the theme of [id] and waits until the swap is over: the view
  /// going out is gone, and its sheet released.
  Future<void> choose(WidgetTester tester, BallThemeId id) async {
    await settings.update(settings.settings.copyWith(themeId: id));
    await tester.pump();
    await tester.pump(MotionTokens.themeSwapOut + MotionTokens.themeSwapIn);
    await tester.pump(const Duration(milliseconds: 16));
  }

  /// A → B → A, waiting for each sheet.
  Future<void> backAndForth(WidgetTester tester) async {
    await untilLoaded(tester, sheetA);
    expectDrawn(a);
    await choose(tester, BallThemeId.bunny);
    expect(sheetA.sheet, isNull, reason: 'A left the screen: released');
    await untilLoaded(tester, sheetB);
    expectDrawn(b);
    await choose(tester, BallThemeId.fox);
    await untilLoaded(tester, sheetA);
  }

  for (final size in [compactSize, expandedSize]) {
    testWidgets('at $size: A → B → A, A is drawn again', (tester) async {
      await pumpMain(tester, size: size);

      await backAndForth(tester);

      expectDrawn(a);
      expect(PetSheetRepository.mostLiveSheets, lessThanOrEqualTo(2));
    });
  }

  testWidgets('A → B → A → B → A: each is drawn every time it is back', (
    tester,
  ) async {
    await pumpMain(tester);

    await backAndForth(tester);
    expectDrawn(a);
    await choose(tester, BallThemeId.bunny);
    await untilLoaded(tester, sheetB);
    expectDrawn(b);
    await choose(tester, BallThemeId.fox);
    await untilLoaded(tester, sheetA);

    expectDrawn(a);
    expect(PetSheetRepository.mostLiveSheets, lessThanOrEqualTo(2));
  });

  testWidgets('back to A, a tap: a trick from its sheet, inside it', (
    tester,
  ) async {
    await pumpMain(tester);
    await backAndForth(tester);
    // Let it settle back to walking before the tap.
    for (var i = 0; i < 30; i++) {
      await tester.pump(const Duration(milliseconds: 16));
    }

    expect(a.tap(a.petRect.center), isTrue);
    await tester.pump(const Duration(milliseconds: 50));

    expect(a.activity, PetActivity.trick);
    expectDrawn(a);
  });

  testWidgets('back to A during an alert: sad, and drawn', (tester) async {
    await pumpMain(tester);
    await backAndForth(tester);

    while (alert.alertSerial == 0) {
      clock.advance(0.1);
      microphone.emit(loudPcm(rms: 0.3));
      await tester.pump(const Duration(milliseconds: 16));
    }
    for (var i = 0; i < 60; i++) {
      clock.advance(0.05);
      microphone.emit(loudPcm(rms: 0.3));
      await tester.pump(const Duration(milliseconds: 50));
    }

    expect(a.activity, PetActivity.sad);
    expectDrawn(a);
  });

  testWidgets('back to A with the microphone off: asleep, and drawn', (
    tester,
  ) async {
    await pumpMain(tester);
    await backAndForth(tester);

    await listening.toggleMicrophone();
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }

    expect(a.activity, PetActivity.sleeping);
    expectDrawn(a);
  });

  testWidgets('back to A with reduced motion: drawn', (tester) async {
    await pumpMain(tester, disableAnimations: true);

    await backAndForth(tester);

    expect(a.reducedMotion, isTrue);
    expectDrawn(a);
  });

  testWidgets('back to A in compact, then the window crosses the '
      'breakpoint: drawn, and read with its label', (tester) async {
    await pumpMain(tester);
    await backAndForth(tester);

    tester.view.physicalSize = expandedSize;
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 16));
    // Whatever the other layout's view asked for has loaded.
    await untilLoaded(tester, sheetA);

    expectDrawn(a);
    final label = lookupAppLocalizations(const Locale('en')).foxSemantics;
    expect(find.bySemanticsLabel(label), findsOneWidget);
  });
}
