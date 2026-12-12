import 'package:flutter_test/flutter_test.dart';
import 'package:noisyclass/domain/pet/pet_activity.dart';
import 'package:noisyclass/domain/pet_sheet/pet_sheet_manifest.dart';
import 'package:noisyclass/domain/pet_sheet/pet_sheet_mode.dart';
import 'package:noisyclass/domain/pet_sheet/pet_sheet_player.dart';
import 'package:noisyclass/domain/pet_sheet/pet_sheet_row.dart';

import 'pet_sheet_samples.dart';

/// How the app plays a pet sheet (plan 010, HU-03), on the synthetic sheet
/// of [PetSheetSamples]: walk 4 × 100 ms, idle 900 + 100, sad-enter 2 ×
/// 120, sad 2 × 200, sleep-enter 2 × 120, sleep 2 × 400, trick-hop 3 × 150
/// (gentle), trick-wave 300.
void main() {
  final manifest = PetSheetSamples.manifest();
  PetSheetRow row(String state, [PetSheetManifest? m]) =>
      (m ?? manifest).rowOf(state)!;

  /// A manifest with the optional rows too.
  final full = PetSheetSamples.manifest(
    rows: [
      ...PetSheetSamples.defaultRows,
      const PetSheetRow(
        state: 'walk-left',
        durations: [100, 100, 100, 100],
        mode: PetSheetMode.loop,
      ),
      const PetSheetRow(
        state: 'sad-exit',
        durations: [100, 100, 100],
        mode: PetSheetMode.once,
      ),
    ],
  );

  /// [ms] milliseconds in steps of [step] ms.
  void play(
    PetSheetPlayer player,
    int ms, {
    PetActivity activity = PetActivity.walking,
    PetSheetRow? trick,
    double Function()? trickProgress,
    int facing = 1,
    bool reducedMotion = false,
    int step = 10,
  }) {
    for (var t = 0; t < ms; t += step) {
      player.advance(
        step / 1000,
        activity: activity,
        trick: trick,
        trickProgress: trickProgress?.call() ?? 0,
        facing: facing,
        reducedMotion: reducedMotion,
      );
    }
  }

  (String, int) shown(PetSheetPlayer player) =>
      (player.current.row.state, player.current.frame);

  group('frames by time', () {
    test('starts standing on the first frame of walk', () {
      final player = PetSheetPlayer(manifest);

      expect(shown(player), ('walk', 0));
      expect(player.current.mirrored, isFalse);
      expect(player.settling, isFalse);
    });

    test('a loop row goes through its durations and starts again', () {
      final player = PetSheetPlayer(manifest);

      play(player, 50);
      expect(shown(player), ('walk', 0));
      play(player, 100);
      expect(shown(player), ('walk', 1));
      play(player, 200);
      expect(shown(player), ('walk', 3));
      play(player, 100);
      expect(shown(player), ('walk', 0));
    });

    test('a trick shows the frame of its progress, never past the last', () {
      final player = PetSheetPlayer(manifest);
      final hop = row('trick-hop');

      for (final (progress, frame) in [
        (0.0, 0),
        (0.32, 0),
        (0.34, 1),
        (0.7, 2),
        (1.0, 2),
      ]) {
        play(
          player,
          10,
          activity: PetActivity.trick,
          trick: hop,
          trickProgress: () => progress,
        );
        expect(shown(player), ('trick-hop', frame), reason: '$progress');
      }
    });

    test('after a trick it walks from the first frame of walk', () {
      final player = PetSheetPlayer(manifest);
      play(player, 230);
      play(
        player,
        300,
        activity: PetActivity.trick,
        trick: row('trick-wave'),
        trickProgress: () => 0.5,
      );

      play(player, 10);
      expect(shown(player), ('walk', 0));
    });
  });

  group('facing left', () {
    test('without walk-left, walk and every other row are mirrored', () {
      final player = PetSheetPlayer(manifest);

      play(player, 10, facing: -1);
      expect(shown(player), ('walk', 0));
      expect(player.current.mirrored, isTrue);
      play(
        player,
        10,
        facing: -1,
        activity: PetActivity.trick,
        trick: row('trick-hop'),
      );
      expect(player.current.mirrored, isTrue);
      play(player, 1000, facing: -1, activity: PetActivity.sad);
      expect(shown(player).$1, 'sad');
      expect(player.current.mirrored, isTrue);
    });

    test('with walk-left, it walks with that row, not mirrored', () {
      final player = PetSheetPlayer(full);

      play(player, 10, facing: -1);
      expect(shown(player), ('walk-left', 0));
      expect(player.current.mirrored, isFalse);
      play(player, 10);
      expect(shown(player), ('walk', 0));
    });
  });

  group('sad', () {
    test('an alert: sad-enter, forwards, then sad from its first frame', () {
      final player = PetSheetPlayer(manifest);

      play(player, 10, activity: PetActivity.sad);
      expect(shown(player), ('sad-enter', 0));
      expect(player.settling, isTrue);
      play(player, 120, activity: PetActivity.sad);
      expect(shown(player), ('sad-enter', 1));
      play(player, 120, activity: PetActivity.sad);
      expect(shown(player), ('sad', 0));
      expect(player.settling, isFalse);
      play(player, 200, activity: PetActivity.sad);
      expect(shown(player), ('sad', 1));
    });

    test('without sad-exit it gets up with sad-enter played backwards', () {
      final player = PetSheetPlayer(manifest)..settle(PetActivity.sad);

      play(player, 10);
      expect(shown(player), ('sad-enter', 1));
      expect(player.settling, isTrue);
      play(player, 130);
      expect(shown(player), ('sad-enter', 0));
      play(player, 130);
      expect(shown(player), ('walk', 0));
      expect(player.settling, isFalse);
    });

    test('with sad-exit it gets up with sad-exit, forwards', () {
      final player = PetSheetPlayer(full)..settle(PetActivity.sad);

      play(player, 10);
      expect(shown(player), ('sad-exit', 0));
      play(player, 300);
      expect(shown(player), ('walk', 0));
    });

    test('a trick cut by an alert goes straight to sad-enter, from its '
        'first frame', () {
      final player = PetSheetPlayer(manifest);
      play(
        player,
        100,
        activity: PetActivity.trick,
        trick: row('trick-hop'),
        trickProgress: () => 0.5,
      );

      play(player, 10, activity: PetActivity.sad);
      expect(shown(player), ('sad-enter', 0));
    });
  });

  group('sleep', () {
    test('falls asleep with sleep-enter forwards, wakes with it backwards', () {
      final player = PetSheetPlayer(manifest);

      play(player, 10, activity: PetActivity.sleeping);
      expect(shown(player), ('sleep-enter', 0));
      play(player, 250, activity: PetActivity.sleeping);
      expect(shown(player), ('sleep', 0));
      play(player, 10);
      expect(shown(player), ('sleep-enter', 1));
      play(player, 250);
      expect(shown(player), ('walk', 0));
    });

    test('a change halfway turns the row back from the frame it is on', () {
      final player = PetSheetPlayer(manifest)..settle(PetActivity.sleeping);
      // Waking: 140 ms backwards, so on frame 0 (100 ms from the start).
      play(player, 150);
      expect(shown(player), ('sleep-enter', 0));

      // Back to sleep: forwards from the same point, 150 ms to the end.
      play(player, 10, activity: PetActivity.sleeping);
      expect(shown(player), ('sleep-enter', 0));
      play(player, 40, activity: PetActivity.sleeping);
      expect(shown(player), ('sleep-enter', 1));
      play(player, 110, activity: PetActivity.sleeping);
      expect(shown(player), ('sleep', 0));
    });

    test('from sad to asleep it goes through standing', () {
      final player = PetSheetPlayer(manifest)..settle(PetActivity.sad);
      final states = <String>[];

      play(player, 10, activity: PetActivity.sleeping);
      for (var i = 0; i < 60; i++) {
        play(player, 10, activity: PetActivity.sleeping);
        if (states.isEmpty || states.last != player.current.row.state) {
          states.add(player.current.row.state);
        }
      }
      expect(states, ['sad-enter', 'sleep-enter', 'sleep']);
    });
  });

  group('reduced motion', () {
    test('walking it is still, on the first frame of idle', () {
      final player = PetSheetPlayer(manifest);

      play(player, 1000, reducedMotion: true);
      expect(shown(player), ('idle', 0));
    });

    test('no transitions: sad and asleep on their first frame at once', () {
      final player = PetSheetPlayer(manifest);

      play(player, 10, activity: PetActivity.sad, reducedMotion: true);
      expect(shown(player), ('sad', 0));
      expect(player.settling, isFalse);
      play(player, 1000, activity: PetActivity.sad, reducedMotion: true);
      expect(shown(player), ('sad', 0));
      play(player, 10, activity: PetActivity.sleeping, reducedMotion: true);
      expect(shown(player), ('sleep', 0));
      play(player, 10, reducedMotion: true);
      expect(shown(player), ('idle', 0));
    });

    test('a transition under way is dropped', () {
      final player = PetSheetPlayer(manifest);
      play(player, 50, activity: PetActivity.sad);
      expect(player.settling, isTrue);

      play(player, 10, activity: PetActivity.sad, reducedMotion: true);
      expect(shown(player), ('sad', 0));
      expect(player.settling, isFalse);
    });

    test('the gentle trick still plays', () {
      final player = PetSheetPlayer(manifest);

      play(
        player,
        10,
        activity: PetActivity.trick,
        trick: row('trick-hop'),
        trickProgress: () => 0.5,
        reducedMotion: true,
      );
      expect(shown(player), ('trick-hop', 1));
    });
  });

  test('settle: at rest in that posture at once', () {
    final player = PetSheetPlayer(manifest)..settle(PetActivity.sleeping);

    expect(shown(player), ('sleep', 0));
    expect(player.settling, isFalse);
    player.settle(PetActivity.walking);
    expect(shown(player), ('walk', 0));
  });
}
