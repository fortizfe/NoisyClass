import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/l10n/app_localizations.dart';
import 'package:noisyclass/ui/elephant/view_models/elephant_view_model.dart';
import 'package:noisyclass/ui/elephant/widgets/elephant_painter.dart';
import 'package:noisyclass/ui/fox/widgets/mountain_scenery.dart';
import 'package:noisyclass/ui/pet/widgets/pet_landscape.dart';
import 'package:noisyclass/ui/pet/widgets/pet_view.dart';

/// The play area of the "Little elephant" theme (plan 004, HU-02): the
/// elephant in a [PetView].
class ElephantView extends StatelessWidget {
  const new({required this.viewModel, super.key});

  /// Where it walks: the fox's mountains until its own savanna (HU-03).
  static const PetLandscape landscape = MountainScenery.landscape;

  final ElephantViewModel viewModel;

  @override
  Widget build(BuildContext context) => PetView(
    viewModel: viewModel,
    painter: ElephantPainter(viewModel: viewModel),
    landscape: landscape,
    label: AppLocalizations.of(context).elephantSemantics,
  );
}
