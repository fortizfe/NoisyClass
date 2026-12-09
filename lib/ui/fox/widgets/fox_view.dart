import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/l10n/app_localizations.dart';
import 'package:noisyclass/ui/fox/view_models/fox_view_model.dart';
import 'package:noisyclass/ui/fox/widgets/fox_painter.dart';
import 'package:noisyclass/ui/fox/widgets/mountain_scenery.dart';
import 'package:noisyclass/ui/pet/widgets/pet_view.dart';

/// The play area of the "Little fox" theme (HU-13): the fox in a
/// [PetView].
class FoxView extends StatelessWidget {
  const new({required this.viewModel, super.key});

  final FoxViewModel viewModel;

  @override
  Widget build(BuildContext context) => PetView(
    viewModel: viewModel,
    painter: FoxPainter(viewModel: viewModel),
    landscape: MountainScenery.landscape,
    label: AppLocalizations.of(context).foxSemantics,
  );
}
