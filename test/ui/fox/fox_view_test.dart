import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/data/repositories/settings_repository.dart';
import 'package:noisyclass/domain/fox/fox_activity.dart';
import 'package:noisyclass/domain/models/app_settings.dart';
import 'package:noisyclass/domain/models/ball_theme_id.dart';
import 'package:noisyclass/ui/alert/view_models/alert_view_model.dart';
import 'package:noisyclass/ui/fox/view_models/fox_view_model.dart';
import 'package:noisyclass/ui/fox/widgets/fox_view.dart';
import 'package:noisyclass/ui/listening/view_models/listening_view_model.dart';
import 'package:noisyclass/ui/main/widgets/main_screen.dart';
import 'package:noisyclass/ui/playground/view_models/playground_view_model.dart';
import 'package:noisyclass/ui/playground/widgets/playground_view.dart';

import '../../fakes/fake_microphone_service.dart';
import '../../helpers/pump_app.dart';

/// The fox theme on the main screen (HU-13).
void main() {
  late FakeMicrophoneService microphone;
  late SettingsRepository settings;
  ListeningViewModel? listening;
  PlaygroundViewModel? playground;
  AlertViewModel? alert;
  FoxViewModel? fox;

  setUp(() {
    microphone = FakeMicrophoneService();
    settings = SettingsRepository(
      initial: const AppSettings(themeId: BallThemeId.fox),
    );
    listening = null;
  });

  tearDown(() {
    fox?.dispose();
    alert?.dispose();
    playground?.dispose();
    listening?.dispose();
  });

  /// The main screen, listening, with the fox. The fox never stops moving,
  /// so the tests pump a time instead of settling.
  Future<void> pumpMain(
    WidgetTester tester, {
    Size size = compactSize,
    Brightness brightness = Brightness.light,
    Locale locale = const Locale('en'),
    double textScale = 1,
    bool disableAnimations = false,
  }) async {
    final listen = listening = listeningViewModel(
      microphone,
      settings: settings,
    );
    await listen.start();
    final balls = playground = playgroundViewModel(listen, settings: settings);
    final alerts = alert = alertViewModel(listen, balls, settings);
    await pumpApp(
      tester,
      const MainScreen(),
      listening: listen,
      playground: balls,
      alert: alerts,
      settings: settings,
      fox: fox = FoxViewModel(
        listening: listen,
        alert: alerts,
        random: math.Random(1),
      ),
      size: size,
      brightness: brightness,
      locale: locale,
      textScale: textScale,
      disableAnimations: disableAnimations,
    );
    await tester.pump(const Duration(milliseconds: 300));
  }

  testWidgets('the play area shows the fox, not the balls', (tester) async {
    await pumpMain(tester);
    expect(find.byType(FoxView), findsOneWidget);
    expect(find.byType(PlaygroundView), findsNothing);
  });

  testWidgets('it walks: frames keep coming', (tester) async {
    await pumpMain(tester);
    final before = fox!.frame.value;
    final x = fox!.foxRect.left;
    await tester.pump(const Duration(milliseconds: 500));
    expect(fox!.frame.value, greaterThan(before));
    expect(fox!.foxRect.left, isNot(x));
  });

  testWidgets('a tap on the fox makes it do a trick; elsewhere, nothing', (
    tester,
  ) async {
    await pumpMain(tester, size: expandedSize);
    final area = tester.getTopLeft(find.byType(FoxView));
    await tester.tapAt(area + const Offset(4, 4));
    await tester.pump();
    expect(fox!.activity, FoxActivity.walking);
    await tester.tapAt(area + fox!.foxRect.center);
    await tester.pump();
    expect(fox!.activity, FoxActivity.trick);
  });

  testWidgets('another theme brings the balls back', (tester) async {
    await pumpMain(tester);
    await settings.update(
      settings.settings.copyWith(themeId: BallThemeId.eyes),
    );
    // The cross-fade, then the fox is gone.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump();
    expect(find.byType(FoxView), findsNothing);
    expect(find.byType(PlaygroundView), findsOneWidget);
  });

  testWidgets('screen readers: one decorative node that points to the '
      'meter (ES and EN)', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpMain(tester);
    expect(find.bySemanticsLabel(RegExp('little fox.*meter')), findsOneWidget);
    handle.dispose();
  });

  testWidgets('Spanish label', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpMain(tester, locale: const Locale('es'));
    expect(find.bySemanticsLabel(RegExp('zorrito.*medidor')), findsOneWidget);
    handle.dispose();
  });

  for (final size in [compactSize, expandedSize, const Size(932, 430)]) {
    testWidgets('$size: the fox stays inside its area', (tester) async {
      await pumpMain(tester, size: size);
      final area = tester.getRect(find.byType(FoxView));
      for (var i = 0; i < 20; i++) {
        await tester.pump(const Duration(milliseconds: 500));
        final rect = fox!.foxRect.shift(area.topLeft);
        expect(rect.left, greaterThanOrEqualTo(area.left - 0.5));
        expect(rect.right, lessThanOrEqualTo(area.right + 0.5));
        expect(rect.bottom, closeTo(area.bottom, 0.5));
      }
      expect(tester.takeException(), isNull);
    });
  }

  for (final size in [compactSize, expandedSize]) {
    for (final brightness in Brightness.values) {
      testWidgets('$size, ${brightness.name}: meets the a11y guidelines', (
        tester,
      ) async {
        final handle = tester.ensureSemantics();
        await pumpMain(tester, size: size, brightness: brightness);
        await expectAccessibilityGuidelines(tester);
        handle.dispose();
      });
    }
  }

  testWidgets('reduced motion: no hops', (tester) async {
    await pumpMain(tester, disableAnimations: true);
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
      expect(fox!.pose.lift, 0);
    }
  });
}
