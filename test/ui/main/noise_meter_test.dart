import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/domain/models/listening_status.dart';
import 'package:noisyclass/ui/main/widgets/noise_meter.dart';

import '../../fakes/fake_microphone_service.dart';
import '../../helpers/pump_app.dart';

/// The meter and the alert share one rule (HU-03, PR #5 review): over the
/// threshold is the number shown above it.
void main() {
  Future<void> pumpMeter(WidgetTester tester, double level) async {
    final listening = listeningViewModel(FakeMicrophoneService());
    addTearDown(listening.dispose);
    await pumpApp(
      tester,
      Scaffold(
        body: NoiseMeter(
          status: ListeningStatus.listening,
          level: ValueNotifier<double>(level),
          threshold: 60,
          alertEnabled: true,
          builder: (context, value) => Text('$value'),
        ),
      ),
      listening: listening,
    );
  }

  testWidgets('60.4 with threshold 60: shows 60, not over', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpMeter(tester, 60.4);
    expect(find.bySemanticsLabel('Noise level: 60 out of 100'), findsOneWidget);
    expect(NoiseMeter.isOver(60, threshold: 60, alertEnabled: true), isFalse);
    handle.dispose();
  });

  testWidgets('60.5 with threshold 60: shows 61, over', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpMeter(tester, 60.5);
    expect(
      find.bySemanticsLabel('Noise level: 61 out of 100, above the threshold'),
      findsOneWidget,
    );
    handle.dispose();
  });
}
