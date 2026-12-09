import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/domain/models/app_theme_mode.dart';
import 'package:noisyclass/l10n/app_localizations.dart';
import 'package:noisyclass/ui/settings/view_models/settings_view_model.dart';
import 'package:noisyclass/ui/settings/widgets/settings_radio_group.dart';
import 'package:noisyclass/ui/settings/widgets/settings_section.dart';

/// Appearance (plan 002, HU-05): System (the default), Light or Dark. The
/// whole app changes at once.
class AppearancePicker extends StatelessWidget {
  const new({required this.viewModel, super.key});

  final SettingsViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SettingsSection(
      title: l10n.settingsSectionAppearance,
      children: [
        SettingsRadioGroup<AppThemeMode>(
          value: viewModel.settings.themeMode,
          options: [
            (AppThemeMode.system, l10n.settingsAppearanceSystem),
            (AppThemeMode.light, l10n.settingsAppearanceLight),
            (AppThemeMode.dark, l10n.settingsAppearanceDark),
          ],
          onChanged: (mode) => unawaited(viewModel.setThemeMode(mode)),
        ),
      ],
    );
  }
}
