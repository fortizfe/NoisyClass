import 'dart:async';
import 'dart:ui' as ui;

import 'package:noisyclass/data/repositories/pet_sheet_repository.dart';
import 'package:noisyclass/domain/pet/pet_activity.dart';
import 'package:noisyclass/domain/pet_sheet/pet_sheet_format.dart';
import 'package:noisyclass/domain/pet_sheet/pet_sheet_player.dart';
import 'package:noisyclass/domain/pet_sheet/pet_sheet_row.dart';
import 'package:noisyclass/ui/pet/view_models/pet_view_model.dart';

/// What the painter draws of a sheet pet in a frame: the `source` cell of
/// the decoded `image` into `target` (its ground line on the area's floor),
/// `mirrored` facing left, moved by `shake`, with its "z" at `snorePhase`.
typedef SheetPetPose = ({
  ui.Image image,
  ui.Rect source,
  ui.Rect target,
  bool mirrored,
  int facing,
  double shake,
  double? snorePhase,
});

/// A pet drawn from its pet sheet (NoisyClass Pet Sheet v1, plan 010,
/// HU-03): the brain, sadness, sleep, sky, size, tap, shake and "z" of
/// every pet, and a [PetSheetPlayer] that picks the sheet's row and frame.
///
/// Its tricks are its sheet's: it learns them when the sheet has loaded.
/// Until then, or if the sheet fails, nothing is drawn (only the
/// landscape), but it still walks, gets sad and sleeps. It does not move
/// along its track nor take taps while it gets up or wakes.
class SheetPetViewModel extends PetViewModel<PetSheetRow> {
  new({
    required super.listening,
    required super.alert,
    required super.settings,
    required super.random,
    required this.sheet,
  }) : super(tricks: const [], gentleTrick: null) {
    sheet.addListener(_onSheet);
    _onSheet();
  }

  /// Its sheet, shared with its preview: the whole sheet is loaded while
  /// the pet is on screen and released when it leaves (plan 011, HU-04).
  final PetSheetRepository sheet;
  PetSheetPlayer? _player;

  void _onSheet() {
    final loaded = sheet.sheet;
    if (loaded == null || _player != null) return;
    final rows = loaded.manifest.rows;
    final tricks = [
      for (final row in rows)
        if (PetSheetFormat.isTrick(row.state)) row,
    ];
    teachTricks(tricks, tricks.firstWhere((row) => row.gentle));
    _player = PetSheetPlayer(loaded.manifest)..settle(activity);
  }

  /// From the top of the cell to the ground line: the strip under the
  /// ground is drawn below the floor, where the area cuts it off.
  @override
  double get aspectRatio => switch (sheet.sheet?.manifest) {
    final manifest? => manifest.cellWidth / manifest.groundLine,
    null => PetSheetFormat.defaultCellWidth / PetSheetFormat.defaultCellHeight,
  };

  /// Every pose, the hops included, is inside its cell.
  @override
  double get maxLift => 0;

  @override
  double trickSeconds(PetSheetRow trick) => trick.totalMs / 1000;

  /// It does not slide along while it gets up or wakes.
  @override
  double gait(double dt) => (_player?.settling ?? false) ? 0 : 1;

  /// Its postures are in its sheet.
  @override
  void blendPosture(double share) {}

  @override
  void resetPosture() => _player?.settle(PetActivity.walking);

  @override
  bool tap(ui.Offset at) {
    final player = _player;
    if (player == null || player.settling) return false;
    return super.tap(at);
  }

  @override
  void advance(double dt) {
    super.advance(dt);
    _player?.advance(
      dt,
      activity: activity,
      trick: trick,
      trickProgress: trickProgress,
      facing: facing,
      reducedMotion: reducedMotion,
    );
  }

  /// What to draw now; null while its sheet loads or if it failed.
  SheetPetPose? get pose {
    final loaded = sheet.sheet;
    final player = _player;
    if (loaded == null || player == null) return null;
    final manifest = loaded.manifest;
    final PetSheetFrame(:row, :frame, :mirrored) = player.current;
    final width = manifest.cellWidth.toDouble();
    final height = manifest.cellHeight.toDouble();
    final rect = petRect;
    return (
      image: loaded.image,
      source: ui.Rect.fromLTWH(
        frame * width,
        manifest.rows.indexOf(row) * height,
        width,
        height,
      ),
      target: ui.Rect.fromLTWH(
        rect.left,
        rect.top,
        rect.width,
        rect.height * manifest.cellHeight / manifest.groundLine,
      ),
      mirrored: mirrored,
      facing: facing,
      shake: shake,
      snorePhase: snorePhase,
    );
  }

  @override
  void onShown() => unawaited(sheet.load());

  @override
  void onHidden() => sheet.release();

  @override
  void dispose() {
    sheet.removeListener(_onSheet);
    super.dispose();
  }
}
