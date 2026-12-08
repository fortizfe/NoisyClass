import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:noisyclass/data/repositories/tilt_repository.dart';
import 'package:noisyclass/domain/models/acceleration_sample.dart';

import '../../fakes/fake_tilt_service.dart';

void main() {
  test('web, desktop: no tilt and the sensor is never opened', () async {
    final service = FakeTiltService(supported: false);
    final repository = TiltRepository(service: service);

    expect(repository.isSupported, isFalse);
    expect(await repository.samples().toList(), isEmpty);
    expect(await repository.screenRotations().toList(), isEmpty);
    expect(service.opens, 0);
  });

  test('the screen rotation of the platform, while listened to', () async {
    final service = FakeTiltService();
    final rotations = <int>[];
    final subscription = TiltRepository(service: service)
        .screenRotations()
        .listen(rotations.add);
    await pumpEventQueue();

    service.emitRotation(3);
    await pumpEventQueue();

    expect(rotations, [3]);
    await subscription.cancel();
    expect(service.isListeningToRotation, isFalse);
  });

  test('no rotation channel: the stream just ends, without errors', () async {
    final service = FakeTiltService();
    final errors = <Object>[];
    var done = false;
    TiltRepository(service: service)
        .screenRotations()
        .listen((_) {}, onError: errors.add, onDone: () => done = true);
    await pumpEventQueue();

    service.failRotation(MissingPluginException());
    await pumpEventQueue();

    expect(errors, isEmpty);
    expect(done, isTrue);
  });

  test('Android, iOS: the readings of the sensor', () async {
    final service = FakeTiltService();
    final repository = TiltRepository(service: service);
    final received = <AccelerationSample>[];
    final subscription = repository.samples().listen(received.add);
    await pumpEventQueue();

    service.emit(0, 9.8, 0, seconds: 1);
    await pumpEventQueue();

    expect(repository.isSupported, isTrue);
    expect(received.single.y, 9.8);
    await subscription.cancel();
    expect(service.isListening, isFalse);
  });

  test('no accelerometer: the stream just ends, without errors', () async {
    final service = FakeTiltService();
    final repository = TiltRepository(service: service);
    final errors = <Object>[];
    var done = false;
    repository.samples().listen(
      (_) {},
      onError: errors.add,
      onDone: () => done = true,
    );
    await pumpEventQueue();

    service.fail(PlatformException(code: 'NO_SENSOR'));
    await pumpEventQueue();

    expect(errors, isEmpty);
    expect(done, isTrue);
    expect(service.isListening, isFalse);
  });
}
