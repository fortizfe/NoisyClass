import 'package:flutter/foundation.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/data/repositories/settings_repository.dart';
import 'package:noisyclass/domain/countdown/countdown_phase.dart';
import 'package:noisyclass/domain/countdown/countdown_status.dart';
import 'package:noisyclass/domain/models/app_settings.dart';
import 'package:noisyclass/domain/models/ball_theme_id.dart';
import 'package:noisyclass/l10n/app_localizations.dart';
import 'package:noisyclass/ui/core/theme/app_colors.dart';
import 'package:noisyclass/ui/core/theme/app_spacing.dart';
import 'package:noisyclass/ui/core/theme/app_typography.dart';
import 'package:noisyclass/ui/core/theme/motion_tokens.dart';
import 'package:noisyclass/ui/countdown/view_models/countdown_view_model.dart';
import 'package:noisyclass/ui/countdown/widgets/countdown_ribbon.dart';
import 'package:noisyclass/ui/countdown/widgets/countdown_ribbon_painter.dart';
import 'package:noisyclass/ui/countdown/widgets/countdown_time_pill.dart';
import 'package:noisyclass/ui/listening/view_models/listening_view_model.dart';

import '../../fakes/fake_clock.dart';
import '../../fakes/fake_microphone_service.dart';
import '../../helpers/contrast.dart';
import '../../helpers/pump_app.dart';

