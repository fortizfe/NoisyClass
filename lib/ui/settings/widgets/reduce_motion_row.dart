import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/l10n/app_localizations.dart';
import 'package:noisyclass/ui/core/widgets/reduced_motion.dart';
import 'package:noisyclass/ui/settings/view_models/settings_view_model.dart';
import 'package:noisyclass/ui/settings/widgets/settings_switch_row.dart';

/// The app's own reduced-motion switch. When the system asks for reduced
/// motion it shows on and locked, and says why.
class ReduceMotionRow extends StatelessWidget {
  const new({required this.viewModel, super.key});

  final SettingsViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final bySystem = isSystemReducedMotion(context);
    return SettingsSwitchRow(
      label: l10n.settingsReduceMotion,
      help: bySystem ? l10n.settingsReduceMotionBySystem : null,
      value: bySystem || viewModel.settings.reduceMotion,
      onChanged: bySystem
          ? null
          : (value) => unawaited(viewModel.setReduceMotion(value)),
    );
  }
}
