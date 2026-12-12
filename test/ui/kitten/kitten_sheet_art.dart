import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:noisyclass/data/repositories/alert_sound_repository.dart';
import 'package:noisyclass/data/repositories/settings_repository.dart';
import 'package:noisyclass/domain/kitten/kitten_trick.dart';
import 'package:noisyclass/domain/models/app_settings.dart';
import 'package:noisyclass/domain/pet/pet_activity.dart';
import 'package:noisyclass/domain/pet_sheet/pet_sheet_format.dart';
import 'package:noisyclass/domain/pet_sheet/pet_sheet_manifest.dart';
import 'package:noisyclass/domain/pet_sheet/pet_sheet_row.dart';
import 'package:noisyclass/ui/alert/view_models/alert_view_model.dart';
import 'package:noisyclass/ui/core/theme/motion_tokens.dart';
import 'package:noisyclass/ui/kitten/view_models/kitten_pose.dart';
import 'package:noisyclass/ui/kitten/view_models/kitten_view_model.dart';
import 'package:noisyclass/ui/kitten/widgets/kitten_drawing.dart';
import 'package:noisyclass/ui/listening/view_models/listening_view_model.dart';
import 'package:noisyclass/ui/pet/view_models/pet_view_model.dart';
import 'package:noisyclass/ui/playground/view_models/playground_view_model.dart';

import '../../../tool/pet_sheet/pet_sheet_art.dart';
import '../../fakes/fake_alert_sound_player.dart';
import '../../fakes/fake_clock.dart';
import '../../fakes/fake_microphone_service.dart';
import '../../fakes/pcm.dart';
import '../../helpers/pump_app.dart';

/// The Kitten (plan 009) as a pet sheet: the reference sheet of plan 010,
/// HU-01. Its poses come from its real [KittenViewModel], driven the way
/// its own tests drive it, so nothing in `lib/` changes for it. It never
/// ships: the tests make it and check it.
///
/// Each pose is drawn facing right, without the alert's shake or the "z":
/// the app adds those. The sheet has no `walk-left` or `sad-exit`, so it
/// also shows that optional rows may be left out.
class KittenSheetArt implements PetSheetArt {
  new _(this._poses);

  static const int _cellWidth = PetSheetFormat.defaultCellWidth;
  static const int _cellHeight = PetSheetFormat.defaultCellHeight;
  static const int _ground = 392;

  /// Where the kitten stands in a cell: 352 wide, in its own proportion,
  /// its feet on the ground line.
  static const double _boxWidth = 352;
  static const double _boxHeight = _boxWidth / KittenDrawing.aspectRatio;
  static const Rect _box = Rect.fromLTWH(
    (_cellWidth - _boxWidth) / 2,
    _ground - _boxHeight,
    _boxWidth,
    _boxHeight,
  );

  /// The frames of each row (milliseconds each), and the poses recorded.
  final Map<String, List<(int, KittenPose)>> _poses;

  @override
  PetSheetManifest get manifest => PetSheetManifest(
    id: 'kitten',
    name: (es: 'Gatito', en: 'Kitten'),
    semantics: (
      es:
          'Un gatito pasea por el paisaje. El nivel de ruido se lee en el '
          'medidor.',
      en:
          'A kitten walks across the landscape. The noise level is on the '
          'meter.',
    ),
    image: 'sheet.png',
    cellWidth: _cellWidth,
    cellHeight: _cellHeight,
    groundLine: _ground,
    author: 'NoisyClass contributors',
    license: 'Own art, drawn in code (see ASSETS_LICENSES.md)',
    rows: [
      for (final MapEntry(key: state, value: frames) in _poses.entries)
        PetSheetRow(
          state: state,
          durations: [for (final (ms, _) in frames) ms],
          mode: PetSheetFormat.modeOf(state)!,
          gentle: state == 'trick-wash-face',
        ),
    ],
  );

  @override
  void paint(Canvas canvas, String state, int frame) =>
      KittenDrawing.paint(canvas, _poses[state]![frame].$2);

  /// Drives a kitten through every state and records its poses.
  static Future<KittenSheetArt> record() async {
    final rig = _Rig();
    await rig.start();
    try {
      final poses = <String, List<(int, KittenPose)>>{};

      // Walking: one stride, facing right.
      while (rig.kitten.pose.facing != 1) {
        await rig.run(0.05);
      }
      poses['walk'] = await rig.sample(
        8,
        PetViewModel.seconds(MotionTokens.kittenStride) / 8,
      );

      // Standing still: the still image, then a blink.
      const still = KittenPose.still(_box);
      poses['idle'] = [(3850, still), (150, _placed(still, eyeOpen: 0.1))];

      // Tricks, each from its start: 12 frames over its length.
      for (final (state, trick) in [
        ('trick-chase-yarn', KittenTrick.chaseYarn),
        ('trick-wash-face', KittenTrick.washFace),
        ('trick-stretch', KittenTrick.stretch),
        ('trick-chase-tail', KittenTrick.chaseTail),
      ]) {
        await rig.startTrick(trick);
        final seconds = rig.kitten.trickSeconds(trick);
        poses[state] = await rig.sample(12, seconds / 11, ms: seconds / 12);
        await rig.run(3);
      }

      // Sad: sitting down when the alert fires, then crying.
      await rig.runUntil(PetActivity.sad, loud: true);
      poses['sad-enter'] = await rig.sample(4, 0.12, loud: true);
      await rig.run(1, loud: true);
      poses['sad'] = await rig.sample(
        8,
        PetViewModel.seconds(MotionTokens.petTear) / 8,
        loud: true,
      );

      // Asleep: curling up when the microphone stops, then breathing.
      await rig.run(3);
      await rig.listening.toggleMicrophone();
      poses['sleep-enter'] = await rig.sample(6, 0.12, listening: false);
      await rig.run(1, listening: false);
      poses['sleep'] = await rig.sample(
        8,
        PetViewModel.seconds(MotionTokens.petBreath) / 8,
        listening: false,
      );

      return KittenSheetArt._({
        for (final state in [
          'walk',
          'idle',
          'sad-enter',
          'sad',
          'sleep-enter',
          'sleep',
          'trick-chase-yarn',
          'trick-wash-face',
          'trick-stretch',
          'trick-chase-tail',
        ])
          state: poses[state]!,
      });
    } finally {
      rig.dispose();
    }
  }

