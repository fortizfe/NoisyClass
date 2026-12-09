import 'package:flutter_test/flutter_test.dart';
import 'package:noisyclass/domain/fox/fox_activity.dart';
import 'package:noisyclass/domain/fox/fox_sky.dart';
import 'package:noisyclass/domain/fox/sky_mood.dart';

/// The sky of the fox's landscape (plan 002, HU-04), on a fake clock: the
/// sun's face and the night follow the fox, the clouds drift.
void main() {
  late FoxSky sky;

  setUp(() => sky = FoxSky(faceSeconds: 0.4, nightSeconds: 3));

  /// [seconds] in 10 frames.
  bool run(
    double seconds, {
    FoxActivity activity = FoxActivity.walking,
    bool animated = true,
    double cloudRate = 0,
  }) {
    var changed = false;
    for (var i = 0; i < 10; i++) {
      changed |= sky.advance(
        seconds / 10,
        activity: activity,
        animated: animated,
        cloudRate: cloudRate,
      );
    }
    return changed;
  }

  test('starts happy, by day, clouds where they were drawn', () {
    expect(sky.weight(SkyMood.happy), 1);
    expect(sky.weight(SkyMood.sad), 0);
    expect(sky.weight(SkyMood.asleep), 0);
    expect(sky.night, 0);
    expect(sky.cloudShift, 0);
  });

  for (final (activity, mood) in [
    (FoxActivity.walking, SkyMood.happy),
    (FoxActivity.trick, SkyMood.happy),
    (FoxActivity.sad, SkyMood.sad),
    (FoxActivity.sleeping, SkyMood.asleep),
  ]) {
    test('the fox ${activity.name}: the face goes to ${mood.name} in '
        '400 ms, smoothly', () {
      run(0.2, activity: activity);
      if (mood != SkyMood.happy) {
        expect(sky.weight(mood), closeTo(0.5, 1e-9));
        expect(sky.weight(SkyMood.happy), closeTo(0.5, 1e-9));
      }
      run(0.2, activity: activity);
      expect(sky.weight(mood), closeTo(1, 1e-9));
      for (final other in SkyMood.values.where((m) => m != mood)) {
        expect(sky.weight(other), closeTo(0, 1e-9));
      }
    });
  }

  test('asleep: night comes in 3 s, and goes back from where it is', () {
    run(1.5, activity: FoxActivity.sleeping);
    expect(sky.night, closeTo(0.5, 1e-9));
    // It wakes up halfway: the night turns back from 0.5, no jump.
    run(0.3);
    expect(sky.night, closeTo(0.4, 1e-9));
    run(3);
    expect(sky.night, 0);
    run(4, activity: FoxActivity.sleeping);
    expect(sky.night, 1);
  });

  test('sad is not night: only sleeping is', () {
    run(4, activity: FoxActivity.sad);
    expect(sky.night, 0);
  });

  test('not animated (setting off or reduced motion): happy, by day, the '
      'clouds still, with the same smooth changes', () {
    run(4, activity: FoxActivity.sleeping, cloudRate: 0.1);
    expect(sky.night, 1);
    final clouds = sky.cloudShift;
    run(0.2, activity: FoxActivity.sad, animated: false, cloudRate: 0.1);
    expect(sky.weight(SkyMood.happy), closeTo(0.5, 1e-9));
    run(4, activity: FoxActivity.sad, animated: false, cloudRate: 0.1);
    expect(sky.weight(SkyMood.happy), 1);
    expect(sky.night, 0);
    expect(sky.cloudShift, clouds);
  });

  test('the clouds drift at their rate and wrap round without a jump', () {
    run(2, cloudRate: 0.1);
    expect(sky.cloudShift, closeTo(0.2, 1e-9));
    run(9, cloudRate: 0.1);
    expect(sky.cloudShift, closeTo(0.1, 1e-9));
    expect(sky.cloudShift, inInclusiveRange(0, 1));
  });

  test('advance says whether anything changed: a settled, still sky does '
      'not ask for a repaint', () {
    expect(run(1), isFalse);
    expect(run(0.1, activity: FoxActivity.sad), isTrue);
    run(1, activity: FoxActivity.sad);
    expect(run(1, activity: FoxActivity.sad), isFalse);
    expect(run(0.1, cloudRate: 0.1), isTrue);
  });

  test('nightChanged: only when the night moves', () {
    run(1, activity: FoxActivity.sad);
    expect(sky.nightChanged, isFalse);
    sky.advance(
      0.1,
      activity: FoxActivity.sleeping,
      animated: true,
      cloudRate: 0,
    );
    expect(sky.nightChanged, isTrue);
  });

  test('settle: straight to where it is going (the fox comes on screen)', () {
    sky.settle(activity: FoxActivity.sleeping, animated: true);
    expect(sky.weight(SkyMood.asleep), 1);
    expect(sky.weight(SkyMood.happy), 0);
    expect(sky.night, 1);
    sky.settle(activity: FoxActivity.sleeping, animated: false);
    expect(sky.weight(SkyMood.happy), 1);
    expect(sky.night, 0);
  });
}
