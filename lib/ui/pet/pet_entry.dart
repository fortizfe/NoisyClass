import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/data/repositories/settings_repository.dart';
import 'package:noisyclass/domain/models/ball_theme_id.dart';
import 'package:noisyclass/l10n/app_localizations.dart';
import 'package:noisyclass/ui/alert/view_models/alert_view_model.dart';
import 'package:noisyclass/ui/listening/view_models/listening_view_model.dart';
import 'package:noisyclass/ui/pet/view_models/pet_view_model.dart';

/// Makes the view model of a pet (its constructor fits).
typedef PetModelFactory<V> = V Function({
  required ListeningViewModel listening,
  required AlertViewModel alert,
  required SettingsRepository settings,
  required math.Random random,
});

/// One pet of the pet themes, in the registry `Pets` (plan 004, HU-02):
/// everything the app needs to show it without knowing which pet it is.
/// [V] is the pet's view model.
@immutable
class PetEntry<V extends PetViewModel<Object>> {
  const new({
    required this.id,
    required this.label,
    required this.create,
    required this._view,
    required this.preview,
  });

  /// Its theme: chosen, saved and shown by this id.
  final BallThemeId id;

  /// Its name in the theme picker.
  final String Function(AppLocalizations l10n) label;

  /// Makes its view model.
  final PetModelFactory<V> create;

  final Widget Function({required V viewModel, Key? key}) _view;

  /// Its still card in the theme picker: by day (0) or by night (1).
  final CustomPainter Function({double night}) preview;

  /// Its play area, for [viewModel] (one that [create] made).
  Widget view(PetViewModel<Object> viewModel, {Key? key}) =>
      _view(viewModel: viewModel as V, key: key);
}
