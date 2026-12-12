import 'dart:async';

import 'package:noisyclass/data/repositories/pet_sheet_repository.dart';
import 'package:noisyclass/domain/models/ball_theme_id.dart';
import 'package:noisyclass/l10n/app_localizations.dart';
import 'package:noisyclass/ui/bunny/view_models/bunny_view_model.dart';
import 'package:noisyclass/ui/bunny/widgets/bunny_preview_painter.dart';
import 'package:noisyclass/ui/bunny/widgets/bunny_view.dart';
import 'package:noisyclass/ui/elephant/view_models/elephant_view_model.dart';
import 'package:noisyclass/ui/elephant/widgets/elephant_preview_painter.dart';
import 'package:noisyclass/ui/elephant/widgets/elephant_view.dart';
import 'package:noisyclass/ui/fox/widgets/mountain_scenery.dart';
import 'package:noisyclass/ui/kitten/view_models/kitten_view_model.dart';
import 'package:noisyclass/ui/kitten/widgets/kitten_preview_painter.dart';
import 'package:noisyclass/ui/kitten/widgets/kitten_view.dart';
import 'package:noisyclass/ui/panda/view_models/panda_view_model.dart';
import 'package:noisyclass/ui/panda/widgets/panda_preview_painter.dart';
import 'package:noisyclass/ui/panda/widgets/panda_view.dart';
import 'package:noisyclass/ui/penguin/widgets/ice_floe_scenery.dart';
import 'package:noisyclass/ui/pet/pet_entry.dart';
import 'package:noisyclass/ui/pet/view_models/sheet_pet_view_model.dart';
import 'package:noisyclass/ui/pet/widgets/pet_landscape.dart';
import 'package:noisyclass/ui/pet/widgets/sheet_pet_preview_painter.dart';
import 'package:noisyclass/ui/pet/widgets/sheet_pet_view.dart';

/// The registry of pets (plan 004, HU-02): the main screen, the "Pets"
/// group of the theme picker, the pet rows of the settings and the shared
/// pet tests all read it. A new pet: its own files, its `BallThemeId`, and
/// one entry here, in the order the pets arrived.
abstract final class Pets {
  static final List<PetEntry> all = [
    // HU-13; drawn from its pet sheet since plan 011, HU-03, still on its
    // mountains.
    _sheetPet(
      id: BallThemeId.fox,
      label: (l10n) => l10n.themeFox,
      semantics: (l10n) => l10n.foxSemantics,
      sheet: _foxSheet,
      landscape: MountainScenery.landscape,
    ),
    // Plan 003, HU-01
    PetEntry<BunnyViewModel>(
      id: BallThemeId.bunny,
      label: (l10n) => l10n.themeBunny,
      create: BunnyViewModel.new,
      view: BunnyView.new,
      preview: BunnyPreviewPainter.new,
    ),
    // Plan 004, HU-02
    PetEntry<ElephantViewModel>(
      id: BallThemeId.elephant,
      label: (l10n) => l10n.themeElephant,
      create: ElephantViewModel.new,
      view: ElephantView.new,
      preview: ElephantPreviewPainter.new,
    ),
    // Plan 008, HU-01
    PetEntry<PandaViewModel>(
      id: BallThemeId.panda,
      label: (l10n) => l10n.themePanda,
      create: PandaViewModel.new,
      view: PandaView.new,
      preview: PandaPreviewPainter.new,
    ),
    // Plan 009, HU-01
    PetEntry<KittenViewModel>(
      id: BallThemeId.kitten,
      label: (l10n) => l10n.themeKitten,
      create: KittenViewModel.new,
      view: KittenView.new,
      preview: KittenPreviewPainter.new,
    ),
    // Plan 010, HU-03: drawn from its pet sheet; on its polar ice floe
    // (HU-04).
    _sheetPet(
      id: BallThemeId.penguin,
      label: (l10n) => l10n.themePenguin,
      semantics: (l10n) => l10n.penguinSemantics,
      sheet: _penguinSheet,
      landscape: IceFloeScenery.landscape,
    ),
  ];

  /// A pet drawn from [sheet] on [landscape] (plan 010): its play area and
  /// its preview share the sheet, with [semantics] as its screen reader
  /// label.
  static PetEntry<SheetPetViewModel> _sheetPet({
    required BallThemeId id,
    required String Function(AppLocalizations l10n) label,
    required String Function(AppLocalizations l10n) semantics,
    required PetSheetRepository sheet,
    required PetLandscape landscape,
  }) => PetEntry<SheetPetViewModel>(
    id: id,
    label: label,
    create:
        ({
          required listening,
          required alert,
          required settings,
          required random,
        }) => SheetPetViewModel(
          listening: listening,
          alert: alert,
          settings: settings,
          random: random,
          sheet: sheet,
        ),
    view: ({required viewModel, key}) => SheetPetView(
      viewModel: viewModel,
      landscape: landscape,
      label: semantics,
      key: key,
    ),
    preview: ({night = 0}) {
      // The picker may show it before its theme: start loading here too.
      unawaited(sheet.load());
      return SheetPetPreviewPainter(
        sheet: sheet,
        landscape: landscape,
        night: night,
      );
    },
  );

  /// The sheets of the pets drawn from one: each decoded once per session,
  /// shared by its play area and its preview (a cache of a bundled asset).
  /// Only the one of the chosen theme, and those of the previews the
  /// theme picker shows, load.
  // ponytail: a static cache next to the registry, not built in lib/app/
  // and never disposed (the image lives for the session). A sheet of the
  // default 12 × 10 cells of 312 × 338 is 3744 × 3380 RGBA: about 50 MB
  // decoded. Ceiling: two sheets decoded at once (about 100 MB: the chosen
  // pet and one more from the picker); plan 011, HU-04 pays it before a
  // third sheet arrives. Upgrade path: the picker's previews decode only
  // the idle cell (a small image of their own), and a sheet that is not
  // the chosen theme's is released when the picker closes; then
  // `AppDependencies` builds one PetSheetRepository per sheet pet and
  // provides them.
  static final PetSheetRepository _foxSheet = PetSheetRepository(
    folder: 'assets/pets/fox/',
  );
  static final PetSheetRepository _penguinSheet = PetSheetRepository(
    folder: 'assets/pets/penguin/',
  );

  /// The pet of [id] (a `BallThemeId` with `isPet`).
  static PetEntry of(BallThemeId id) => all.firstWhere((pet) => pet.id == id);
}
