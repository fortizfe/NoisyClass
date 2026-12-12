import 'dart:async';

import 'package:noisyclass/data/repositories/pet_sheet_repository.dart';
import 'package:noisyclass/domain/models/ball_theme_id.dart';
import 'package:noisyclass/ui/bunny/view_models/bunny_view_model.dart';
import 'package:noisyclass/ui/bunny/widgets/bunny_preview_painter.dart';
import 'package:noisyclass/ui/bunny/widgets/bunny_view.dart';
import 'package:noisyclass/ui/elephant/view_models/elephant_view_model.dart';
import 'package:noisyclass/ui/elephant/widgets/elephant_preview_painter.dart';
import 'package:noisyclass/ui/elephant/widgets/elephant_view.dart';
import 'package:noisyclass/ui/fox/view_models/fox_view_model.dart';
import 'package:noisyclass/ui/fox/widgets/fox_preview_painter.dart';
import 'package:noisyclass/ui/fox/widgets/fox_view.dart';
import 'package:noisyclass/ui/fox/widgets/mountain_scenery.dart';
import 'package:noisyclass/ui/kitten/view_models/kitten_view_model.dart';
import 'package:noisyclass/ui/kitten/widgets/kitten_preview_painter.dart';
import 'package:noisyclass/ui/kitten/widgets/kitten_view.dart';
import 'package:noisyclass/ui/panda/view_models/panda_view_model.dart';
import 'package:noisyclass/ui/panda/widgets/panda_preview_painter.dart';
import 'package:noisyclass/ui/panda/widgets/panda_view.dart';
import 'package:noisyclass/ui/pet/pet_entry.dart';
import 'package:noisyclass/ui/pet/view_models/sheet_pet_view_model.dart';
import 'package:noisyclass/ui/pet/widgets/sheet_pet_preview_painter.dart';
import 'package:noisyclass/ui/pet/widgets/sheet_pet_view.dart';

/// The registry of pets (plan 004, HU-02): the main screen, the "Pets"
/// group of the theme picker, the pet rows of the settings and the shared
/// pet tests all read it. A new pet: its own files, its `BallThemeId`, and
/// one entry here, in the order the pets arrived.
abstract final class Pets {
  static final List<PetEntry> all = [
    // HU-13
    PetEntry<FoxViewModel>(
      id: BallThemeId.fox,
      label: (l10n) => l10n.themeFox,
      create: FoxViewModel.new,
      view: FoxView.new,
      preview: FoxPreviewPainter.new,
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
    // Plan 010, HU-03: drawn from its pet sheet, on the fox's mountains
    // until it has its own landscape (HU-04).
    PetEntry<SheetPetViewModel>(
      id: BallThemeId.penguin,
      label: (l10n) => l10n.themePenguin,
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
            sheet: _penguinSheet,
          ),
      view: ({required viewModel, key}) => SheetPetView(
        viewModel: viewModel,
        landscape: MountainScenery.landscape,
        label: (l10n) => l10n.penguinSemantics,
        key: key,
      ),
      preview: ({night = 0}) {
        // The picker may show it before its theme: start loading here too.
        unawaited(_penguinSheet.load());
        return SheetPetPreviewPainter(
          sheet: _penguinSheet,
          landscape: MountainScenery.landscape,
          night: night,
        );
      },
    ),
  ];

  /// The little penguin's sheet: decoded once per session, shared by its
  /// play area and its preview (a cache of a bundled asset).
  // ponytail: a static cache next to the registry, not built in lib/app/
  // and never disposed (the image lives for the session). Ceiling: one or
  // two sheet pets. Upgrade path: once the registry needs per-instance
  // state, `AppDependencies` builds one PetSheetRepository per sheet pet
  // and provides them, and `Pets` takes them in.
  static final PetSheetRepository _penguinSheet = PetSheetRepository(
    folder: 'assets/pets/penguin/',
  );

  /// The pet of [id] (a `BallThemeId` with `isPet`).
  static PetEntry of(BallThemeId id) => all.firstWhere((pet) => pet.id == id);
}