  /// [pose] in the cell's box, facing right, without the shake or the "z".
  static KittenPose _placed(KittenPose pose, {double? eyeOpen}) => KittenPose(
    rect: _box,
    facing: 1,
    bob: pose.bob,
    legLift: pose.legLift,
    tailSwing: pose.tailSwing,
    sit: pose.sit,
    stretch: pose.stretch,
    curl: pose.curl,
    chase: pose.chase,
    turn: pose.turn,
    earDroop: pose.earDroop,
    yarn: pose.yarn,
    yarnShift: pose.yarnShift,
    yarnSpin: pose.yarnSpin,
    bat: pose.bat,
    wash: pose.wash,
    rub: pose.rub,
    lick: pose.lick,
    yawn: pose.yawn,
    activity: pose.activity,
    eyeOpen: eyeOpen ?? pose.eyeOpen,
    smile: pose.smile,
    tears: pose.tears,
    tearPhase: pose.tearPhase,
    snorePhase: null,
    breath: pose.breath,
    shake: 0,
  );
}

/// A kitten with a fake microphone and clock, as in its own tests.
class _Rig {
  final FakeMicrophoneService microphone = FakeMicrophoneService();
  final FakeClock clock = FakeClock();
  late final SettingsRepository settings;
  late final ListeningViewModel listening = listeningViewModel(
    microphone,
    settings: settings,
  );
  late final PlaygroundViewModel playground = playgroundViewModel(
    listening,
    settings: settings,
  );
  late final AlertViewModel alert;
  late final KittenViewModel kitten;

  Future<void> start() async {
    // Quick alerts: 0.5 s over the threshold, no pause between them.
    settings = SettingsRepository(
      initial: const AppSettings(sustainSeconds: 0.5, cooldownSeconds: 0),
    );
    alert = AlertViewModel(
      listening: listening,
      settings: settings,
      playground: playground,
      sounds: AlertSoundRepository(player: FakeAlertSoundPlayer()),
      random: math.Random(7),
      clock: clock.call,
    );
    kitten = KittenViewModel(
      listening: listening,
      alert: alert,
      settings: settings,
      random: math.Random(1),
    )..resize(800, 600);
    await listening.start();
  }

  /// [seconds] of frames every [step] s, loud or silent; with the
  /// microphone off, no samples.
  Future<void> run(
    double seconds, {
    bool loud = false,
    bool listening = true,
    double step = 0.02,
  }) async {
    for (var i = 0; i < (seconds / step).round(); i++) {
      clock.advance(step);
      if (listening) microphone.emit(loud ? loudPcm(rms: 0.3) : silentPcm());
      await pumpEventQueue();
      kitten.advance(step);
    }
  }

  Future<void> runUntil(PetActivity activity, {bool loud = false}) async {
    for (var i = 0; i < 500 && kitten.activity != activity; i++) {
      await run(0.01, loud: loud, step: 0.01);
    }
    expect(kitten.activity, activity);
  }

  /// Taps until it starts [trick].
  Future<void> startTrick(KittenTrick trick) async {
    for (var i = 0; i < 40 && kitten.trick != trick; i++) {
      if (kitten.trick == null) kitten.tap(kitten.petRect.center);
      if (kitten.trick != trick) await run(3);
    }
    expect(kitten.trick, trick);
  }

  /// [count] poses, [every] s apart, from now; each shown for [ms] s
  /// ([every] by default).
  Future<List<(int, KittenPose)>> sample(
    int count,
    double every, {
    double? ms,
    bool loud = false,
    bool listening = true,
  }) async {
    final duration = ((ms ?? every) * 1000).round();
    final poses = <(int, KittenPose)>[];
    for (var frame = 0; frame < count; frame++) {
      if (frame > 0) {
        await run(every, loud: loud, listening: listening, step: every / 4);
      }
      poses.add((duration, KittenSheetArt._placed(kitten.pose)));
    }
    return poses;
  }

  void dispose() {
    kitten.dispose();
    alert.dispose();
    playground.dispose();
    listening.dispose();
  }
}
