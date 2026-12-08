import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/domain/models/listening_status.dart';
import 'package:noisyclass/ui/classroom/view_models/classroom_mode_view_model.dart';
import 'package:noisyclass/ui/core/widgets/labeled_control_button.dart';
import 'package:noisyclass/ui/listening/view_models/listening_view_model.dart';
import 'package:noisyclass/ui/main/widgets/main_controls.dart';
import 'package:noisyclass/ui/main/widgets/main_screen.dart';

import '../../fakes/fake_microphone_service.dart';
import '../../fakes/fake_screen_awake_service.dart';
import '../../helpers/pump_app.dart';

void main() {
  const message =
      "This browser or device can't keep the screen on, so it may turn off "
      'while listening.';

  late FakeScreenAwakeService awake;
  ListeningViewModel? listening;
  ClassroomModeViewModel? classroom;

  setUp(() {
    awake = FakeScreenAwakeService()..canKeepOn = false;
    listening = null;
    classroom = null;
  });

  tearDown(() {
    classroom?.dispose();
    listening?.dispose();
  });

  Future<void> pumpMain(
    WidgetTester tester, {
    Size size = compactSize,
    Locale locale = const Locale('en'),
    Brightness brightness = Brightness.light,
  }) async {
    final listen = listening = listeningViewModel(FakeMicrophoneService());
    await listen.start();
    await pumpApp(
      tester,
      const MainScreen(),
      listening: listen,
      classroom: classroom = classroomViewModel(listen, screenAwake: awake),
      size: size,
      locale: locale,
      brightness: brightness,
    );
    // The snack bar's entrance only: settling would wait for the balls to
    // rest, past the time the notice stays.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
  }

  for (final size in [compactSize, expandedSize]) {
    testWidgets('never covers the controls at $size: the microphone can be '
        'switched off while it shows', (tester) async {
      await pumpMain(tester, size: size);
      expect(find.text(message), findsOneWidget);

      final notice = tester.getRect(
        find
            .descendant(
              of: find.byType(SnackBar),
              matching: find.byType(Material),
            )
            .first,
      );
      final controls = size == compactSize
          ? find.byType(MainControls)
          : find.byType(LabeledControlButton);
      for (final control in controls.evaluate()) {
        expect(
          notice.overlaps(
            tester.getRect(find.byElementPredicate((e) => e == control)),
          ),
          isFalse,
          reason: '${control.widget}',
        );
      }
      await tester.tap(find.byIcon(Icons.mic_rounded));
      await tester.pump();
      expect(listening!.status, ListeningStatus.micOff);
    });
  }

  testWidgets('says so once, in a live region', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpMain(tester);

    expect(find.text(message), findsOneWidget);
    var live = false;
    for (
      SemanticsNode? node = tester.getSemantics(find.text(message));
      node != null;
      node = node.parent
    ) {
      if (node.flagsCollection.isLiveRegion) live = true;
    }
    expect(live, isTrue);

    // Gone after a while; listening again does not repeat it.
    await tester.pump(const Duration(seconds: 10));
    await tester.pumpAndSettle();
    expect(find.text(message), findsNothing);
    await listening!.toggleMicrophone();
    await listening!.toggleMicrophone();
    await tester.pumpAndSettle();
    expect(find.text(message), findsNothing);
    handle.dispose();
  });

  testWidgets('nothing to say where the screen stays on', (tester) async {
    awake.canKeepOn = true;
    await pumpMain(tester);
    expect(find.text(message), findsNothing);
  });

  testWidgets('speaks Spanish', (tester) async {
    await pumpMain(tester, locale: const Locale('es'));
    expect(
      find.text(
        'Este navegador o dispositivo no puede mantener la pantalla '
        'encendida: puede apagarse mientras escucha.',
      ),
      findsOneWidget,
    );
  });

  testWidgets(
    'macOS, iOS, Windows, Linux: also announced to the screen reader',
    (tester) async {
      await pumpMain(tester);
      final announcements = tester.takeAnnouncements();
      expect(announcements.map((a) => a.message), contains(message));
    },
    variant: const TargetPlatformVariant({
      TargetPlatform.macOS,
      TargetPlatform.iOS,
      TargetPlatform.windows,
      TargetPlatform.linux,
    }),
  );

  for (final size in [compactSize, expandedSize]) {
    for (final brightness in Brightness.values) {
      testWidgets('meets the a11y guidelines at $size in ${brightness.name}', (
        tester,
      ) async {
        final handle = tester.ensureSemantics();
        await pumpMain(tester, size: size, brightness: brightness);
        expect(find.text(message), findsOneWidget);
        await expectAccessibilityGuidelines(tester);
        handle.dispose();
      });
    }
  }
}
