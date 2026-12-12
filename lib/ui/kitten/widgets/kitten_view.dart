import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/l10n/app_localizations.dart';
import 'package:noisyclass/ui/kitten/view_models/kitten_view_model.dart';
import 'package:noisyclass/ui/kitten/widgets/kitten_painter.dart';
import 'package:noisyclass/ui/kitten/widgets/rooftops_scenery.dart';
import 'package:noisyclass/ui/pet/widgets/pet_landscape.dart';
import 'package:noisyclass/ui/pet/widgets/pet_view.dart';

/// The play area of the "Kitten" theme (plan 009, HU-01): the kitten in a
/// [PetView], on its city rooftops (HU-02).
class KittenView extends StatelessWidget {
  const new({required this.viewModel, super.key});

  /// Where it walks: the top of a wall in front of its city rooftops
  /// (HU-02).
  static const PetLandscape landscape = RooftopsScenery.landscape;

  final KittenViewModel viewModel;

  @override
  Widget build(BuildContext context) => PetView(
    viewModel: viewModel,
    painter: KittenPainter(viewModel: viewModel),
    landscape: landscape,
    label: AppLocalizations.of(context).kittenSemantics,
  );
}
