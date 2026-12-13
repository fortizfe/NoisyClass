import 'dart:async';

import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:noisyclass/data/repositories/settings_repository.dart';
import 'package:noisyclass/domain/countdown/countdown_status.dart';
import 'package:noisyclass/domain/models/app_settings.dart';
import 'package:noisyclass/ui/countdown/view_models/countdown_view_model.dart';

/// The countdown's screen state (plan 012, HU-01): a fixed 10:00, moved by
/// a 100 ms timer only while running, timed by the clock it is given.
void main() {
  /// Runs [body] in fake time with an enabled countdown whose clock is the
  /// fake time plus [jump] (the app in the background: time passes with
  /// no ticks).
  void run(
    void Function(
      FakeAsync async,
      CountdownViewModel countdown,
      SettingsRepository settings,
      void Function(double seconds) jump,
    )
    body, {
    bool enabled = true,
    int seconds = 600,
  }) {
    fakeAsync((async) {
      var offset = 0.0;
      final settings = SettingsRepository(
        initial: AppSettings(
          countdownEnabled: enabled,
          countdownSeconds: seconds,
        ),
      );
      final countdown = CountdownViewModel(
        settings: settings,
        clock: () => offset + async.elapsed.inMicroseconds / 1e6,
      );
      body(async, countdown, settings, (seconds) => offset += seconds);
      countdown.dispose();
      settings.dispose();
      expect(async.pendingTimers, isEmpty, reason: 'no timer left');
    });
  }

  void elapse(FakeAsync async, double seconds) =>
      async.elapse(Duration(microseconds: (seconds * 1e6).round()));

  test('off by default; stopped at 10:00', () {
    fakeAsync((async) {
      final settings = SettingsRepository();
      final countdown = CountdownViewModel(settings: settings);
      expect(countdown.enabled, isFalse);
      expect(countdown.status, CountdownStatus.stopped);
      expect(countdown.durationSeconds, 600);
      expect(countdown.remainingSeconds.value, 600);
      expect(countdown.remainingFraction.value, 1);
      countdown.dispose();
      settings.dispose();
    });
  });

  test('the default clock is the wall clock, in seconds', () {
    final settings = SettingsRepository(
      initial: const AppSettings(countdownEnabled: true),
    );
    final countdown = CountdownViewModel(settings: settings)..start();
    expect(countdown.remainingSeconds.value, 600);
    countdown.dispose();
    settings.dispose();
  });

  test('start counts from the full duration; 3 min 30 s later, 06:30', () {
    run((async, countdown, _, _) {
      countdown.start();
      expect(countdown.status, CountdownStatus.running);
      elapse(async, 210);
      expect(countdown.remainingSeconds.value, 390);
      expect(countdown.remainingFraction.value, closeTo(0.65, 0.001));
      countdown.reset();
    });
  });

  test('the seconds speak once a second, the fraction on every tick', () {
    run((async, countdown, _, _) {
      countdown.start();
      var seconds = 0;
      var fraction = 0;
      countdown.remainingSeconds.addListener(() => seconds++);
      countdown.remainingFraction.addListener(() => fraction++);
      elapse(async, 1);
      expect(seconds, 1);
      expect(fraction, 10);
      countdown.reset();
    });
  });

  test('pause freezes what is left; start resumes from there', () {
    run((async, countdown, _, _) {
      countdown.start();
      elapse(async, 30);
      countdown.pause();
      expect(countdown.status, CountdownStatus.paused);
      expect(async.periodicTimerCount, 0, reason: 'no timer in pause');
      elapse(async, 100);
      expect(countdown.remainingSeconds.value, 570);
      countdown.start();
      elapse(async, 10);
      expect(countdown.remainingSeconds.value, 560);
      countdown.reset();
    });
  });

  test('reset: stopped with the full duration, no timer', () {
    run((async, countdown, _, _) {
      countdown.start();
      elapse(async, 42);
      countdown.reset();
      expect(countdown.status, CountdownStatus.stopped);
      expect(countdown.remainingSeconds.value, 600);
      expect(countdown.remainingFraction.value, 1);
      expect(async.periodicTimerCount, 0);
    });
  });

  test('at 10:00 it ends: 00:00 and the pulse, the timer goes on; 15 s '
      'later finished, no timer (HU-03)', () {
    run((async, countdown, _, _) {
      var heard = 0;
      countdown
        ..addListener(() => heard++)
        ..start();
      expect(heard, 1, reason: 'running');
      elapse(async, 599.5);
      expect(countdown.status, CountdownStatus.running);
      expect(countdown.timesUp, 0);
      elapse(async, 0.6);
      expect(countdown.status, CountdownStatus.ending);
      expect(heard, 2, reason: 'ending');
      expect(countdown.timesUp, 1);
      expect(countdown.remainingSeconds.value, 0);
      expect(countdown.remainingFraction.value, 0);
      expect(async.periodicTimerCount, 1, reason: 'ticks through the pulse');
      elapse(async, 14.8);
      expect(countdown.status, CountdownStatus.ending);
      expect(heard, 2, reason: 'nothing to say during the pulse');
      elapse(async, 0.2);
      expect(countdown.status, CountdownStatus.finished);
      expect(heard, 3, reason: 'finished');
      expect(countdown.timesUp, 1, reason: 'one end');
      expect(async.periodicTimerCount, 0);
      countdown.start();
      expect(countdown.remainingSeconds.value, 600, reason: 'starts again');
      countdown.reset();
    });
  });

  group('the end (plan 012, HU-03)', () {
    /// Started at 0 and ended: 1 s into the pulse.
    void pulsing(FakeAsync async, CountdownViewModel countdown) {
      countdown.start();
      elapse(async, 601);
      expect(countdown.status, CountdownStatus.ending);
    }

    test('reset in the pulse: stopped and full, no timer; timesUp stays', () {
      run((async, countdown, _, _) {
        pulsing(async, countdown);
        countdown.reset();
        expect(countdown.status, CountdownStatus.stopped);
        expect(countdown.remainingSeconds.value, 600);
        expect(countdown.remainingFraction.value, 1);
        expect(async.periodicTimerCount, 0);
        expect(countdown.timesUp, 1);
      });
    });

    test('applied in the pulse: stopped with it, no timer; timesUp stays', () {
      run((async, countdown, settings, _) {
        pulsing(async, countdown);
        unawaited(countdown.applyDuration(90));
        async.flushMicrotasks();
        expect(countdown.status, CountdownStatus.stopped);
        expect(countdown.remainingSeconds.value, 90);
        expect(async.periodicTimerCount, 0);
        expect(countdown.timesUp, 1);
        expect(settings.saved.value.countdownSeconds, 90);
      });
    });

    test('turned off in the pulse: stopped, no timer', () {
      run((async, countdown, settings, _) {
        pulsing(async, countdown);
        save(settings, countdownEnabled: false);
        async.flushMicrotasks();
        expect(countdown.enabled, isFalse);
        expect(countdown.status, CountdownStatus.stopped);
        expect(async.periodicTimerCount, 0);
        expect(countdown.timesUp, 1);
      });
    });

    test('started in the pulse: running from the full duration, one timer', () {
      run((async, countdown, _, _) {
        pulsing(async, countdown);
        countdown.start();
        expect(countdown.status, CountdownStatus.running);
        expect(countdown.remainingSeconds.value, 600);
        expect(async.periodicTimerCount, 1, reason: 'the old one cancelled');
        elapse(async, 10);
        expect(countdown.remainingSeconds.value, 590);
        countdown.reset();
      });
    });

    test('the clock jumps past the 15 s in one tick (background): finished '
        'at once, no timer, timesUp 1 (P6 a)', () {
      run((async, countdown, _, jump) {
        var heard = 0;
        countdown
          ..addListener(() => heard++)
          ..start();
        elapse(async, 599);
        jump(21);
        elapse(async, 0.1);
        expect(countdown.status, CountdownStatus.finished);
        expect(countdown.timesUp, 1);
        expect(heard, 2, reason: 'running, finished');
        expect(async.periodicTimerCount, 0);
      });
    });

    test('back within the 15 s: the pulse, then finished on time', () {
      run((async, countdown, _, jump) {
        countdown.start();
        elapse(async, 599);
        jump(6);
        elapse(async, 0.1);
        expect(countdown.status, CountdownStatus.ending);
        expect(countdown.timesUp, 1);
        elapse(async, 9.9);
        expect(countdown.status, CountdownStatus.finished);
        expect(countdown.timesUp, 1);
      });
    });

    test('each end counts once', () {
      run(seconds: 60, (async, countdown, _, _) {
        countdown.start();
        elapse(async, 80);
        expect(countdown.timesUp, 1);
        countdown.start();
        elapse(async, 61);
        expect(countdown.timesUp, 2);
        countdown.reset();
      });
    });
  });

  test('time in the background counts: computed from the clock', () {
    run((async, countdown, _, jump) {
      countdown.start();
      jump(300);
      elapse(async, 0.1);
      expect(countdown.remainingSeconds.value, 300);
      jump(400);
      elapse(async, 0.1);
      expect(countdown.status, CountdownStatus.finished);
    });
  });

  test('turned off while running or paused: stopped and full when it comes '
      'back on', () {
    run((async, countdown, settings, _) {
      var heard = 0;
      countdown
        ..addListener(() => heard++)
        ..start();
      elapse(async, 60);
      save(settings, countdownEnabled: false);
      async.flushMicrotasks();
      expect(countdown.enabled, isFalse);
      expect(countdown.status, CountdownStatus.stopped);
      expect(countdown.remainingSeconds.value, 600);
      expect(async.periodicTimerCount, 0);
      expect(heard, 2);
      save(settings, countdownEnabled: true);
      async.flushMicrotasks();
      expect(countdown.enabled, isTrue);
      expect(countdown.status, CountdownStatus.stopped);
      expect(heard, 3);

      countdown.start();
      elapse(async, 5);
      countdown.pause();
      save(settings, countdownEnabled: false);
      async.flushMicrotasks();
      expect(countdown.status, CountdownStatus.stopped);
      expect(countdown.remainingSeconds.value, 600);
    });
  });

  test('a preview of the settings changes nothing; only saved ones count', () {
    run((async, countdown, settings, _) {
      var heard = 0;
      countdown.addListener(() => heard++);
      settings.preview(settings.settings.copyWith(countdownEnabled: false));
      expect(countdown.enabled, isTrue);
      expect(heard, 0);
    });
  });

  test('"Reset settings" turns it off', () {
    run((async, countdown, settings, _) {
      countdown.start();
      unawaited(settings.reset());
      async.flushMicrotasks();
      expect(countdown.enabled, isFalse);
      expect(countdown.status, CountdownStatus.stopped);
    });
  });

  group('the duration (plan 012, HU-02)', () {
    test('born with the saved one', () {
      run(seconds: 90, (async, countdown, _, _) {
        expect(countdown.durationSeconds, 90);
        expect(countdown.remainingSeconds.value, 90);
        expect(countdown.remainingFraction.value, 1);
      });
    });

    test('applied while stopped: stopped with it, told and saved', () {
      run((async, countdown, settings, _) {
        var heard = 0;
        countdown.addListener(() => heard++);
        unawaited(countdown.applyDuration(90));
        async.flushMicrotasks();
        expect(countdown.status, CountdownStatus.stopped);
        expect(countdown.durationSeconds, 90);
        expect(countdown.remainingSeconds.value, 90);
        expect(countdown.remainingFraction.value, 1);
        expect(heard, 1);
        expect(settings.saved.value.countdownSeconds, 90);
      });
    });

    test('applied while paused: stopped and full with the new one', () {
      run((async, countdown, settings, _) {
        countdown.start();
        elapse(async, 30);
        countdown.pause();
        unawaited(countdown.applyDuration(120));
        async.flushMicrotasks();
        expect(countdown.status, CountdownStatus.stopped);
        expect(countdown.remainingSeconds.value, 120);
        expect(countdown.remainingFraction.value, 1);
        expect(async.periodicTimerCount, 0);
        expect(settings.saved.value.countdownSeconds, 120);
      });
    });

    test('finished + the same duration: stopped again', () {
      run(seconds: 60, (async, countdown, settings, _) {
        countdown.start();
        elapse(async, 75.1);
        expect(countdown.status, CountdownStatus.finished);
        var heard = 0;
        countdown.addListener(() => heard++);
        unawaited(countdown.applyDuration(60));
        async.flushMicrotasks();
        expect(countdown.status, CountdownStatus.stopped);
        expect(countdown.remainingSeconds.value, 60);
        expect(countdown.remainingFraction.value, 1);
        expect(heard, 1);
      });
    });

    test('running: nothing changes, nothing saved', () {
      run((async, countdown, settings, _) {
        countdown.start();
        elapse(async, 10);
        var heard = 0;
        countdown.addListener(() => heard++);
        unawaited(countdown.applyDuration(90));
        async.flushMicrotasks();
        expect(countdown.status, CountdownStatus.running);
        expect(countdown.durationSeconds, 600);
        expect(countdown.remainingSeconds.value, 590);
        expect(heard, 0);
        expect(settings.saved.value.countdownSeconds, 600);
        countdown.reset();
      });
    });

    test('"Reset settings": back to 10:00 and off', () {
      run(seconds: 90, (async, countdown, settings, _) {
        unawaited(settings.reset());
        async.flushMicrotasks();
        expect(countdown.enabled, isFalse);
        expect(countdown.durationSeconds, 600);
        expect(countdown.remainingSeconds.value, 600);
        expect(countdown.status, CountdownStatus.stopped);
      });
    });

    test('1:30 applied and started: ends 90 s later', () {
      run((async, countdown, _, _) {
        unawaited(countdown.applyDuration(90));
        async.flushMicrotasks();
        countdown.start();
        elapse(async, 89.5);
        expect(countdown.status, CountdownStatus.running);
        expect(countdown.remainingSeconds.value, 1);
        elapse(async, 0.6);
        expect(countdown.status, CountdownStatus.ending);
        expect(countdown.remainingSeconds.value, 0);
        countdown.reset();
      });
    });
  });

  test('off, start does nothing', () {
    run(enabled: false, (async, countdown, _, _) {
      countdown.start();
      expect(countdown.status, CountdownStatus.stopped);
      expect(async.periodicTimerCount, 0);
    });
  });

  test('dispose while running leaves no timer', () {
    run((async, countdown, _, _) {
      countdown.start();
      elapse(async, 1);
    });
  });
}

/// Saves the countdown switch without waiting (fake time flushes it).
void save(SettingsRepository settings, {required bool countdownEnabled}) =>
    unawaited(
      settings.update(
        settings.settings.copyWith(countdownEnabled: countdownEnabled),
      ),
    );
