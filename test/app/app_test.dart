import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/app/app.dart';
import 'package:noisyclass/ui/main/widgets/main_screen.dart';
import 'package:noisyclass/ui/start/widgets/start_screen.dart';

import '../fakes/fake_microphone_service.dart';

void main() {
  testWidgets('opens on the start screen and moves to the meter when granted', (
    tester,
  ) async {
    final microphone = FakeMicrophoneService();
    await tester.pumpWidget(App(microphone: microphone));
    await tester.pumpAndSettle();

    expect(find.byType(StartScreen), findsOneWidget);
    expect(microphone.permissionRequests, 0);

    await tester.tap(find.text('Start listening'));
    await tester.pumpAndSettle();

    expect(find.byType(MainScreen), findsOneWidget);
    expect(find.byType(StartScreen), findsNothing);
  });

  testWidgets('stays on the start screen when the permission is denied', (
    tester,
  ) async {
    final microphone = FakeMicrophoneService()..permissionGranted = false;
    await tester.pumpWidget(App(microphone: microphone));
    await tester.tap(find.text('Start listening'));
    await tester.pumpAndSettle();
    expect(find.byType(StartScreen), findsOneWidget);
  });

  testWidgets('releases the microphone when the app goes away', (tester) async {
    final microphone = FakeMicrophoneService();
    await tester.pumpWidget(App(microphone: microphone));
    await tester.tap(find.text('Start listening'));
    await tester.pumpAndSettle();

    await tester.pumpWidget(const SizedBox());
    await tester.pumpAndSettle();
    expect(microphone.disposed, isTrue);
  });

  testWidgets('speaks the system language: Spanish', (tester) async {
    tester.platformDispatcher.localesTestValue = const [Locale('es', 'ES')];
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);
    await tester.pumpWidget(App(microphone: FakeMicrophoneService()));
    expect(find.text('Empezar a escuchar'), findsOneWidget);
  });

  testWidgets('falls back to English for any other language', (tester) async {
    tester.platformDispatcher.localesTestValue = const [Locale('fr', 'FR')];
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);
    await tester.pumpWidget(App(microphone: FakeMicrophoneService()));
    expect(find.text('Start listening'), findsOneWidget);
  });
}
