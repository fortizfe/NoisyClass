import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/l10n/app_localizations.dart';
import 'package:noisyclass/ui/fox/widgets/mountain_scenery.dart';
import 'package:noisyclass/ui/panda/view_models/panda_view_model.dart';
import 'package:noisyclass/ui/panda/widgets/panda_painter.dart';
import 'package:noisyclass/ui/pet/widgets/pet_landscape.dart';
import 'package:noisyclass/ui/pet/widgets/pet_view.dart';

/// The play area of the "Little panda" theme (plan 008, HU-01): the panda
/// in a [PetView].
class PandaView extends StatelessWidget {
  const new({required this.viewModel, super.key});

  /// Where it walks: the fox's mountains until its bamboo forest (HU-02).
  static const PetLandscape landscape = MountainScenery.landscape;

  final PandaViewModel viewModel;

  @override
  Widget build(BuildContext context) => PetView(
    viewModel: viewModel,
    painter: PandaPainter(viewModel: viewModel),
    landscape: landscape,
    label: AppLocalizations.of(context).pandaSemantics,
  );
}
