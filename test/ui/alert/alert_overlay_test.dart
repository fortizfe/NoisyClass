import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/data/repositories/alert_sound_repository.dart';
import 'package:noisyclass/data/repositories/settings_repository.dart';
import 'package:noisyclass/domain/models/alert_sound.dart';
import 'package:noisyclass/domain/models/app_settings.dart';
import 'package:noisyclass/ui/alert/view_models/alert_view_model.dart';
import 'package:noisyclass/ui/alert/widgets/alert_overlay.dart';
import 'package:noisyclass/ui/core/theme/motion_tokens.dart';
import 'package:noisyclass/ui/core/widgets/glass_surface.dart';
import 'package:noisyclass/ui/listening/view_models/listening_view_model.dart';
import 'package:noisyclass/ui/playground/view_models/playground_view_model.dart';

import '../../fakes/fake_alert_sound_player.dart';
import '../../fakes/fake_clock.dart';
import '../../fakes/fake_microphone_service.dart';
import '../../fakes/pcm.dart';
import '../../helpers/ball_settings.dart';
import '../../helpers/pump_app.dart';

const _english = ['Shhh!', 'Too noisy!', 'Quiet, please!'];
const _spanish = ['¡Shhh!', '¡Demasiado ruido!', '¡Bajad la voz!'];

