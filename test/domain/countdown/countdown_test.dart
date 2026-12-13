import 'package:flutter_test/flutter_test.dart';
import 'package:noisyclass/domain/countdown/countdown.dart';
import 'package:noisyclass/domain/countdown/countdown_phase.dart';
import 'package:noisyclass/domain/countdown/countdown_status.dart';

/// The countdown's rule (plan 012, HU-01): instants passed by hand, in
/// seconds of any clock, so nothing waits.
void main() {
  Countdown tenMinutes() => Countdown(durationSeconds: 600);

  test('10 segments', () {
    expect(Countdown.segments, 10);
  });

  group('applyDuration (plan 012, HU-02)', () {
    test('stopped: a new duration, still stopped and full', () {
      final countdown = tenMinutes();
      expect(countdown.applyDuration(90), isTrue);
      expect(countdown.status, CountdownStatus.stopped);
      expect(countdown.durationSeconds, 90);
      expect(countdown.remainingSeconds(0), 90);
      expect(countdown.remainingFraction(0), 1);
    });

    test('paused: stopped with the new duration, full', () {
      final countdown = tenMinutes()
        ..start(0)
        ..pause(30);
      expect(countdown.applyDuration(90), isTrue);
      expect(countdown.status, CountdownStatus.stopped);
      expect(countdown.remainingSeconds(30), 90);
      countdown.start(100);
      expect(countdown.remainingSeconds(100), 90, reason: 'not the paused');
    });

    test('finished: the same duration stops it again, full', () {
      final countdown = tenMinutes()
        ..start(0)
        ..update(600);
      expect(countdown.applyDuration(600), isTrue);
      expect(countdown.status, CountdownStatus.stopped);
      expect(countdown.remainingSeconds(700), 600);
    });

    test('running: ignored, keeps running with the old duration', () {
      final countdown = tenMinutes()..start(0);
      expect(countdown.applyDuration(90), isFalse);
      expect(countdown.status, CountdownStatus.running);
      expect(countdown.durationSeconds, 600);
      expect(countdown.remainingSeconds(100), 500);
    });

    test('clamped to 1:00–99:59', () {
      final countdown = tenMinutes()..applyDuration(10);
      expect(countdown.durationSeconds, 60);
      countdown.applyDuration(6000);
      expect(countdown.durationSeconds, 5999);
    });
  });

  test('the constructor clamps to 1:00–99:59 too', () {
    expect(Countdown(durationSeconds: 0).durationSeconds, 60);
    expect(Countdown(durationSeconds: 10000).durationSeconds, 5999);
  });

  test('99:59 keeps the same percentages (plan 012, HU-02)', () {
    final countdown = Countdown(durationSeconds: 5999)..start(0);
    expect(countdown.remainingFraction(0), 1);
    expect([
      for (var i = 0; i < Countdown.segments; i++)
        Countdown.segmentFill(i, countdown.remainingFraction(0)),
    ], List.filled(10, 1));
    expect(countdown.remainingFraction(5999 - 2999.5), closeTo(0.5, 1e-3));
    CountdownPhase at(int seconds) =>
        Countdown.phaseOf(seconds, 5999, CountdownStatus.running);
    expect(at(3000), CountdownPhase.plenty);
    expect(at(2999), CountdownPhase.half);
    expect(at(1200), CountdownPhase.half);
    expect(at(1199), CountdownPhase.last);
  });

  group('states', () {
    test('a new countdown is stopped with the full duration', () {
      final countdown = tenMinutes();
      expect(countdown.status, CountdownStatus.stopped);
      expect(countdown.remainingSeconds(1000), 600);
      expect(countdown.remainingFraction(1000), 1);
    });

    test('start runs from the full duration', () {
      final countdown = tenMinutes()..start(100);
      expect(countdown.status, CountdownStatus.running);
      expect(countdown.remainingSeconds(100), 600);
      expect(countdown.remainingSeconds(310), 390);
    });

    test('start while running is ignored', () {
      final countdown = tenMinutes()
        ..start(0)
        ..start(100);
      expect(countdown.remainingSeconds(100), 500);
    });

    test('pause keeps what is left; start resumes from there', () {
      final countdown = tenMinutes()
        ..start(0)
        ..pause(210);
      expect(countdown.status, CountdownStatus.paused);
      expect(countdown.remainingSeconds(210), 390);
      expect(countdown.remainingSeconds(5000), 390, reason: 'frozen');
      countdown.start(5000);
      expect(countdown.status, CountdownStatus.running);
      expect(countdown.remainingSeconds(5090), 300);
    });

    test('pause is ignored unless running', () {
      final stopped = tenMinutes()..pause(10);
      expect(stopped.status, CountdownStatus.stopped);
      final paused = tenMinutes()
        ..start(0)
        ..pause(10)
        ..pause(50);
      expect(paused.remainingSeconds(50), 590);
    });

    test('reset from any state: stopped, full duration', () {
      for (final setUp in <void Function(Countdown)>[
        (c) {},
        (c) => c.start(0),
        (c) => c
          ..start(0)
          ..pause(30),
        (c) => c
          ..start(0)
          ..update(600),
      ]) {
        final countdown = tenMinutes();
        setUp(countdown);
        countdown.reset();
        expect(countdown.status, CountdownStatus.stopped);
        expect(countdown.remainingSeconds(9999), 600);
      }
    });

    test('update ends exactly at 0, not before: the pulse (HU-03)', () {
      final countdown = tenMinutes()..start(0);
      expect(countdown.update(599.9), isFalse);
      expect(countdown.status, CountdownStatus.running);
      expect(countdown.update(600), isTrue);
      expect(countdown.status, CountdownStatus.ending);
      expect(countdown.remainingSeconds(700), 0);
    });

    test('update does nothing unless running', () {
      final countdown = tenMinutes()
        ..start(0)
        ..pause(10);
      expect(countdown.update(10000), isFalse);
      expect(countdown.status, CountdownStatus.paused);
    });

    test('start after finishing runs from the full duration', () {
      final countdown = tenMinutes()
        ..start(0)
        ..update(600)
        ..start(1000);
      expect(countdown.status, CountdownStatus.running);
      expect(countdown.remainingSeconds(1000), 600);
    });

    test('a clock that goes back never gives more time than there was', () {
      final countdown = tenMinutes()..start(100);
      expect(countdown.remainingSeconds(50), 600);
      expect(countdown.remainingFraction(50), 1);
    });

    test('remaining time never goes below 0', () {
      final countdown = tenMinutes()..start(0);
      expect(countdown.remainingSeconds(900), 0);
      expect(countdown.remainingFraction(900), 0);
    });
  });

  group('the end (plan 012, HU-03)', () {
    Countdown ending() => tenMinutes()
      ..start(0)
      ..update(600);

    test('15 s of pulse', () {
      expect(Countdown.endingSeconds, 15);
    });

    test('ending at 600, still ending at 614.9, finished at 615', () {
      final countdown = ending();
      expect(countdown.status, CountdownStatus.ending);
      expect(countdown.update(614.9), isFalse);
      expect(countdown.status, CountdownStatus.ending);
      expect(countdown.update(615), isTrue);
      expect(countdown.status, CountdownStatus.finished);
      expect(countdown.update(616), isFalse, reason: 'already finished');
      expect(countdown.update(10000), isFalse);
    });

    test('the 15 s count from the exact end, not from the first update', () {
      final countdown = tenMinutes()..start(0);
      expect(countdown.update(610), isTrue, reason: 'back at 610');
      expect(countdown.status, CountdownStatus.ending);
      expect(countdown.update(615), isTrue);
      expect(countdown.status, CountdownStatus.finished);
    });

    test('back from the background after the 15 s: finished at once', () {
      final countdown = tenMinutes()..start(0);
      expect(countdown.update(620), isTrue);
      expect(countdown.status, CountdownStatus.finished);
    });

    test('ending: nothing left, red', () {
      final countdown = ending();
      expect(countdown.remainingSeconds(605), 0);
      expect(countdown.remainingFraction(605), 0);
      expect(
        Countdown.phaseOf(0, 600, CountdownStatus.ending),
        CountdownPhase.last,
      );
    });

    test('ending: pause is ignored', () {
      final countdown = ending()..pause(605);
      expect(countdown.status, CountdownStatus.ending);
    });

    test('ending: start runs from the full duration', () {
      final countdown = ending()..start(605);
      expect(countdown.status, CountdownStatus.running);
      expect(countdown.remainingSeconds(605), 600);
      expect(countdown.update(1204), isFalse);
      expect(countdown.update(1205), isTrue, reason: 'a new end');
      expect(countdown.status, CountdownStatus.ending);
    });

    test('ending: reset and applyDuration stop it, full', () {
      final reset = ending()..reset();
      expect(reset.status, CountdownStatus.stopped);
      expect(reset.remainingSeconds(605), 600);
      final applied = ending();
      expect(applied.applyDuration(90), isTrue);
      expect(applied.status, CountdownStatus.stopped);
      expect(applied.remainingSeconds(605), 90);
    });

    test('a clock that goes back keeps it ending, never running', () {
      final countdown = ending();
      expect(countdown.update(605), isFalse);
      expect(countdown.update(500), isFalse);
      expect(countdown.status, CountdownStatus.ending);
      expect(countdown.remainingSeconds(500), 0);
    });

    test('isOver: ending and finished only', () {
      expect(CountdownStatus.stopped.isOver, isFalse);
      expect(CountdownStatus.running.isOver, isFalse);
      expect(CountdownStatus.paused.isOver, isFalse);
      expect(CountdownStatus.ending.isOver, isTrue);
      expect(CountdownStatus.finished.isOver, isTrue);
    });
  });

  test('the HU case: 3 min 30 s into 10:00', () {
    final countdown = tenMinutes()..start(0);
    final remaining = countdown.remainingSeconds(210);
    expect(remaining, 390);
    expect(Countdown.clockText(Countdown.wholeSeconds(remaining)), '06:30');
    final fraction = countdown.remainingFraction(210);
    expect(fraction, closeTo(0.65, 1e-9));
    final fills = [
      for (var i = 0; i < Countdown.segments; i++)
        Countdown.segmentFill(i, fraction),
    ];
    expect(fills.sublist(0, 3), [0, 0, 0]);
    expect(fills[3], closeTo(0.5, 1e-9));
    expect(fills.sublist(4), List.filled(6, 1));
    expect(
      Countdown.phaseOf(390, 600, CountdownStatus.running),
      CountdownPhase.plenty,
    );
  });

  test('wholeSeconds rounds up', () {
    expect(Countdown.wholeSeconds(600), 600);
    expect(Countdown.wholeSeconds(599.01), 600);
    expect(Countdown.wholeSeconds(0.2), 1);
    expect(Countdown.wholeSeconds(0), 0);
    expect(Countdown.wholeSeconds(-1), 0);
  });

  test('clockText is mm:ss with two digits each', () {
    expect(Countdown.clockText(600), '10:00');
    expect(Countdown.clockText(545), '09:05');
    expect(Countdown.clockText(59), '00:59');
    expect(Countdown.clockText(0), '00:00');
    expect(Countdown.clockText(605), '10:05');
  });

  test('phaseOf at the 50 % and 20 % edges of 10:00', () {
    CountdownPhase at(int seconds) =>
        Countdown.phaseOf(seconds, 600, CountdownStatus.running);
    expect(at(600), CountdownPhase.plenty);
    expect(at(301), CountdownPhase.plenty);
    expect(at(300), CountdownPhase.half);
    expect(at(121), CountdownPhase.half);
    expect(at(120), CountdownPhase.last);
    expect(at(1), CountdownPhase.last);
    expect(
      Countdown.phaseOf(0, 600, CountdownStatus.finished),
      CountdownPhase.spent,
    );
    expect(
      Countdown.phaseOf(600, 600, CountdownStatus.stopped),
      CountdownPhase.plenty,
    );
  });

  group('segmentFill', () {
    test('full: every segment coloured; empty: none', () {
      for (var i = 0; i < Countdown.segments; i++) {
        expect(Countdown.segmentFill(i, 1), 1);
        expect(Countdown.segmentFill(i, 0), 0);
      }
    });

    test('0.05: only the right half of the last segment', () {
      for (var i = 0; i < 9; i++) {
        expect(Countdown.segmentFill(i, 0.05), 0);
      }
      expect(Countdown.segmentFill(9, 0.05), closeTo(0.5, 1e-9));
    });

    test('the 10 fills add up to fraction × 10', () {
      for (final fraction in [1.0, 0.65, 0.33, 0.05, 0.0]) {
        var sum = 0.0;
        for (var i = 0; i < Countdown.segments; i++) {
          sum += Countdown.segmentFill(i, fraction);
        }
        expect(sum, closeTo(fraction * 10, 1e-9), reason: '$fraction');
      }
    });
  });
}
