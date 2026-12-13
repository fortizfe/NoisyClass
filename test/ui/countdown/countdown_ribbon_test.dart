import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/data/repositories/settings_repository.dart';
import 'package:noisyclass/domain/countdown/countdown_phase.dart';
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
            CountdownRibbon(expanded: expanded),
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

  testWidgets('the phases: amber at 05:00, red at 02:00, grey at 00:00', (
    tester,
  ) async {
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

    test('lerp reaches the dark countdown colours', () {
      final dark = AppColors.light.lerp(AppColors.dark, 1);
      expect(dark.countdownGreen, AppColors.dark.countdownGreen);
      expect(dark.countdownAmber, AppColors.dark.countdownAmber);
      expect(dark.countdownSpent, AppColors.dark.countdownSpent);
    });
  });
}