void main() {
  late FakeMicrophoneService microphone;
  late FakeClock clock;
  late SettingsRepository settings;
  ListeningViewModel? listeningCreated;
  PlaygroundViewModel? playgroundCreated;
  AlertViewModel? alertCreated;

  // Created inside the test body: their streams live in its fake-async zone.
  ListeningViewModel listening() =>
      listeningCreated ??= listeningViewModel(microphone);
  PlaygroundViewModel playground() => playgroundCreated ??= playgroundViewModel(
    listening(),
    settings: settings,
  );
  AlertViewModel alert() => alertCreated ??= AlertViewModel(
    listening: listening(),
    settings: settings,
    playground: playground(),
    sounds: AlertSoundRepository(player: FakeAlertSoundPlayer()),
    random: math.Random(3),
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
    debugDefaultTargetPlatformOverride = null;
  });

  Future<void> pumpOverlay(
    WidgetTester tester, {
    Size size = compactSize,
    double textScale = 1,
    bool disableAnimations = false,
    Locale locale = const Locale('en'),
  }) async {
    await listening().start();
    await pumpApp(
      tester,
      Scaffold(body: AlertOverlay(viewModel: alert())),
      listening: listening(),
      playground: playground(),
      size: size,
      textScale: textScale,
      disableAnimations: disableAnimations,
      locale: locale,
    );
  }

  /// Loud samples every 0.1 s (of the fake clock) until an alert fires.
  Future<void> fireAlert(WidgetTester tester) async {
    final serial = alert().alertSerial;
    while (alert().alertSerial == serial) {
      clock.advance(0.1);
      microphone.emit(loudPcm(rms: 0.3));
      await tester.pump();
    }
    // The frame that shows it.
    await tester.pump();
  }

  Finder message(List<String> texts) => find.byWidgetPredicate(
    (widget) => widget is Text && texts.contains(widget.data),
  );

  /// The capsule is at full size and fully there (not entering or leaving).
  bool fullyShown(WidgetTester tester) {
    final glass = find.byType(GlassSurface);
    final scale = tester
        .widget<Transform>(
          find.ancestor(of: glass, matching: find.byType(Transform)).first,
        )
        .transform
        .getMaxScaleOnAxis();
    return tester.widget<GlassSurface>(glass).presence == 1 &&
        (scale - 1).abs() < 1e-3;
  }

  String shownMessage(WidgetTester tester) =>
      tester.widget<Text>(message(_english + _spanish)).data!;

  testWidgets('nothing on screen until an alert', (tester) async {
    await pumpOverlay(tester);
    expect(message(_english), findsNothing);
  });

  testWidgets('a message of the active language for ~2 s, then it goes', (
    tester,
  ) async {
    await pumpOverlay(tester);
    await fireAlert(tester);
    expect(message(_english), findsOneWidget);

    await tester.pump(MotionTokens.alertMessage - const Duration(seconds: 1));
    await tester.pump(const Duration(milliseconds: 900));
    expect(message(_english), findsOneWidget, reason: 'still at 1.9 s');

    // Leaves right after 2 s: gone well before 2.5 s, and no more frames.
    const step = Duration(milliseconds: 20);
    final frames = await tester.pumpAndSettle(step);
    expect(step * frames, lessThan(const Duration(milliseconds: 600)));
    expect(message(_english), findsNothing);
  });

  testWidgets('in Spanish', (tester) async {
    await pumpOverlay(tester, locale: const Locale('es'));
    await fireAlert(tester);
    expect(message(_spanish), findsOneWidget);
  });

  testWidgets('enters growing with a spring, not from nothing', (tester) async {
    await pumpOverlay(tester);
    await fireAlert(tester);
    await tester.pump(const Duration(milliseconds: 30));
    final early = tester.getRect(message(_english));
    await tester.pump(const Duration(milliseconds: 1000));
    final settled = tester.getRect(message(_english));
    expect(early.width, lessThan(settled.width));
    expect(
      early.width,
      greaterThan(settled.width * MotionTokens.alertInScale * 0.95),
    );
    expect(early.center.dx, closeTo(settled.center.dx, 0.5));
  });

  testWidgets('leaves with ease-out: most of the fade happens early', (
    tester,
  ) async {
    await pumpOverlay(tester);
    await fireAlert(tester);
    double presence() =>
        tester.widget<GlassSurface>(find.byType(GlassSurface)).presence;
    await tester.pump(MotionTokens.alertMessage);
    // Frame by frame until the exit has started.
    while (presence() == 1) {
      await tester.pump(const Duration(milliseconds: 1));
    }
    await tester.pump(MotionTokens.alertOut ~/ 2);
    // Half the time gone: the strong ease-out has faded ~95 % (ease-in
    // would be at ~32 %).
    expect(presence(), lessThan(0.3));
  });

  testWidgets('reduced motion: only a fade, no scale', (tester) async {
    await pumpOverlay(tester, disableAnimations: true);
    await fireAlert(tester);
    await tester.pump(const Duration(milliseconds: 30));
    final early = tester.getRect(message(_english));
    await tester.pump(const Duration(milliseconds: 1000));
    expect(tester.getRect(message(_english)), early);
    await tester.pumpAndSettle();
    expect(message(_english), findsNothing);
  });

  testWidgets('the system "remove animations" setting: still ~2 s on screen', (
    tester,
  ) async {
    // The platform flag makes Flutter run animations at 5 % of their time:
    // the time the message stays is not an animation.
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await pumpOverlay(tester, disableAnimations: true);
    await fireAlert(tester);
    for (var i = 0; i < 19; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(message(_english), findsOneWidget);
    await tester.pumpAndSettle();
    expect(message(_english), findsNothing);
  });

  testWidgets('another alert while it is shown: it stays, no exit and entry', (
    tester,
  ) async {
    await settings.update(
      const AppSettings(sustainSeconds: 0.5, cooldownSeconds: 0),
    );
    await pumpOverlay(tester);
    await fireAlert(tester);
    await tester.pump(const Duration(milliseconds: 1500));
    expect(fullyShown(tester), isTrue);

    // The new message takes its place, at full size and opacity throughout.
    await fireAlert(tester);
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 30));
      expect(fullyShown(tester), isTrue);
    }
    // The 2 s count again from the new alert.
    await tester.pump(const Duration(milliseconds: 1500));
    expect(message(_english), findsOneWidget);
  });

  testWidgets('an alert in the frame the exit starts keeps the message', (
    tester,
  ) async {
    // No pause and 2 s sustained: with steady noise the next alert comes
    // exactly when the message starts to leave. (No sound: it would make
    // the alert deaf while it plays, HU-04.)
    await settings.update(
      const AppSettings(cooldownSeconds: 0, alertSound: AlertSound.none),
    );
    await pumpOverlay(tester);
    await fireAlert(tester);
    await tester.pump(MotionTokens.alertMessage);
    // The hold ends in this frame and the exit starts (still at 0).
    await tester.pump(const Duration(milliseconds: 1));
    final serial = alert().alertSerial;
    clock.advance(2);
    microphone.emit(loudPcm(rms: 0.3));
    await tester.pump();
    expect(alert().alertSerial, serial + 1);

    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 500));
    expect(message(_english), findsOneWidget);
  });

  group('screen readers', () {
    testWidgets('the message is in a live region', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpOverlay(tester);
      await fireAlert(tester);
      final text = shownMessage(tester);
      SemanticsNode? node = tester.getSemantics(find.text(text));
      var live = false;
      for (; node != null; node = node.parent) {
        if (node.flagsCollection.isLiveRegion) live = true;
      }
      expect(live, isTrue);
      handle.dispose();
    });

    testWidgets('macOS: announced as an assertive alert, each time', (
      tester,
    ) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
      await settings.update(
        const AppSettings(sustainSeconds: 0.5, cooldownSeconds: 0),
      );
      await pumpOverlay(tester);
      await fireAlert(tester);
      await tester.pump();
      final first = tester.takeAnnouncements();
      expect(first, hasLength(1));
      expect(first.single.message, shownMessage(tester));
      expect(first.single.assertiveness, Assertiveness.assertive);

      await fireAlert(tester);
      await tester.pump();
      expect(tester.takeAnnouncements(), hasLength(1));
      debugDefaultTargetPlatformOverride = null;
    });
  });

  group('layouts', () {
    testWidgets('compact, text at 200 %: every message fits, uncut', (
      tester,
    ) async {
      await settings.update(
        const AppSettings(sustainSeconds: 0.5, cooldownSeconds: 0),
      );
      await pumpOverlay(tester, locale: const Locale('es'), textScale: 2);
      final screen = Offset.zero & compactSize;
      final seen = <String>{};
      while (seen.length < _spanish.length) {
        await fireAlert(tester);
        await tester.pump(const Duration(milliseconds: 1000));
        final text = shownMessage(tester);
        seen.add(text);
        final rect = tester.getRect(find.text(text));
        expect(screen.contains(rect.topLeft), isTrue, reason: text);
        expect(screen.contains(rect.bottomRight), isTrue, reason: text);
        final paragraph = tester.renderObject<RenderParagraph>(find.text(text));
        expect(paragraph.didExceedMaxLines, isFalse, reason: text);
        expect(tester.takeException(), isNull);
      }
    });

    testWidgets('expanded: big enough to read from the back of the room', (
      tester,
    ) async {
      await pumpOverlay(tester, size: expandedSize);
      await fireAlert(tester);
      final text = tester.widget<Text>(message(_english));
      expect(text.style!.fontSize, greaterThanOrEqualTo(72));
    });

    testWidgets('compact: the alert text style, w800', (tester) async {
      await pumpOverlay(tester);
      await fireAlert(tester);
      final text = tester.widget<Text>(message(_english));
      expect(text.style!.fontSize, 44);
      expect(text.style!.fontWeight, FontWeight.w800);
    });
  });

  testWidgets('touches go through to the balls', (tester) async {
    await pumpOverlay(tester);
    await fireAlert(tester);
    final hit = tester.hitTestOnBinding(tester.getCenter(message(_english)));
    expect(hit.path.any((entry) => entry.target is RenderParagraph), isFalse);
  });
}
