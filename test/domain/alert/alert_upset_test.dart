import 'package:flutter_test/flutter_test.dart';
import 'package:noisyclass/domain/alert/alert_upset.dart';

void main() {
  late AlertUpset upset;

  setUp(() => upset = AlertUpset());

  /// [seconds] in steps of 0.1 s with the level [over] the threshold or not.
  void run(
    double seconds, {
    required bool over,
    bool alertEnabled = true,
    bool listening = true,
  }) {
    for (var i = 0; i < (seconds * 10).round(); i++) {
      upset.update(
        0.1,
        over: over,
        alertEnabled: alertEnabled,
        listening: listening,
      );
    }
  }

  test('calm until an alert fires, however long the noise lasts', () {
    run(30, over: true);
    expect(upset.isUpset, isFalse);
  });

  test(
    'an alert makes it upset, and it stays upset while the level is over',
    () {
      upset.alertFired();
      expect(upset.isUpset, isTrue);
      run(60, over: true);
      expect(upset.isUpset, isTrue);
    },
  );

  test('1 s in a row under the threshold makes it calm again', () {
    upset.alertFired();
    run(0.9, over: false);
    expect(upset.isUpset, isTrue);
    run(0.1, over: false);
    expect(upset.isUpset, isFalse);
  });

  test('back over the threshold before the second: still upset, the second '
      'starts again', () {
    upset.alertFired();
    run(0.8, over: false);
    run(0.1, over: true);
    run(0.8, over: false);
    expect(upset.isUpset, isTrue);
    run(0.2, over: false);
    expect(upset.isUpset, isFalse);
  });

  test('with the alert off it is never upset, and turning it off ends '
      'it', () {
    upset
      ..alertFired()
      ..update(0.1, over: true, alertEnabled: false, listening: true);
    expect(upset.isUpset, isFalse);
  });

  test('not listening ends it (the microphone stops)', () {
    upset
      ..alertFired()
      ..update(0.1, over: true, alertEnabled: true, listening: false);
    expect(upset.isUpset, isFalse);
  });

  test('a new alert while upset keeps it upset and restarts the second', () {
    upset.alertFired();
    run(0.9, over: false);
    upset.alertFired();
    run(0.9, over: false);
    expect(upset.isUpset, isTrue);
  });

  test('reset: calm at once', () {
    upset
      ..alertFired()
      ..reset();
    expect(upset.isUpset, isFalse);
  });
}
