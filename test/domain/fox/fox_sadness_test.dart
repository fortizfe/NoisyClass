import 'package:flutter_test/flutter_test.dart';
import 'package:noisyclass/domain/fox/fox_sadness.dart';

void main() {
  late FoxSadness sadness;

  setUp(() => sadness = FoxSadness());

  /// [seconds] in steps of 0.1 s with the level [over] the threshold or not.
  void run(
    double seconds, {
    required bool over,
    bool alertEnabled = true,
    bool listening = true,
  }) {
    for (var i = 0; i < (seconds * 10).round(); i++) {
      sadness.update(
        0.1,
        over: over,
        alertEnabled: alertEnabled,
        listening: listening,
      );
    }
  }

  test('happy until an alert fires, however long the noise lasts', () {
    run(30, over: true);
    expect(sadness.isSad, isFalse);
  });

  test('an alert makes it sad, and it stays sad while the level is over', () {
    sadness.alertFired();
    expect(sadness.isSad, isTrue);
    run(60, over: true);
    expect(sadness.isSad, isTrue);
  });

  test('1 s in a row under the threshold makes it happy again', () {
    sadness.alertFired();
    run(0.9, over: false);
    expect(sadness.isSad, isTrue);
    run(0.1, over: false);
    expect(sadness.isSad, isFalse);
  });

  test('back over the threshold before the second: still sad, the second '
      'starts again', () {
    sadness.alertFired();
    run(0.8, over: false);
    run(0.1, over: true);
    run(0.8, over: false);
    expect(sadness.isSad, isTrue);
    run(0.2, over: false);
    expect(sadness.isSad, isFalse);
  });

  test('with the alert off it is never sad, and turning it off ends the '
      'sadness', () {
    sadness
      ..alertFired()
      ..update(0.1, over: true, alertEnabled: false, listening: true);
    expect(sadness.isSad, isFalse);
  });

  test('not listening ends the sadness (the fox falls asleep)', () {
    sadness
      ..alertFired()
      ..update(0.1, over: true, alertEnabled: true, listening: false);
    expect(sadness.isSad, isFalse);
  });

  test('a new alert while sad keeps it sad and restarts the second', () {
    sadness.alertFired();
    run(0.9, over: false);
    sadness.alertFired();
    run(0.9, over: false);
    expect(sadness.isSad, isTrue);
  });

  test('reset: happy at once', () {
    sadness
      ..alertFired()
      ..reset();
    expect(sadness.isSad, isFalse);
  });
}
