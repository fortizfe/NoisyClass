import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:noisyclass/domain/kitten/kitten_trick.dart';
import 'package:noisyclass/domain/pet/pet_activity.dart';
import 'package:noisyclass/domain/pet_sheet/pet_sheet_format.dart';
import 'package:noisyclass/domain/pet_sheet/pet_sheet_manifest.dart';
import 'package:noisyclass/domain/pet_sheet/pet_sheet_row.dart';
import 'package:noisyclass/ui/core/theme/motion_tokens.dart';
import 'package:noisyclass/ui/kitten/view_models/kitten_pose.dart';
import 'package:noisyclass/ui/kitten/view_models/kitten_view_model.dart';
import 'package:noisyclass/ui/kitten/widgets/kitten_drawing.dart';
import 'package:noisyclass/ui/pet/view_models/pet_view_model.dart';

import '../../../tool/pet_sheet/pet_sheet_art.dart';
import 'kitten_sheet_rig.dart';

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
  static const int _ground = 318;

  /// Where the kitten stands in a cell: 286 wide, in its own proportion,
  /// its feet on the ground line.
  static const double _boxWidth = 286;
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
    final rig = KittenSheetRig();
    await rig.start();
    try {
      final poses = <String, List<(int, KittenPose)>>{};

      // Walking: one stride, facing right.
      for (var i = 0; i < 400 && rig.kitten.pose.facing != 1; i++) {
        await rig.run(0.05);
      }
      expect(rig.kitten.pose.facing, 1, reason: 'the kitten never faced right');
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
          state: [for (final (ms, pose) in poses[state]!) (ms, _placed(pose))],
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
