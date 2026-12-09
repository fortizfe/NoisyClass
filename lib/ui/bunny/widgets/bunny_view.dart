import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/l10n/app_localizations.dart';
import 'package:noisyclass/ui/bunny/view_models/bunny_view_model.dart';
import 'package:noisyclass/ui/bunny/widgets/bunny_painter.dart';
import 'package:noisyclass/ui/bunny/widgets/meadow_scenery.dart';
import 'package:noisyclass/ui/pet/widgets/pet_view.dart';

/// The play area of the "Little bunny" theme (plan 003, HU-01): the bunny
/// in a [PetView].
class BunnyView extends StatelessWidget {
  const new({required this.viewModel, super.key});

  final BunnyViewModel viewModel;

  @override
  Widget build(BuildContext context) => PetView(
    viewModel: viewModel,
    painter: BunnyPainter(viewModel: viewModel),
    landscape: MeadowScenery.landscape,
    label: AppLocalizations.of(context).bunnySemantics,
  );
}
