import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/l10n/app_localizations.dart';
import 'package:noisyclass/ui/pet/view_models/sheet_pet_view_model.dart';
import 'package:noisyclass/ui/pet/widgets/pet_landscape.dart';
import 'package:noisyclass/ui/pet/widgets/pet_view.dart';
import 'package:noisyclass/ui/pet/widgets/sheet_pet_painter.dart';

/// The play area of a pet drawn from its sheet (plan 010, HU-03): the pet
/// in a [PetView], on its [landscape], with its screen reader [label].
class SheetPetView extends StatelessWidget {
  const new({
    required this.viewModel,
    required this.landscape,
    required this.label,
    super.key,
  });

  final SheetPetViewModel viewModel;

  /// Where it walks.
  final PetLandscape landscape;

  /// Its screen reader label, in the app's language.
  final String Function(AppLocalizations l10n) label;

  @override
  Widget build(BuildContext context) => PetView(
    viewModel: viewModel,
    painter: SheetPetPainter(viewModel: viewModel),
    landscape: landscape,
    label: label(AppLocalizations.of(context)),
  );
}
