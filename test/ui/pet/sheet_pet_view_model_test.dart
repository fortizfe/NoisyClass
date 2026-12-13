import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show Offset, Size;
import 'package:noisyclass/data/repositories/alert_sound_repository.dart';
import 'package:noisyclass/data/repositories/pet_sheet_repository.dart';
import 'package:noisyclass/data/repositories/settings_repository.dart';
import 'package:noisyclass/domain/models/app_settings.dart';
import 'package:noisyclass/domain/pet/pet_activity.dart';
import 'package:noisyclass/ui/alert/view_models/alert_view_model.dart';
import 'package:noisyclass/ui/listening/view_models/listening_view_model.dart';
import 'package:noisyclass/ui/pet/view_models/sheet_pet_view_model.dart';
import 'package:noisyclass/ui/playground/view_models/playground_view_model.dart';

import '../../domain/pet_sheet/pet_sheet_samples.dart';
import '../../fakes/fake_alert_sound_player.dart';
import '../../fakes/fake_clock.dart';
import '../../fakes/fake_microphone_service.dart';
import '../../fakes/pcm.dart';
import '../../helpers/pump_app.dart';
import '../../helpers/sample_pet_sheet.dart';

/// A pet drawn from its pet sheet (plan 010, HU-03), on the synthetic sheet
/// of [PetSheetSamples]: 64 × 64 cells, ground at 56; trick-hop (gentle,
/// 450 ms) and trick-wave (300 ms).
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late FakeMicrophoneService microphone;
  late FakeClock clock;
  late SettingsRepository settings;
  late ListeningViewModel listening;
  late PlaygroundViewModel playground;
  late AlertViewModel alert;
  late PetSheetRepository sheet;
  late SheetPetViewModel pet;

  Future<void> build(PetSheetRepository repository) async {
    microphone = FakeMicrophoneService();
    clock = FakeClock();
    // Quick alerts: 0.5 s over the threshold (60), no pause between them.
    settings = SettingsRepository(
      initial: const AppSettings(sustainSeconds: 0.5, cooldownSeconds: 0),
    );
    listening = listeningViewModel(microphone, settings: settings);
    playground = playgroundViewModel(listening, settings: settings);
    alert = AlertViewModel(
      listening: listening,
      settings: settings,
      playground: playground,
      sounds: AlertSoundRepository(player: FakeAlertSoundPlayer()),
      random: math.Random(7),
      clock: clock.call,
    );
    sheet = repository;
    pet = SheetPetViewModel(
      listening: listening,
      alert: alert,
      settings: settings,
      random: math.Random(1),
      sheet: sheet,
    )..resize(800, 600);
    await listening.start();
  }

  tearDown(() {
    pet.dispose();
    alert.dispose();
    playground.dispose();
    listening.dispose();
  });

  /// [seconds] of samples and frames every [step] s: loud (level ≈ 99) or
  /// silent; frames only with [micOff].
  Future<void> run(
    double seconds, {
    bool loud = false,
    bool micOff = false,
    double step = 0.05,
    void Function()? onStep,
  }) async {
    for (var i = 0; i < (seconds / step).round(); i++) {
      clock.advance(step);
      if (!micOff) microphone.emit(loud ? loudPcm(rms: 0.3) : silentPcm());
      await pumpEventQueue();
      pet.advance(step);
      onStep?.call();
    }
  }

  String? state() {
    final pose = pet.pose;
    if (pose == null) return null;
    final row = (pose.source.top / pose.source.height).round();
    return PetSheetSamples.defaultRows[row].state;
  }

  /// The pose's cell is inside its sheet's image (plan 013: not a row −1).
  void expectInside() {
    final pose = pet.pose;
    expect(pose, isNotNull);
    final image = pose!.image;
    final bounds =
        Offset.zero & Size(image.width.toDouble(), image.height.toDouble());
    expect(pose.source.top, greaterThanOrEqualTo(0));
    expect(bounds.intersect(pose.source), pose.source);
  }

  /// The state of the manifest row the pose cuts now.
  String rowOf() {
    final manifest = sheet.sheet!.manifest;
    return manifest.rows[pet.pose!.source.top ~/ manifest.cellHeight].state;
  }

  group('before its sheet loads', () {
    setUp(() async {
      await build(await SamplePetSheet.repository());
    });

    test('nothing is drawn, it walks and a tap does nothing', () async {
      expect(pet.pose, isNull);
      expect(pet.tap(pet.petRect.center), isFalse);
      final left = pet.petRect.left;
      pet.advance(0.5);
      expect(pet.activity, PetActivity.walking);
      expect(pet.petRect.left, isNot(left));
    });

    test('its box is the default cell until then', () {
      expect(pet.petRect.width / pet.petRect.height, closeTo(384 / 416, 1e-9));
    });
  });

  group('with its sheet', () {
    setUp(() async {
      await build(await SamplePetSheet.repository());
      await sheet.load();
    });

    test('its box goes from the top of the cell to the ground line; the '
        'cell is drawn with the ground line on the floor', () async {
      await run(0.05);
      final rect = pet.petRect;
      final pose = pet.pose!;

      expect(rect.width / rect.height, closeTo(64 / 56, 1e-9));
      expect(rect.bottom, 600);
      expect(pose.target.topLeft, rect.topLeft);
      expect(pose.target.width, rect.width);
      expect(pose.target.height, closeTo(rect.height * 64 / 56, 1e-9));
      expect(pose.source.size, const Size(64, 64));
      expect(identical(pose.image, sheet.sheet!.image), isTrue);
    });

    test('walks with its walk row, facing right first', () async {
      await run(0.05);
      expect(state(), 'walk');
      expect(pet.pose!.mirrored, isFalse);
    });

    test('facing left the frame is mirrored', () async {
      var mirrored = false;
      await run(
        10,
        onStep: () => mirrored = mirrored || (pet.pose?.mirrored ?? false),
      );
      expect(mirrored, isTrue);
    });

    test("a tap: one of its sheet's tricks, as long as its row", () async {
      await run(0.05);
      expect(pet.tap(pet.petRect.center), isTrue);
      final trick = pet.trick!;
      expect(trick.state, startsWith('trick-'));
      await run(0.05);
      expect(state(), trick.state);

      final ms = trick.durations.fold(0, (sum, d) => sum + d);
      await run(ms / 1000 - 0.1);
      expect(pet.activity, PetActivity.trick);
      await run(0.15);
      expect(pet.activity, PetActivity.walking);
      expect(state(), 'walk');
    });

    test('with reduced motion: its gentle trick, and still on the first '
        'frame of idle while it walks', () async {
      pet.reducedMotion = true;
      await run(0.5);
      expect((state(), pet.pose!.source.left), ('idle', 0));
      expect(pet.tap(pet.petRect.center), isTrue);
      expect(pet.trick!.state, 'trick-hop');
    });

    test('an alert: sad-enter, then sad; when it passes it gets up without '
        'sliding, then walks', () async {
      final seen = <String>[];
      await run(
        1.5,
        loud: true,
        onStep: () {
          if (seen.isEmpty || seen.last != state()) seen.add(state()!);
        },
      );
      expect(pet.activity, PetActivity.sad);
      expect(seen, containsAllInOrder(['sad-enter', 'sad']));

      // Calm for a second: it gets up (sad-enter backwards) in place.
      for (var i = 0; i < 60 && pet.activity != PetActivity.walking; i++) {
        await run(0.05);
      }
      expect(pet.activity, PetActivity.walking);
      expect(state(), 'sad-enter');
      final left = pet.petRect.left;
      expect(pet.tap(pet.petRect.center), isFalse);
      await run(0.1);
      expect(pet.petRect.left, left);
      await run(0.3);
      expect(state(), 'walk');
      expect(pet.petRect.left, isNot(left));
    });

    test('the microphone off: it falls asleep, with its "z"', () async {
      await listening.toggleMicrophone();
      await run(1, micOff: true);

      expect(pet.activity, PetActivity.sleeping);
      expect(state(), 'sleep');
      expect(pet.pose!.snorePhase, isNotNull);
    });
  });

  group('a sheet that fails to load', () {
    setUp(() async {
      await build(
        PetSheetRepository(
          folder: SamplePetSheet.folder,
          bundle: await SamplePetSheet.bundle(png: utf8.encode('broken')),
        ),
      );
      final previous = FlutterError.onError;
      FlutterError.onError = (_) {};
      addTearDown(() => FlutterError.onError = previous);
      await sheet.load();
    });

    test('nothing is drawn, but it still gets sad and falls asleep', () async {
      expect(sheet.failed, isTrue);
      await run(1.5, loud: true);
      expect(pet.activity, PetActivity.sad);
      expect(pet.pose, isNull);
      await listening.toggleMicrophone();
      await run(0.2, micOff: true);
      expect(pet.activity, PetActivity.sleeping);
      expect(pet.pose, isNull);
    });
  });

  group('on screen and off (plan 011, HU-04)', () {
    setUp(() async {
      await build(await SamplePetSheet.repository());
    });

    test('shown, it loads its whole sheet; when its last view goes, it '
        'releases it; shown again, it loads it again and plays on', () async {
      expect(sheet.sheet, isNull, reason: 'nothing until it is shown');

      pet.show();
      await sheet.load();
      expect(sheet.sheet, isNotNull);
      expect(pet.pose, isNotNull);

      pet
        ..show() // a second view, as when the layout crosses the breakpoint
        ..hide();
      expect(sheet.sheet, isNotNull, reason: 'one view is still there');

      final before = pet.pose!.source;
      pet.hide();
      expect(sheet.sheet, isNull);
      expect(pet.pose, isNull);

      pet.show();
      await sheet.load();
      // Plan 013: it cuts the same row as before, inside its sheet.
      expectInside();
      expect(pet.pose!.source.top, before.top);
      expect(pet.tap(pet.petRect.center), isTrue, reason: 'its tricks stay');
      pet.advance(0.05);
      expectInside();
      expect(rowOf(), startsWith('trick-'));
    });

    test('hidden and shown again while its sheet loads: drawn when it '
        'arrives (plan 013)', () async {
      pet.show();
      final loading = sheet.load();
      pet
        ..hide()
        ..show();
      await loading;
      await sheet.load();

      expectInside();
    });

    test('shown again with the microphone off, it sleeps with its rows; '
        'during an alert, it is sad with its rows (plan 013)', () async {
      pet.show();
      await sheet.load();
      await run(0.05);
      pet
        ..hide()
        ..show();
      await sheet.load();

      await run(1.5, loud: true);
      expect(pet.activity, PetActivity.sad);
      expectInside();
      expect(rowOf(), startsWith('sad'));

      await listening.toggleMicrophone();
      await run(1, micOff: true);
      expect(pet.activity, PetActivity.sleeping);
      expectInside();
      expect(rowOf(), startsWith('sleep'));
    });
  });
}