/// The countdown ribbon (plan 012, HU-01, design.md §1–3, §5–7).
void main() {
  late FakeClock clock;
  late SettingsRepository settings;
  late ListeningViewModel listening;
  late CountdownViewModel countdown;

  Future<void> pumpRibbon(
    WidgetTester tester, {
    bool enabled = true,
    bool expanded = true,
    Locale locale = const Locale('en'),
    Brightness brightness = Brightness.light,
    bool disableAnimations = false,
    double textScale = 1,
    ValueListenable<int>? mounts,
  }) async {
    clock = FakeClock();
    settings = SettingsRepository(
      initial: AppSettings(
        themeId: BallThemeId.colorBalls,
        countdownEnabled: enabled,
      ),
    );
    listening = listeningViewModel(FakeMicrophoneService(), settings: settings);
    countdown = CountdownViewModel(settings: settings, clock: clock.call);
    addTearDown(() {
      countdown.dispose();
      listening.dispose();
      settings.dispose();
    });
    await pumpApp(
      tester,
      Scaffold(
        body: Column(
          children: [
            // A new value of [mounts] mounts the ribbon anew.
            ValueListenableBuilder<int>(
              valueListenable: mounts ?? ValueNotifier(0),
              builder: (context, mount, _) =>
                  CountdownRibbon(key: ValueKey(mount), expanded: expanded),
            ),
            const Expanded(child: SizedBox.expand()),
          ],
        ),
      ),
      listening: listening,
      settings: settings,
      countdown: countdown,
      size: expanded ? expandedSize : compactSize,
      locale: locale,
      brightness: brightness,
      disableAnimations: disableAnimations,
      textScale: textScale,
    );
    await tester.pumpAndSettle();
  }

  /// [seconds] on the countdown's clock, then one tick.
  Future<void> advance(WidgetTester tester, double seconds) async {
    clock.advance(seconds);
    await tester.pump(MotionTokens.countdownTick);
  }

  CountdownRibbonPainter painter(WidgetTester tester) =>
      tester
              .widget<CustomPaint>(
                find.byWidgetPredicate(
                  (w) =>
                      w is CustomPaint && w.painter is CountdownRibbonPainter,
                ),
              )
              .painter!
          as CountdownRibbonPainter;

  Finder pill() => find.byType(CountdownTimePill);

  Color? textColor(WidgetTester tester, String text) =>
      tester.widget<Text>(find.text(text)).style?.color;

  testWidgets('off: nothing, no room taken', (tester) async {
    await pumpRibbon(tester, enabled: false);
    expect(tester.getSize(find.byType(CountdownRibbon)).height, 0);
    expect(pill(), findsNothing);
  });

  testWidgets('on and stopped: a 48 row, 10 green segments and 10:00', (
    tester,
  ) async {
    await pumpRibbon(tester);
    expect(tester.getSize(find.byType(CountdownRibbon)).height, 48);
    expect(find.text('10:00'), findsOneWidget);
    expect(painter(tester).shownFraction, 1);
    expect(painter(tester).segmentHeight, AppSpacing.countdownSegmentExpanded);
    expect(painter(tester).color, AppColors.light.countdownGreen);
    expect(painter(tester).spent, AppColors.light.countdownSpent);
    expect(textColor(tester, '10:00'), AppColors.light.countdownGreen);
    // Expanded: the clock before the ribbon, decorative.
    expect(find.byIcon(Icons.timer_outlined), findsOneWidget);
    expect(find.byIcon(Icons.pause_rounded), findsNothing);
  });

  testWidgets('compact: no clock; the time on the right', (tester) async {
    await pumpRibbon(tester, expanded: false);
    expect(find.byIcon(Icons.timer_outlined), findsNothing);
    final ribbon = tester.getRect(find.byType(CountdownRibbon));
    final time = tester.getRect(pill());
    final segments = tester.getRect(
      find.byWidgetPredicate(
        (w) => w is CustomPaint && w.painter is CountdownRibbonPainter,
      ),
    );
    expect(segments.right, lessThan(time.left));
    expect(time.right, closeTo(ribbon.right - 13.5, 0.01));
    expect(segments.left, closeTo(ribbon.left + 13.5, 0.01));
    expect(segments.height, AppSpacing.countdownSegmentCompact);
    expect(painter(tester).segmentHeight, AppSpacing.countdownSegmentCompact);
  });

  testWidgets('3 min 30 s into 10:00: 06:30, 0.65 left, still green', (
    tester,
  ) async {
    await pumpRibbon(tester);
    countdown.start();
    await advance(tester, 210);
    expect(find.text('06:30'), findsOneWidget);
    expect(painter(tester).shownFraction, closeTo(0.65, 1e-9));
    expect(painter(tester).color, AppColors.light.countdownGreen);
    countdown.reset();
  });

  testWidgets('the phases: amber at 05:00, red at 02:00, red at 00:00 and '
      'grey 15 s later', (tester) async {
    await pumpRibbon(tester, brightness: Brightness.dark);
    const colors = AppColors.dark;
    countdown.start();
    await advance(tester, 299);
    expect(painter(tester).color, colors.countdownGreen, reason: '05:01');
    await advance(tester, 1);
    expect(find.text('05:00'), findsOneWidget);
    expect(painter(tester).color, colors.countdownAmber);
    expect(textColor(tester, '05:00'), colors.countdownAmber);
    await advance(tester, 179);
    expect(painter(tester).color, colors.countdownAmber, reason: '02:01');
    await advance(tester, 1);
    expect(painter(tester).color, colors.over);
    await advance(tester, 120);
    expect(find.text('00:00'), findsOneWidget);
    expect(painter(tester).shownFraction, 0);
    expect(painter(tester).color, colors.over, reason: 'the pulse (HU-03)');
    await advance(tester, 15);
    expect(painter(tester).color, colors.countdownSpent);
    expect(textColor(tester, '00:00'), colors.labelSecondary);
  });

  testWidgets('99:59 applied (plan 012, HU-02): 10 green segments, the '
      'same percentages', (tester) async {
    await pumpRibbon(tester);
    await countdown.applyDuration(5999);
    await tester.pump();
    expect(find.text('99:59'), findsOneWidget);
    expect(painter(tester).shownFraction, 1);
    expect(painter(tester).color, AppColors.light.countdownGreen);
    countdown.start();
    await advance(tester, 2999);
    expect(find.text('50:00'), findsOneWidget);
    expect(painter(tester).color, AppColors.light.countdownGreen);
    await advance(tester, 1);
    expect(painter(tester).color, AppColors.light.countdownAmber);
    await advance(tester, 1799);
    expect(find.text('20:00'), findsOneWidget);
    expect(painter(tester).color, AppColors.light.countdownAmber);
    await advance(tester, 1);
    expect(painter(tester).color, AppColors.light.over);
    countdown.reset();
  });

  testWidgets('paused: a pause icon before the time', (tester) async {
    await pumpRibbon(tester);
    countdown.start();
    await advance(tester, 30);
    countdown.pause();
    await tester.pump();
    expect(find.byIcon(Icons.pause_rounded), findsOneWidget);
    expect(find.text('09:30'), findsOneWidget);
  });

  testWidgets('the time keeps its width from 10:00 to 09:59', (tester) async {
    await pumpRibbon(tester);
    final before = tester.getSize(pill()).width;
    countdown.start();
    await advance(tester, 1);
    expect(find.text('09:59'), findsOneWidget);
    expect(tester.getSize(pill()).width, before);
    countdown.reset();
  });

  testWidgets('the time is a 48 target, after the threshold in Tab order', (
    tester,
  ) async {
    await pumpRibbon(tester);
    final size = tester.getSize(pill());
    expect(size.height, greaterThanOrEqualTo(48));
    expect(size.width, greaterThanOrEqualTo(48));
  });

  group('screen reader', () {
    Future<void> expectLabel(WidgetTester tester, String label) async {
      final node = tester.getSemantics(pill());
      expect(node.label, label);
      expect(node.flagsCollection.isLiveRegion, isFalse);
      expect(node.flagsCollection.isButton, isTrue);
    }

    testWidgets('English, every state; the hint opens the controls', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pumpRibbon(tester);
      await expectLabel(tester, 'Countdown stopped: 10 minutes');
      expect(
        tester.getSemantics(pill()).hintOverrides?.onTapHint,
        'open the controls',
      );
      countdown.start();
      await advance(tester, 210);
      await expectLabel(tester, 'Countdown running: 6 minutes 30 seconds left');
      countdown.pause();
      await tester.pump();
      await expectLabel(tester, 'Countdown paused: 6 minutes 30 seconds left');
      countdown.start();
      await advance(tester, 330);
      await expectLabel(tester, 'Countdown running: 1 minute left');
      await advance(tester, 59);
      await expectLabel(tester, 'Countdown running: 1 second left');
      await advance(tester, 1);
      await expectLabel(tester, 'Countdown finished');
      // The ribbon and the clock say nothing of their own.
      expect(
        find.descendant(
          of: find.byType(CountdownRibbon),
          matching: find.byWidgetPredicate(
            (w) => w is ExcludeSemantics && w.excluding,
          ),
        ),
        findsWidgets,
      );
      handle.dispose();
    });

    testWidgets('Spanish, with plurals and agreement', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpRibbon(tester, locale: const Locale('es'));
      await expectLabel(tester, 'Cuenta atrás parada: 10 minutos');
      countdown.start();
      await advance(tester, 210);
      await expectLabel(
        tester,
        'Cuenta atrás en marcha: quedan 6 minutos 30 segundos',
      );
      await advance(tester, 300);
      countdown.pause();
      await tester.pump();
      await expectLabel(
        tester,
        'Cuenta atrás en pausa: queda 1 minuto 30 segundos',
      );
      countdown.start();
      await advance(tester, 45);
      await expectLabel(tester, 'Cuenta atrás en marcha: quedan 45 segundos');
      await advance(tester, 44);
      await expectLabel(tester, 'Cuenta atrás en marcha: queda 1 segundo');
      await advance(tester, 1);
      await expectLabel(tester, 'Cuenta atrás terminada');
      handle.dispose();
    });

    test('semanticsLabel without the part that is 0', () async {
      final l10n = await AppLocalizations.delegate.load(const Locale('en'));
      expect(CountdownTimePill.timeWords(l10n, 600), ('10 minutes', 10));
      expect(CountdownTimePill.timeWords(l10n, 45), ('45 seconds', 45));
      expect(CountdownTimePill.timeWords(l10n, 61), ('1 minute 1 second', 1));
    });
  });

  group('reduced motion', () {
    testWidgets('the segment in course moves by quarters, rounded up; the '
        'ribbon appears without animation', (tester) async {
      await pumpRibbon(tester, disableAnimations: true);
      expect(painter(tester).steps, CountdownRibbonPainter.reducedMotionSteps);
      expect(CountdownRibbonPainter.reducedMotionSteps, 4);
      countdown.start();
      // 0.65 left: on a quarter step already.
      await advance(tester, 210);
      expect(painter(tester).shownFraction, closeTo(0.65, 1e-9));
      // 0.64 left: shown as 0.65 (rounded up to the quarter).
      await advance(tester, 6);
      expect(painter(tester).shownFraction, closeTo(0.65, 1e-9));
      countdown.reset();
      await tester.pump();

      expect(
        find.descendant(
          of: find.byType(CountdownRibbon),
          matching: find.byType(AnimatedSize),
        ),
        findsNothing,
      );
    });

    testWidgets('normal motion: the ribbon grows in with a fade-length '
        'resize', (tester) async {
      await pumpRibbon(tester);
      expect(painter(tester).steps, isNull);
      final animated = tester.widget<AnimatedSize>(
        find.descendant(
          of: find.byType(CountdownRibbon),
          matching: find.byType(AnimatedSize),
        ),
      );
      expect(animated.duration, greaterThan(Duration.zero));
    });
  });

  for (final expanded in [true, false]) {
    final layout = expanded ? 'expanded' : 'compact';
    testWidgets('$layout, text at 200 %: the time is whole, its figures at '
        '130 % at most', (tester) async {
      await pumpRibbon(tester, expanded: expanded, textScale: 2);
      expect(tester.takeException(), isNull);
      final text = tester.element(find.text('10:00'));
      expect(
        MediaQuery.textScalerOf(text).scale(100),
        AppTypography.numberMaxTextScale * 100,
      );
      final row = tester.getRect(find.byType(CountdownRibbon));
      final time = tester.getRect(find.text('10:00'));
      expect(
        row.contains(time.topLeft) && row.contains(time.bottomRight),
        isTrue,
      );
    });

    for (final brightness in Brightness.values) {
      testWidgets('$layout, ${brightness.name}: accessibility guidelines', (
        tester,
      ) async {
        await pumpRibbon(tester, expanded: expanded, brightness: brightness);
        await expectAccessibilityGuidelines(tester);
        countdown.start();
        await advance(tester, 480);
        await expectAccessibilityGuidelines(tester);
        countdown.reset();
      });
    }
  }

  group('the end (plan 012, HU-03, design.md §13–16)', () {
    /// Started and run to 00:00: the pulse, one frame in.
    Future<void> toEnd(WidgetTester tester) async {
      countdown.start();
      await advance(tester, 600);
      expect(countdown.status, CountdownStatus.ending);
      // The pulse's first frame: its clock starts here.
      await tester.pump();
    }

    BoxDecoration capsule(WidgetTester tester) =>
        tester
                .widget<DecoratedBox>(
                  find.descendant(
                    of: pill(),
                    matching: find.byType(DecoratedBox),
                  ),
                )
                .decoration
            as BoxDecoration;

    double pulse(WidgetTester tester) => painter(tester).pulse.value;

    /// The clock's opacity (expanded).
    double clockOpacity(WidgetTester tester) => tester
        .widget<FadeTransition>(
          find
              .ancestor(
                of: find.byIcon(Icons.timer_outlined),
                matching: find.byType(FadeTransition),
              )
              .first,
        )
        .opacity
        .value;

    /// The live region for Android and the web.
    String liveRegion(WidgetTester tester) => tester
        .widget<Semantics>(
          find.descendant(
            of: find.byType(CountdownRibbon),
            matching: find.byWidgetPredicate(
              (w) => w is Semantics && (w.properties.liveRegion ?? false),
            ),
          ),
        )
        .properties
        .label!;

    for (final expanded in [true, false]) {
      final layout = expanded ? 'expanded' : 'compact';
      testWidgets('$layout: 10 red segments and a red 00:00; the row keeps '
          'its 48', (tester) async {
        await pumpRibbon(tester, expanded: expanded);
        const colors = AppColors.light;
        await toEnd(tester);
        expect(painter(tester).fillAll, isTrue);
        expect(painter(tester).color, colors.over);
        expect(textColor(tester, '00:00'), colors.over);
        expect(capsule(tester).border!.top.color, colors.over);
        expect(tester.getSize(find.byType(CountdownRibbon)).height, 48);
        await tester.pump(const Duration(milliseconds: 500));
        expect(tester.getSize(find.byType(CountdownRibbon)).height, 48);
        countdown.reset();
      });
    }

    testWidgets('it pulses: 1 → 0.7 at 500 ms → 1 at 1000 ms, segments, '
        'clock and capsule together; the text stays solid', (tester) async {
      await pumpRibbon(tester);
      const colors = AppColors.light;
      await toEnd(tester);
      expect(pulse(tester), 1);
      await tester.pump(const Duration(milliseconds: 250));
      final quarter = pulse(tester);
      expect(quarter, lessThan(1));
      expect(quarter, greaterThan(MotionTokens.countdownPulseMinOpacity));
      await tester.pump(const Duration(milliseconds: 250));
      expect(pulse(tester), closeTo(0.7, 1e-9));
      expect(MotionTokens.countdownPulseMinOpacity, 0.7);
      expect(clockOpacity(tester), closeTo(0.7, 1e-9));
      final border = capsule(tester).border!.top.color;
      expect(border.a, closeTo(0.7, 1e-3));
      expect(
        capsule(tester).color!.a,
        closeTo(AppColors.countdownPillFillOpacity * 0.7, 1e-3),
      );
      expect(textColor(tester, '00:00'), colors.over, reason: 'solid');
      await tester.pump(const Duration(milliseconds: 500));
      expect(pulse(tester), closeTo(1, 1e-9));
      expect(clockOpacity(tester), closeTo(1, 1e-9));
      countdown.reset();
    });

    testWidgets('painted: 10 whole red capsules at the pulse opacity, no '
        'grey under them', (tester) async {
      await pumpRibbon(tester);
      const colors = AppColors.light;
      await toEnd(tester);
      await tester.pump(const Duration(milliseconds: 500));
      final dimmed = colors.over.withValues(alpha: pulse(tester));
      var drawn = paints;
      for (var i = 0; i < 10; i++) {
        drawn = drawn..rrect(color: dimmed);
      }
      final ribbon = find.byWidgetPredicate(
        (w) => w is CustomPaint && w.painter is CountdownRibbonPainter,
      );
      expect(tester.renderObject(ribbon), drawn);
      expect(
        tester.renderObject(ribbon),
        isNot(paints..rrect(color: colors.countdownSpent)),
      );
      countdown.reset();
    });

    testWidgets('one beat a second at most: down for 500 ms, up for 500 ms', (
      tester,
    ) async {
      await pumpRibbon(tester);
      await toEnd(tester);
      expect(MotionTokens.countdownPulse, const Duration(milliseconds: 500));
      expect(MotionTokens.countdownPulseCurve, Curves.easeInOut);
      final values = <double>[];
      for (var i = 0; i < 20; i++) {
        await tester.pump(const Duration(milliseconds: 50));
        values.add(pulse(tester));
      }
      // Down to the 10th sample (500 ms), up after it: one minimum a second.
      for (var i = 1; i < 10; i++) {
        expect(values[i], lessThan(values[i - 1]), reason: 'down at $i');
      }
      for (var i = 10; i < 20; i++) {
        expect(values[i], greaterThan(values[i - 1]), reason: 'up at $i');
      }
      countdown.reset();
    });

    testWidgets('15 s later: grey and still, 00:00 secondary', (tester) async {
      await pumpRibbon(tester, brightness: Brightness.dark);
      const colors = AppColors.dark;
      await toEnd(tester);
      await advance(tester, 15);
      expect(countdown.status, CountdownStatus.finished);
      await tester.pump();
      expect(painter(tester).fillAll, isFalse);
      expect(painter(tester).color, colors.countdownSpent);
      expect(pulse(tester), 1);
      expect(textColor(tester, '00:00'), colors.labelSecondary);
      expect(capsule(tester).border!.top.color, colors.countdownSpent);
      // Nothing left pulsing: it settles.
      await tester.pumpAndSettle();
      expect(pulse(tester), 1);
    });

    testWidgets('reset in the pulse: it stops at once, 10:00 green', (
      tester,
    ) async {
      await pumpRibbon(tester);
      await toEnd(tester);
      await tester.pump(const Duration(milliseconds: 250));
      countdown.reset();
      await tester.pump();
      expect(pulse(tester), 1);
      expect(painter(tester).fillAll, isFalse);
      expect(painter(tester).color, AppColors.light.countdownGreen);
      expect(tester.hasRunningAnimations, isFalse);
    });

    testWidgets('reduced motion of the app: solid red, no pulse, for the '
        'same 15 s', (tester) async {
      await pumpRibbon(tester, disableAnimations: true);
      await toEnd(tester);
      expect(painter(tester).color, AppColors.light.over);
      expect(painter(tester).fillAll, isTrue);
      expect(tester.hasRunningAnimations, isFalse);
      await tester.pump(const Duration(milliseconds: 500));
      expect(pulse(tester), 1);
      expect(capsule(tester).border!.top.color.a, 1);
      await advance(tester, 14.8);
      expect(countdown.status, CountdownStatus.ending);
      expect(painter(tester).color, AppColors.light.over);
      await advance(tester, 0.2);
      expect(painter(tester).color, AppColors.light.countdownSpent);
    });

    testWidgets('reduced motion of the system, also turned on mid-pulse: '
        'solid red at once', (tester) async {
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      await pumpRibbon(tester);
      await toEnd(tester);
      await tester.pump(const Duration(milliseconds: 250));
      expect(pulse(tester), lessThan(1));
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(reduceMotion: true);
      await tester.pump();
      expect(pulse(tester), 1);
      expect(painter(tester).color, AppColors.light.over);
      expect(tester.hasRunningAnimations, isFalse);
      await tester.pump(const Duration(milliseconds: 250));
      expect(pulse(tester), 1);
      countdown.reset();
    });

    for (final (locale, timesUp, finished) in [
      (const Locale('en'), "Time's up!", 'Countdown finished'),
      (const Locale('es'), '¡Tiempo!', 'Cuenta atrás terminada'),
    ]) {
      testWidgets('${locale.languageCode}: "$timesUp" announced once; the '
          'time reads "$finished" in the pulse and after it', (tester) async {
        final handle = tester.ensureSemantics();
        await pumpRibbon(tester, locale: locale);
        tester.takeAnnouncements();
        await toEnd(tester);
        await tester.pump(const Duration(milliseconds: 500));
        expect(tester.getSemantics(pill()).label, finished);
        await advance(tester, 15);
        expect(tester.getSemantics(pill()).label, finished);
        final said = tester.takeAnnouncements();
        expect(said.map((a) => a.message), [timesUp]);
        expect(said.single.assertiveness, Assertiveness.polite);
        // Nothing more on reset.
        countdown.reset();
        await tester.pump();
        expect(tester.takeAnnouncements(), isEmpty);
        handle.dispose();
      }, variant: const TargetPlatformVariant({TargetPlatform.macOS}));
    }

    testWidgets('back from the background after the 15 s: spent at once, '
        '"Time\'s up!" still said once (P6 a)', (tester) async {
      await pumpRibbon(tester);
      tester.takeAnnouncements();
      countdown.start();
      await advance(tester, 640);
      expect(countdown.status, CountdownStatus.finished);
      await tester.pump();
      expect(painter(tester).color, AppColors.light.countdownSpent);
      expect(tester.takeAnnouncements().map((a) => a.message), ["Time's up!"]);
    }, variant: const TargetPlatformVariant({TargetPlatform.iOS}));

    testWidgets('a ribbon mounted already over announces nothing', (
      tester,
    ) async {
      final mounts = ValueNotifier(0);
      addTearDown(mounts.dispose);
      await pumpRibbon(tester, mounts: mounts);
      countdown.start();
      await advance(tester, 640);
      tester.takeAnnouncements();
      mounts.value++;
      await tester.pump();
      await tester.pump();
      expect(tester.takeAnnouncements(), isEmpty);
    }, variant: const TargetPlatformVariant({TargetPlatform.macOS}));

    testWidgets('Android and the web: a live region empty until the end, '
        '"Time\'s up!" in the pulse and spent, empty again on reset', (
      tester,
    ) async {
      await pumpRibbon(tester);
      expect(liveRegion(tester), '');
      countdown.start();
      await advance(tester, 300);
      expect(liveRegion(tester), '');
      await advance(tester, 300);
      expect(liveRegion(tester), "Time's up!");
      await advance(tester, 15);
      expect(liveRegion(tester), "Time's up!");
      countdown.reset();
      await tester.pump();
      expect(liveRegion(tester), '');
      // No announcement of its own on Android: the live region speaks.
      expect(tester.takeAnnouncements(), isEmpty);
    }, variant: const TargetPlatformVariant({TargetPlatform.android}));

    // Android and the web speak a live region whose label differs from the
    // last one it spoke, and a new node has spoken none: a ribbon mounted
    // again (the 840 breakpoint, the countdown turned off and on) must not
    // carry "Time's up!" in it. Every platform: on the web it is the
    // browser's OS.
    for (final status in [CountdownStatus.ending, CountdownStatus.finished]) {
      testWidgets('a ribbon mounted again while ${status.name}: an empty live '
          'region, still empty on reset', (tester) async {
        final mounts = ValueNotifier(0);
        addTearDown(mounts.dispose);
        await pumpRibbon(tester, mounts: mounts);
        countdown.start();
        await advance(tester, status == CountdownStatus.ending ? 600 : 640);
        expect(countdown.status, status);
        expect(liveRegion(tester), "Time's up!");
        mounts.value++;
        await tester.pump();
        expect(liveRegion(tester), '');
        await advance(tester, 15);
        expect(liveRegion(tester), '');
        countdown.reset();
        await tester.pump();
        expect(liveRegion(tester), '');
      }, variant: TargetPlatformVariant.all());
    }

    testWidgets('a ribbon mounted again, then a new end: "Time\'s up!" in '
        'its live region from that 00:00', (tester) async {
      final mounts = ValueNotifier(0);
      addTearDown(mounts.dispose);
      await pumpRibbon(tester, mounts: mounts);
      countdown.start();
      await advance(tester, 640);
      mounts.value++;
      await tester.pump();
      countdown.reset();
      await tester.pump();
      countdown.start();
      await advance(tester, 599);
      expect(liveRegion(tester), '');
      await advance(tester, 1);
      expect(countdown.status, CountdownStatus.ending);
      expect(liveRegion(tester), "Time's up!");
      // Gone back to the background past the 15 s: spent, the label kept.
      await advance(tester, 15);
      expect(liveRegion(tester), "Time's up!");
    }, variant: const TargetPlatformVariant({TargetPlatform.android}));

    testWidgets('back from the background after the 15 s on Android: '
        '"Time\'s up!" in the live region (P6 a)', (tester) async {
      await pumpRibbon(tester);
      countdown.start();
      await advance(tester, 640);
      expect(countdown.status, CountdownStatus.finished);
      expect(liveRegion(tester), "Time's up!");
    }, variant: const TargetPlatformVariant({TargetPlatform.android}));

    for (final expanded in [true, false]) {
      for (final brightness in Brightness.values) {
        final layout = expanded ? 'expanded' : 'compact';
        testWidgets('$layout, ${brightness.name}, in the pulse: '
            'accessibility guidelines', (tester) async {
          await pumpRibbon(tester, expanded: expanded, brightness: brightness);
          await toEnd(tester);
          await tester.pump(const Duration(milliseconds: 500));
          await expectAccessibilityGuidelines(tester);
          countdown.reset();
        });
      }
    }
  });

  test('colorOf: green, amber, the app red and grey', () {
    const colors = AppColors.light;
    expect(
      CountdownRibbon.colorOf(colors, CountdownPhase.plenty),
      colors.countdownGreen,
    );
    expect(
      CountdownRibbon.colorOf(colors, CountdownPhase.half),
      colors.countdownAmber,
    );
    expect(CountdownRibbon.colorOf(colors, CountdownPhase.last), colors.over);
    expect(
      CountdownRibbon.colorOf(colors, CountdownPhase.spent),
      colors.countdownSpent,
    );
  });

  // design.md §2: measured on the colour that results.
  group('contrast', () {
    for (final (name, colors) in [
      ('light', AppColors.light),
      ('dark', AppColors.dark),
    ]) {
      final glass = Color.alphaBlend(colors.glass, colors.canvas);
      final backgrounds = {'glass': glass, 'solid glass': colors.glassSolid};
      final phases = [
        colors.countdownGreen,
        colors.countdownAmber,
        colors.over,
      ];

      test('$name: segments ≥ 3:1 over the glass, also the spent grey', () {
        for (final MapEntry(key: where, value: background)
            in backgrounds.entries) {
          for (final color in [...phases, colors.countdownSpent]) {
            expect(
              contrast(color, background),
              greaterThanOrEqualTo(3),
              reason: '$color over $where',
            );
          }
        }
      });

      test('$name: the time ≥ 4.5:1 over its capsule (8 % fill)', () {
        for (final MapEntry(key: where, value: background)
            in backgrounds.entries) {
          for (final color in phases) {
            final capsule = Color.alphaBlend(
              color.withValues(alpha: AppColors.countdownPillFillOpacity),
              background,
            );
            expect(
              contrast(color, capsule),
              greaterThanOrEqualTo(4.5),
              reason: '$color over $where',
            );
          }
          final spentCapsule = Color.alphaBlend(
            colors.countdownSpent.withValues(
              alpha: AppColors.countdownPillFillOpacity,
            ),
            background,
          );
          expect(
            contrast(
              Color.alphaBlend(colors.labelSecondary, spentCapsule),
              spentCapsule,
            ),
            greaterThanOrEqualTo(4.5),
            reason: '00:00 over $where',
          );
        }
      });
    }

    for (final (name, colors) in [
      ('light', AppColors.light),
      ('dark', AppColors.dark),
    ]) {
      final glass = Color.alphaBlend(colors.glass, colors.canvas);
      const dim = MotionTokens.countdownPulseMinOpacity;
      test('$name, the pulse at its dimmest (HU-03): red segments ≥ 3:1, '
          'the solid 00:00 ≥ 4.5:1 over its faded capsule', () {
        for (final background in [glass, colors.glassSolid]) {
          final segment = Color.alphaBlend(
            colors.over.withValues(alpha: dim),
            background,
          );
          expect(contrast(segment, background), greaterThanOrEqualTo(3));
          final capsule = Color.alphaBlend(
            colors.over.withValues(
              alpha: AppColors.countdownPillFillOpacity * dim,
            ),
            background,
          );
          expect(contrast(colors.over, capsule), greaterThanOrEqualTo(4.5));
        }
      });
    }

    test('lerp reaches the dark countdown colours', () {
      final dark = AppColors.light.lerp(AppColors.dark, 1);
      expect(dark.countdownGreen, AppColors.dark.countdownGreen);
      expect(dark.countdownAmber, AppColors.dark.countdownAmber);
      expect(dark.countdownSpent, AppColors.dark.countdownSpent);
    });
  });
}
