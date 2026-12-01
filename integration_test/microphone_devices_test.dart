import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:noisyclass/data/services/microphone_service.dart';

/// HU-06 T06.7: the real `record` plugin lists the input devices on this
/// platform without asking for the permission or failing, and the app
/// offers a choice everywhere but iOS (where the system routes the input).
/// The list goes to the log for the PR (where to choose and where not).
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('lists the microphones of this platform', (tester) async {
    final microphone = MicrophoneService();
    addTearDown(microphone.dispose);

    final devices = await microphone.listInputDevices();

    expect(
      microphone.canChooseInputDevice,
      kIsWeb || defaultTargetPlatform != TargetPlatform.iOS,
    );
    expect(
      devices.map((device) => device.id).toSet(),
      hasLength(devices.length),
    );
    final listed = devices.map(
      (device) =>
          '[${device.id}] ${device.label} '
          '(${device.kind.name}, ${device.position?.name})',
    );
    // ignore: avoid_print, the device list is the evidence of the test.
    print(
      'NOISYCLASS_DEVICES ${kIsWeb ? 'web' : defaultTargetPlatform.name} '
      'choose=${microphone.canChooseInputDevice} ${listed.join(' | ')}',
    );
  });
}
