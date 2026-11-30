import 'package:flutter_test/flutter_test.dart';
import 'package:noisyclass/data/repositories/noise_level_repository.dart';
import 'package:noisyclass/domain/models/microphone_exception.dart';
import 'package:noisyclass/domain/models/microphone_failure.dart';
import 'package:noisyclass/domain/models/microphone_loss.dart';

import '../../fakes/fake_microphone_service.dart';
import '../../fakes/pcm.dart';

Matcher _failsWith(MicrophoneFailure failure) => throwsA(
  isA<MicrophoneException>().having((e) => e.failure, 'failure', failure),
);

void main() {
  late FakeMicrophoneService microphone;
  late NoiseLevelRepository repository;

  setUp(() {
    microphone = FakeMicrophoneService();
    repository = NoiseLevelRepository(microphone: microphone);
  });

  test('unsupported capture fails before asking for permission', () async {
    microphone.supported = false;
    await expectLater(
      repository.start(),
      _failsWith(MicrophoneFailure.unsupported),
    );
    expect(microphone.permissionRequests, 0);
    expect(microphone.startCalls, 0);
  });

  test('a denied permission fails without opening the microphone', () async {
    microphone.permissionGranted = false;
    await expectLater(repository.start(), _failsWith(MicrophoneFailure.denied));
    expect(microphone.startCalls, 0);
  });

  test('no input device fails with noMicrophone', () async {
    microphone.deviceAvailable = false;
    await expectLater(
      repository.start(),
      _failsWith(MicrophoneFailure.noMicrophone),
    );
    expect(microphone.startCalls, 0);
  });

  test('a failing start is rethrown as is', () async {
    microphone.startError = const MicrophoneException(MicrophoneFailure.denied);
    await expectLater(repository.start(), _failsWith(MicrophoneFailure.denied));
  });

  test(
    'turns PCM chunks into a rising level and silence into a falling one',
    () async {
      final levels = <double>[];
      (await repository.start()).listen(levels.add);

      microphone
        ..emit(loudPcm())
        ..emit(loudPcm());
      await pumpEventQueue();
      expect(levels, hasLength(2));
      expect(levels.last, greaterThan(levels.first));
      expect(levels.first, greaterThan(0));

      microphone.emit(silentPcm());
      await pumpEventQueue();
      expect(levels.last, lessThan(levels[1]));
    },
  );

  test('every start begins again from 0', () async {
    final first = <double>[];
    (await repository.start()).listen(first.add);
    microphone.emit(loudPcm());
    await pumpEventQueue();
    await repository.stop();

    final second = <double>[];
    (await repository.start()).listen(second.add);
    microphone.emit(silentPcm());
    await pumpEventQueue();

    expect(second.single, 0);
  });

  test('stop releases the microphone', () async {
    await repository.start();
    await repository.stop();
    expect(microphone.isCapturing, isFalse);
    expect(microphone.stopCalls, 1);
  });

  test('onLost forwards why the platform ended the capture', () async {
    final lost = <MicrophoneLoss>[];
    repository.onLost.listen(lost.add);
    await repository.start();
    await microphone.loseMicrophone(loss: MicrophoneLoss.interrupted);
    await pumpEventQueue();
    expect(lost, [MicrophoneLoss.interrupted]);
  });

  test('isSupported asks without requesting the permission', () async {
    microphone.supported = false;
    expect(await repository.isSupported(), isFalse);
    expect(microphone.permissionRequests, 0);
  });
}
