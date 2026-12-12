import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:noisyclass/domain/pet/pet_activity.dart';
import 'package:noisyclass/domain/pet/pet_brain.dart';

void main() {
  /// Every trick lasts 2 s in these tests.
  PetBrain<_Trick> brain({int seed = 1}) => PetBrain<_Trick>(
    random: math.Random(seed),
    tricks: _Trick.values,
    gentleTrick: _Trick.wave,
    trickSeconds: (_) => 2,
  );

  /// [seconds] in steps of 0.1 s; [speed] is in track widths per second.
  void run(
    PetBrain fox,
    double seconds, {
    bool listening = true,
    bool sad = false,
    bool reducedMotion = false,
    double speed = 0.1,
    void Function()? onStep,
  }) {
    for (var i = 0; i < (seconds * 10).round(); i++) {
      fox.advance(
        0.1,
        listening: listening,
        sad: sad,
        reducedMotion: reducedMotion,
        speed: speed,
      );
      onStep?.call();
    }
  }

  group('walking', () {
    test('starts walking from the middle of its track, to the right', () {
      final fox = brain();
      expect(fox.activity, PetActivity.walking);
      expect(fox.x, 0.5);
      expect(fox.facing, 1);
    });

    test('walks at the given speed, turns at each edge and never leaves '
        'the track', () {
      final fox = brain();
      run(fox, 4);
      expect(fox.x, closeTo(0.9, 1e-9));
      var turnedRight = false;
      var turnedLeft = false;
      run(
        fox,
        19,

        onStep: () {
          expect(fox.x, inInclusiveRange(0, 1));
          if (fox.x == 1) turnedRight = true;
          if (fox.x == 0) turnedLeft = true;
        },
      );
      expect(turnedRight && turnedLeft, isTrue);
    });

    test('faces the way it walks', () {
      final fox = brain();
      run(fox, 5.5);
      expect(fox.facing, -1);
      expect(fox.x, lessThan(1));
    });
  });

  group('tricks', () {
    test('one every 20 to 40 s, never the same twice in a row; it stands '
        'still while it does it, then walks on', () {
      for (final seed in [1, 2, 3, 4, 5]) {
        final fox = brain(seed: seed);
        final starts = <double>[];
        final tricks = <_Trick>[];
        var t = 0.0;
        var wasTrick = false;
        double? xAtStart;
        run(
          fox,
          400,
          onStep: () {
            t += 0.1;
            final isTrick = fox.activity == PetActivity.trick;
            if (isTrick && !wasTrick) {
              starts.add(t);
              tricks.add(fox.trick!);
              xAtStart = fox.x;
            }
            if (isTrick) expect(fox.x, xAtStart);
            wasTrick = isTrick;
          },
        );
        expect(starts, isNotEmpty);
        expect(starts.first, inInclusiveRange(20, 40.1));
        for (var i = 1; i < starts.length; i++) {
          // The gap counts from the end of the last trick (2 s).
          expect(starts[i] - starts[i - 1] - 2, inInclusiveRange(19.9, 40.1));
          expect(tricks[i], isNot(tricks[i - 1]));
        }
      }
    });

    test('all four tricks come up', () {
      final fox = brain();
      final seen = <_Trick>{};
      run(fox, 3000, onStep: () => seen.add(fox.trick ?? _Trick.wave));
      expect(seen, _Trick.values.toSet());
    });

    test('the trick progresses from 0 to 1 over its length', () {
      final fox = brain();
      expect(fox.tap(reducedMotion: false), isTrue);
      expect(fox.trickProgress, 0);
      run(fox, 1);
      expect(fox.trickProgress, closeTo(0.5, 1e-9));
      run(fox, 1);
      expect(fox.activity, PetActivity.walking);
    });

    test('a tap starts a trick at once and the next timed one waits a '
        'full 20 to 40 s again', () {
      final fox = brain();
      run(fox, 15);
      expect(fox.activity, PetActivity.walking);
      expect(fox.tap(reducedMotion: false), isTrue);
      expect(fox.activity, PetActivity.trick);
      run(fox, 2);
      var t = 0.0;
      while (fox.activity != PetActivity.trick) {
        run(fox, 0.1);
        t += 0.1;
      }
      expect(t, inInclusiveRange(19.9, 40.1));
    });

    test('a tap during a trick does nothing', () {
      final fox = brain()..tap(reducedMotion: false);
      final trick = fox.trick;
      run(fox, 0.5);
      expect(fox.tap(reducedMotion: false), isFalse);
      expect(fox.trick, trick);
      expect(fox.trickProgress, closeTo(0.25, 1e-9));
    });

    test('with reduced motion the only trick is the wave', () {
      final fox = brain();
      final seen = <_Trick>{};
      fox.tap(reducedMotion: true);
      seen.add(fox.trick!);
      run(
        fox,
        1000,
        reducedMotion: true,
        onStep: () {
          if (fox.trick != null) seen.add(fox.trick!);
        },
      );
      expect(seen, {_Trick.wave});
    });
  });

  group('sad', () {
    test('sad: stops walking and doing tricks, and taps do nothing', () {
      final fox = brain();
      run(fox, 1);
      final x = fox.x;
      run(fox, 100, sad: true);
      expect(fox.activity, PetActivity.sad);
      expect(fox.trick, isNull);
      expect(fox.x, x);
      expect(fox.tap(reducedMotion: false), isFalse);
    });

    test('sadness interrupts a trick; when it ends it walks again and the '
        'next trick waits 20 to 40 s', () {
      final fox = brain()..tap(reducedMotion: false);
      run(fox, 0.5, sad: true);
      expect(fox.activity, PetActivity.sad);
      expect(fox.trick, isNull);
      run(fox, 0.1);
      expect(fox.activity, PetActivity.walking);
      run(fox, 19.8);
      expect(fox.activity, PetActivity.walking);
    });
  });

  group('sleeping', () {
    test('not listening: asleep where it stood; no tricks, taps do '
        'nothing', () {
      final fox = brain();
      run(fox, 1);
      final x = fox.x;
      run(fox, 100, listening: false);
      expect(fox.activity, PetActivity.sleeping);
      expect(fox.x, x);
      expect(fox.tap(reducedMotion: false), isFalse);
    });

    test('sleep wins over sadness', () {
      final fox = brain();
      run(fox, 1, listening: false, sad: true);
      expect(fox.activity, PetActivity.sleeping);
    });

    test('listening again: it wakes up and walks', () {
      final fox = brain();
      run(fox, 1, listening: false);
      run(fox, 0.1);
      expect(fox.activity, PetActivity.walking);
    });
  });

  group("another pet's tricks (plan 003)", () {
    PetBrain<_OtherTrick> bunny() => PetBrain<_OtherTrick>(
      random: math.Random(3),
      tricks: _OtherTrick.values,
      gentleTrick: _OtherTrick.wave,
      trickSeconds: (_) => 1,
    );

    test('only its own tricks, never the same twice in a row', () {
      final brain = bunny();
      final seen = <_OtherTrick>[];
      for (var i = 0; i < 40; i++) {
        brain.tap(reducedMotion: false);
        seen.add(brain.trick!);
        brain.advance(
          1.1,
          listening: true,
          sad: false,
          reducedMotion: false,
          speed: 0.1,
        );
      }
      expect(seen.toSet(), _OtherTrick.values.toSet());
      for (var i = 1; i < seen.length; i++) {
        expect(seen[i], isNot(seen[i - 1]));
      }
    });

    test('with reduced motion, only its gentle trick', () {
      final brain = bunny()..tap(reducedMotion: true);
      expect(brain.trick, _OtherTrick.wave);
    });
  });

  group('tricks learnt late (plan 010, HU-03)', () {
    PetBrain<String> untaught() => PetBrain<String>(
      random: math.Random(1),
      tricks: const [],
      gentleTrick: null,
      trickSeconds: (_) => 2,
    );

    test('without tricks it walks, a tap does nothing and no timed trick '
        'ever starts', () {
      final pet = untaught();

      expect(pet.tap(reducedMotion: false), isFalse);
      run(pet, 100, onStep: () => expect(pet.activity, PetActivity.walking));
      expect(pet.trick, isNull);
    });

    test('without tricks it still gets sad and falls asleep', () {
      final pet = untaught();

      run(pet, 1, sad: true);
      expect(pet.activity, PetActivity.sad);
      run(pet, 1, listening: false);
      expect(pet.activity, PetActivity.sleeping);
    });

    test('once taught, it does its tricks, never the same twice in a row', () {
      final pet = untaught()..teach(const ['slide', 'flap', 'wave'], 'wave');
      final seen = <String>[];

      for (var i = 0; i < 30; i++) {
        expect(pet.tap(reducedMotion: false), isTrue);
        seen.add(pet.trick!);
        run(pet, 2.1);
      }
      expect(seen.toSet(), {'slide', 'flap', 'wave'});
      for (var i = 1; i < seen.length; i++) {
        expect(seen[i], isNot(seen[i - 1]));
      }
    });

    test('once taught, with reduced motion only its gentle trick', () {
      final pet = untaught()
        ..teach(const ['slide', 'wave'], 'wave')
        ..tap(reducedMotion: true);

      expect(pet.trick, 'wave');
    });

    test('once taught, a timed trick starts within the usual gap', () {
      final pet = untaught();
      run(pet, 10);
      pet.teach(const ['slide', 'wave'], 'wave');

      var started = false;
      run(
        pet,
        PetBrain.maxTrickGapSeconds,
        onStep: () => started = started || pet.trick != null,
      );
      expect(started, isTrue);
    });
  });
}

/// Four tricks, the first the gentle one, as a pet drawn in code has (the
/// fox's of HU-13, before it was drawn from its sheet in plan 011).
enum _Trick { wave, spin, heartJump, sitWag }

/// Another pet's four tricks, the last the gentle one (the bunny's of plan
/// 003, before it was drawn from its sheet in plan 011).
enum _OtherTrick { binky, faceWash, earsNose, wave }
