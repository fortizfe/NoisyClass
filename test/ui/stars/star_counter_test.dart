import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/data/repositories/settings_repository.dart';
import 'package:noisyclass/domain/models/app_settings.dart';
import 'package:noisyclass/domain/models/ball_theme_id.dart';
import 'package:noisyclass/ui/alert/view_models/alert_view_model.dart';
import 'package:noisyclass/ui/listening/view_models/listening_view_model.dart';
import 'package:noisyclass/ui/playground/view_models/playground_view_model.dart';
import 'package:noisyclass/ui/stars/view_models/stars_view_model.dart';
import 'package:noisyclass/ui/stars/widgets/star_badge.dart';
import 'package:noisyclass/ui/stars/widgets/star_counter.dart';
import 'package:noisyclass/ui/stars/widgets/star_ring_painter.dart';

import '../../fakes/fake_clock.dart';
import '../../fakes/fake_microphone_service.dart';
import '../../fakes/pcm.dart';
import '../../helpers/pump_app.dart';

/// The stars of this session, their progress and their confirmed reset
/// (plan 005, HU-01).
void main() {
  late FakeMicrophoneService microphone;
  late FakeClock clock;
  late SettingsRepository settings;
  ListeningViewModel? listeningCreated;
  PlaygroundViewModel? playgroundCreated;
  AlertViewModel? alertCreated;
  StarsViewModel? starsCreated;

  // Created on first use inside the test body (its fake-async zone).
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
  // A star every minute, minutes of 2 s: quick to earn.
  StarsViewModel stars() => starsCreated ??= StarsViewModel(
    listening: listening(),
    alert: alert(),
    settings: settings,
    clock: clock.call,
    secondsPerMinute: 2,
  );

  setUp(() {
    microphone = FakeMicrophoneService();
    clock = FakeClock();
    settings = SettingsRepository(
      initial: const AppSettings(
        themeId: BallThemeId.colorBalls,
        starIntervalMinutes: 1,
      ),
    );
    listeningCreated = null;
    playgroundCreated = null;
    alertCreated = null;
    starsCreated = null;
  });

  tearDown(() {
    starsCreated?.dispose();
    alertCreated?.dispose();
    playgroundCreated?.dispose();
    listeningCreated?.dispose();
  });

  Future<void> pumpCounter(
    WidgetTester tester, {
    bool showLabel = false,
    Size size = compactSize,
    Locale locale = const Locale('en'),
    double textScale = 1,
    bool disableAnimations = false,
    Brightness brightness = Brightness.light,
  }) async {
    await listening().start();
    await pumpApp(
      tester,
      Scaffold(
        body: Center(child: StarCounter(showLabel: showLabel)),
      ),
      listening: listening(),
      playground: playground(),
      alert: alert(),
      stars: stars(),
      size: size,
      locale: locale,
      textScale: textScale,
      disableAnimations: disableAnimations,
      brightness: brightness,
    );
  }

  /// [seconds] of calm, a sample every 0.1 s.
  Future<void> calm(WidgetTester tester, double seconds) async {
    for (var i = 0; i < (seconds * 10).round(); i++) {
      clock.advance(0.1);
      microphone.emit(silentPcm());
      await tester.pump(const Duration(milliseconds: 16));
    }
  }

  /// Calm until [count] stars.
  Future<void> earn(WidgetTester tester, int count) async {
    while (stars().stars < count) {
      await calm(tester, 0.1);
    }
  }

  Finder resetButton() => findTooltip('Reset stars');

  StarRingPainter ring(WidgetTester tester) =>
      tester
              .widget<CustomPaint>(
                find.descendant(
                  of: find.byType(StarBadge),
                  matching: find.byWidgetPredicate(
                    (w) => w is CustomPaint && w.painter is StarRingPainter,
                  ),
                ),
              )
              .painter!
          as StarRingPainter;

  group('compact', () {
    testWidgets('the star and 0 at the start; no label, Reset disabled', (
      tester,
    ) async {
      await pumpCounter(tester);
      expect(find.byType(StarBadge), findsOneWidget);
      expect(find.text('0'), findsOneWidget);
      expect(find.text('Stars'), findsNothing);
      final handle = tester.ensureSemantics();
      expect(
        find.semantics.byLabel('Reset stars'),
        isSemantics(isButton: true, isEnabled: false, hasTapAction: false),
      );
      handle.dispose();
    });

    testWidgets('the ring shows the way to the next star; a star at the end', (
      tester,
    ) async {
      await pumpCounter(tester);
      await calm(tester, 1);
      expect(ring(tester).progress.value, closeTo(0.45, 0.06));
      await earn(tester, 1);
      expect(find.text('1'), findsOneWidget);
      expect(ring(tester).progress.value, lessThan(0.06));
      await tester.pumpAndSettle();
    });

    testWidgets('Reset is enabled as soon as there is progress', (
      tester,
    ) async {
      await pumpCounter(tester);
      await calm(tester, 0.3);
      final handle = tester.ensureSemantics();
      expect(
        find.semantics.byLabel('Reset stars'),
        isSemantics(isButton: true, isEnabled: true, hasTapAction: true),
      );
      handle.dispose();
    });
  });

  group('screen readers', () {
    testWidgets('hear "Stars: N" on the reading', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpCounter(tester);
      await earn(tester, 2);
      await tester.pumpAndSettle();
      expect(find.semantics.byLabel('Stars: 2'), findsOne);
      handle.dispose();
    });

    testWidgets(
      'hear "New star! N stars" once per star, never at the start or on a '
      'reset',
      (tester) async {
        await pumpCounter(tester);
        await tester.pumpAndSettle();
        expect(tester.takeAnnouncements(), isEmpty);
        await earn(tester, 1);
        await tester.pumpAndSettle();
        expect(tester.takeAnnouncements().map((a) => a.message), [
          'New star! 1 star',
        ]);
        await earn(tester, 2);
        await tester.pumpAndSettle();
        expect(tester.takeAnnouncements().map((a) => a.message), [
          'New star! 2 stars',
        ]);
        await tester.tap(resetButton());
        await tester.pumpAndSettle();
        await tester.tap(find.text('Reset').last);
        await tester.pumpAndSettle();
        expect(tester.takeAnnouncements(), isEmpty);
      },
      variant: TargetPlatformVariant.only(TargetPlatform.iOS),
    );

    testWidgets(
      'Android and web: a live region says "New star! N stars", never '
      '"Stars: N", and empties at 0 and on a reset',
      (tester) async {
        final handle = tester.ensureSemantics();
        final live = find.semantics.byPredicate(
          (node) => node.flagsCollection.isLiveRegion,
        );
        List<String> liveLabels() =>
            live.evaluate().map((node) => node.label).toList();
        await pumpCounter(tester);
        expect(
          tester.getSemantics(find.text('0')),
          isSemantics(label: 'Stars: 0', isLiveRegion: false),
        );
        expect(liveLabels(), everyElement(isEmpty));
        await earn(tester, 2);
        await tester.pumpAndSettle();
        expect(liveLabels(), ['New star! 2 stars']);
        await tester.tap(resetButton());
        await tester.pumpAndSettle();
        await tester.tap(find.text('Reset').last);
        await tester.pumpAndSettle();
        expect(liveLabels(), everyElement(isEmpty));
        handle.dispose();
      },
      variant: const TargetPlatformVariant({TargetPlatform.android}),
    );

    testWidgets('speaks Spanish', (tester) async {
      await pumpCounter(
        tester,
        locale: const Locale('es'),
        showLabel: true,
        size: expandedSize,
      );
      expect(find.text('Estrellas'), findsOneWidget);
      expect(find.text('Reiniciar'), findsOneWidget);
      await earn(tester, 2);
      await tester.pumpAndSettle();
      expect(
        tester.takeAnnouncements().map((a) => a.message),
        contains('¡Nueva estrella! 2 estrellas'),
      );
    }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));
  });

  group('the new star', () {
    testWidgets('pops for less than a second', (tester) async {
      await pumpCounter(tester);
      await earn(tester, 1);
      expect(tester.hasRunningAnimations, isTrue);
      await tester.pump(const Duration(seconds: 1));
      expect(tester.hasRunningAnimations, isFalse);
    });

    testWidgets('reduced motion: the ring moves in steps, not with every '
        'sample', (tester) async {
      await pumpCounter(tester, disableAnimations: true);
      expect(ring(tester).steps, StarRingPainter.reducedMotionSteps);
      // 0.1 s of a 2 s interval: under one step of 12.
      await calm(tester, 0.2);
      expect(ring(tester).progress.value, greaterThan(0));
      expect(ring(tester).shownFraction, 0);
      await pumpCounter(tester);
      expect(ring(tester).steps, isNull);
    });

    testWidgets('reduced motion: the number changes, nothing moves', (
      tester,
    ) async {
      await pumpCounter(tester, disableAnimations: true);
      await earn(tester, 1);
      expect(find.text('1'), findsOneWidget);
      expect(tester.hasRunningAnimations, isFalse);
    });
  });

  group('reset', () {
    testWidgets('Cancel keeps the stars; Reset puts stars and ring to 0, '
        'focus on the reading', (tester) async {
      await pumpCounter(tester);
      await earn(tester, 1);
      await calm(tester, 0.5);
      await tester.pumpAndSettle();

      await tester.tap(resetButton());
      await tester.pumpAndSettle();
      expect(find.text('Reset stars?'), findsOneWidget);
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(stars().stars, 1);

      await tester.tap(resetButton());
      await tester.pumpAndSettle();
      await tester.tap(find.text('Reset').last);
      await tester.pumpAndSettle();
      expect(stars().stars, 0);
      expect(find.text('0'), findsOneWidget);
      expect(ring(tester).progress.value, 0);
    });

    testWidgets('the alerts counter is not touched', (tester) async {
      await pumpCounter(tester);
      await earn(tester, 1);
      await tester.pumpAndSettle();
      await tester.tap(resetButton());
      await tester.pumpAndSettle();
      await tester.tap(find.text('Reset').last);
      await tester.pumpAndSettle();
      expect(alert().count, 0);
      expect(alert().alertSerial, 0);
    });
  });

  group('expanded', () {
    testWidgets('"Stars", the number and a labelled Reset', (tester) async {
      await pumpCounter(tester, showLabel: true, size: expandedSize);
      expect(find.text('Stars'), findsOneWidget);
      expect(find.text('Reset'), findsOneWidget);
      expect(find.byType(StarBadge), findsOneWidget);
    });
  });

  for (final showLabel in [false, true]) {
    for (final brightness in Brightness.values) {
      testWidgets('a11y guidelines, ${showLabel ? 'expanded' : 'compact'}, '
          '${brightness.name}', (tester) async {
        final handle = tester.ensureSemantics();
        await pumpCounter(
          tester,
          showLabel: showLabel,
          size: showLabel ? expandedSize : compactSize,
          brightness: brightness,
        );
        await earn(tester, 1);
        await tester.pumpAndSettle();
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        await expectLater(tester, meetsGuideline(textContrastGuideline));
        handle.dispose();
      });
    }
  }

  testWidgets('text at 200 %: nothing overflows, compact and expanded', (
    tester,
  ) async {
    for (final showLabel in [false, true]) {
      await pumpCounter(
        tester,
        showLabel: showLabel,
        size: showLabel ? expandedSize : const Size(320, 640),
        textScale: 2,
      );
      await earn(tester, 1);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }
  });

  test('in steps, the ring shows only the whole steps done', () {
    final progress = ValueNotifier<double>(0.2);
    StarRingPainter painter({int? steps}) => StarRingPainter(
      progress: progress,
      track: const Color(0xFF000000),
      color: const Color(0xFFFFFFFF),
      strokeWidth: 3,
      steps: steps,
    );
    expect(painter().shownFraction, 0.2);
    expect(painter(steps: 12).shownFraction, closeTo(2 / 12, 1e-9));
    progress.value = 1;
    expect(painter(steps: 12).shownFraction, 1);
    progress.dispose();
  });

  test('the ring repaints when its progress changes', () {
    final a = ValueNotifier<double>(0.2);
    final painter = StarRingPainter(
      progress: a,
      track: const Color(0xFF000000),
      color: const Color(0xFFFFFFFF),
      strokeWidth: 3,
    );
    expect(painter.shouldRepaint(painter), isFalse);
    expect(
      painter.shouldRepaint(
        StarRingPainter(
          progress: a,
          track: const Color(0xFF000000),
          color: const Color(0xFF000001),
          strokeWidth: 3,
        ),
      ),
      isTrue,
    );
    a.dispose();
  });
}
