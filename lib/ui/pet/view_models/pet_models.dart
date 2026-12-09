import 'package:noisyclass/domain/models/ball_theme_id.dart';
import 'package:noisyclass/ui/pet/pet_entry.dart';
import 'package:noisyclass/ui/pet/pets.dart';
import 'package:noisyclass/ui/pet/view_models/pet_view_model.dart';

/// The view model of each pet (plan 004, HU-02), made the first time its
/// theme is shown, with the factory it is given, and kept: a pet comes
/// back as it was.
class PetModels {
  new({required this._create});

  final PetViewModel<Object> Function(PetEntry pet) _create;
  final Map<BallThemeId, PetViewModel<Object>> _models = {};

  /// The view model of the pet of [id].
  PetViewModel<Object> of(BallThemeId id) =>
      _models.putIfAbsent(id, () => _create(Pets.of(id)));

  void dispose() {
    for (final model in _models.values) {
      model.dispose();
    }
    _models.clear();
  }
}
