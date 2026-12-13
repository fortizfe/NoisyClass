import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/l10n/app_localizations.dart';
import 'package:noisyclass/ui/settings/view_models/settings_view_model.dart';
import 'package:noisyclass/ui/settings/widgets/settings_section.dart';
import 'package:noisyclass/ui/settings/widgets/settings_switch_row.dart';

/// Countdown (plan 012, HU-01): the ribbon under the noise bar on or off.
/// Off by default; turned off, the countdown is reset.
class CountdownSettingsSection extends StatelessWidget {
  const new({required this.viewModel, super.key});

  final SettingsViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SettingsSection(
      title: l10n.settingsSectionCountdown,
      children: [
        SettingsSwitchRow(
          label: l10n.settingsCountdownEnabled,
          value: viewModel.settings.countdownEnabled,
          onChanged: (value) => unawaited(viewModel.setCountdownEnabled(value)),
        ),
      ],
    );
  }
}
