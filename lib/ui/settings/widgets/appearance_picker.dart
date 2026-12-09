import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/domain/models/app_theme_mode.dart';
import 'package:noisyclass/l10n/app_localizations.dart';
import 'package:noisyclass/ui/core/theme/app_colors.dart';
import 'package:noisyclass/ui/core/theme/app_spacing.dart';
import 'package:noisyclass/ui/settings/view_models/settings_view_model.dart';
import 'package:noisyclass/ui/settings/widgets/settings_section.dart';

/// Appearance (plan 002, HU-05): System (the default), Light or Dark. The
/// whole app changes at once.
class AppearancePicker extends StatelessWidget {
  const new({required this.viewModel, super.key});

  final SettingsViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final style = Theme.of(context).textTheme.titleMedium;
    final colors = context.appColors;
    return SettingsSection(
      title: l10n.settingsSectionAppearance,
      children: [
        RadioGroup<AppThemeMode>(
          groupValue: viewModel.settings.themeMode,
          onChanged: (mode) {
            if (mode != null) unawaited(viewModel.setThemeMode(mode));
          },
          child: Column(
            children: [
              for (final (mode, name) in [
                (AppThemeMode.system, l10n.settingsAppearanceSystem),
                (AppThemeMode.light, l10n.settingsAppearanceLight),
                (AppThemeMode.dark, l10n.settingsAppearanceDark),
              ])
                // Material on every platform: the unselected Cupertino radio
                // is too faint over the grouped fill (< 3:1).
                RadioListTile<AppThemeMode>(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                  ),
                  fillColor: WidgetStateProperty.resolveWith(
                    (states) => states.contains(WidgetState.selected)
                        ? colors.accent
                        : colors.labelSecondary,
                  ),
                  value: mode,
                  title: Text(name, style: style),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
