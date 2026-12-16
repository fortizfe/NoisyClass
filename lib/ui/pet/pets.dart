import 'dart:async';

import 'package:noisyclass/data/repositories/pet_sheet_repository.dart';
import 'package:noisyclass/domain/models/ball_theme_id.dart';
import 'package:noisyclass/l10n/app_localizations.dart';
import 'package:noisyclass/ui/bunny/widgets/meadow_scenery.dart';
import 'package:noisyclass/ui/elephant/widgets/savanna_scenery.dart';
import 'package:noisyclass/ui/fawn/widgets/snowy_forest_scenery.dart';
import 'package:noisyclass/ui/fox/widgets/mountain_scenery.dart';
import 'package:noisyclass/ui/kitten/widgets/rooftops_scenery.dart';
import 'package:noisyclass/ui/panda/widgets/bamboo_scenery.dart';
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
    // Plan 003, HU-01; drawn from its pet sheet since plan 011, HU-04,
    // still on its carrot meadow.
    _sheetPet(
      id: BallThemeId.bunny,
      label: (l10n) => l10n.themeBunny,
      semantics: (l10n) => l10n.bunnySemantics,
      sheet: _bunnySheet,
      landscape: MeadowScenery.landscape,
    ),
    // Plan 004, HU-02; drawn from its pet sheet since plan 011, HU-05,
    // still on its savanna with a waterhole.
    _sheetPet(
      id: BallThemeId.elephant,
      label: (l10n) => l10n.themeElephant,
      semantics: (l10n) => l10n.elephantSemantics,
      sheet: _elephantSheet,
      landscape: SavannaScenery.landscape,
    ),
    // Plan 008, HU-01; drawn from its pet sheet since plan 011, HU-06,
    // still in its bamboo forest.
    _sheetPet(
      id: BallThemeId.panda,
      label: (l10n) => l10n.themePanda,
      semantics: (l10n) => l10n.pandaSemantics,
      sheet: _pandaSheet,
      landscape: BambooScenery.landscape,
    ),
    // Plan 009, HU-01; drawn from its pet sheet since plan 011, HU-07,
    // still on its city rooftops.
    _sheetPet(
      id: BallThemeId.kitten,
      label: (l10n) => l10n.themeKitten,
      semantics: (l10n) => l10n.kittenSemantics,
      sheet: _kittenSheet,
      landscape: RooftopsScenery.landscape,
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
    // Plan 019, HU-01: drawn from its pet sheet; in its snowy forest,
    // where it snows (HU-02).
    _sheetPet(
      id: BallThemeId.fawn,
      label: (l10n) => l10n.themeFawn,
      semantics: (l10n) => l10n.fawnSemantics,
      sheet: _fawnSheet,
      landscape: SnowyForestScenery.landscape,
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
      // Only its still image: never the whole sheet (plan 011, HU-04).
      unawaited(sheet.loadPreview());
      return SheetPetPreviewPainter(
        sheet: sheet,
        landscape: landscape,
        night: night,
      );
    },
  );

  /// The sheets of the pets drawn from one, shared by each pet's play area
  /// and its preview (a cache of bundled assets). A whole sheet is about
  /// 50 MB decoded: only the pet on screen keeps its own, and the previews
  /// keep only a still image (plan 011, HU-04; see [PetSheetRepository]).
  // ponytail: static, next to the registry, not built in lib/app/. Ceiling:
  // two whole sheets decoded at once (the pet on screen and one being cut
  // for a preview, about 100 MB), whatever the number of sheet pets.
  // Upgrade path: once the registry needs per-instance state,
  // `AppDependencies` builds one PetSheetRepository per sheet pet and
  // provides them.
  static final PetSheetRepository _foxSheet = PetSheetRepository(
    folder: 'assets/pets/fox/',
  );
  static final PetSheetRepository _bunnySheet = PetSheetRepository(
    folder: 'assets/pets/bunny/',
  );
  static final PetSheetRepository _elephantSheet = PetSheetRepository(
    folder: 'assets/pets/elephant/',
  );
  static final PetSheetRepository _pandaSheet = PetSheetRepository(
    folder: 'assets/pets/panda/',
  );
  static final PetSheetRepository _kittenSheet = PetSheetRepository(
    folder: 'assets/pets/kitten/',
  );
  static final PetSheetRepository _penguinSheet = PetSheetRepository(
    folder: 'assets/pets/penguin/',
  );
  static final PetSheetRepository _fawnSheet = PetSheetRepository(
    folder: 'assets/pets/fawn/',
  );

  /// The pet of [id] (a `BallThemeId` with `isPet`).
  static PetEntry of(BallThemeId id) => all.firstWhere((pet) => pet.id == id);
}
