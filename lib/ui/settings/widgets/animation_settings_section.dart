import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/domain/models/app_settings.dart';
import 'package:noisyclass/l10n/app_localizations.dart';
import 'package:noisyclass/ui/settings/view_models/settings_view_model.dart';
import 'package:noisyclass/ui/settings/widgets/ball_count_row.dart';
import 'package:noisyclass/ui/settings/widgets/reduce_motion_row.dart';
import 'package:noisyclass/ui/settings/widgets/settings_section.dart';
import 'package:noisyclass/ui/settings/widgets/settings_slider_row.dart';
import 'package:noisyclass/ui/settings/widgets/theme_picker.dart';

/// Animation: theme, sensitivity (10–200 %; the threshold does not
/// change), number of balls and reduced motion.
class AnimationSettingsSection extends StatelessWidget {
  const new({required this.viewModel, super.key});

  final SettingsViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final settings = viewModel.settings;
    String percent(double value) => l10n.settingsPercent((value * 100).round());

    return SettingsSection(
      title: l10n.settingsSectionAnimation,
      children: [
        ThemePicker(
          selected: settings.themeId,
          onChanged: (id) => unawaited(viewModel.setTheme(id)),
        ),
        SettingsSliderRow(
          label: l10n.settingsSensitivity,
          valueText: percent(settings.sensitivity),
          semanticValue: percent,
          value: settings.sensitivity,
          min: AppSettings.minSensitivity,
          max: AppSettings.maxSensitivity,
          divisions:
              ((AppSettings.maxSensitivity - AppSettings.minSensitivity) /
                      AppSettings.sensitivityStep)
                  .round(),
          onChanged: (value) =>
              unawaited(viewModel.setSensitivity(value, save: false)),
          onChangeEnd: (value) => unawaited(viewModel.setSensitivity(value)),
        ),
        BallCountRow(viewModel: viewModel),
        ReduceMotionRow(viewModel: viewModel),
      ],
    );
  }
}
