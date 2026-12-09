import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/domain/models/app_settings.dart';
import 'package:noisyclass/domain/models/ball_theme_id.dart';
import 'package:noisyclass/l10n/app_localizations.dart';
import 'package:noisyclass/ui/settings/view_models/settings_view_model.dart';
import 'package:noisyclass/ui/settings/widgets/ball_count_row.dart';
import 'package:noisyclass/ui/settings/widgets/reduce_motion_row.dart';
import 'package:noisyclass/ui/settings/widgets/settings_section.dart';
import 'package:noisyclass/ui/settings/widgets/settings_slider_row.dart';
import 'package:noisyclass/ui/settings/widgets/settings_switch_row.dart';
import 'package:noisyclass/ui/settings/widgets/theme_picker.dart';

/// Animation: theme, sensitivity (10–200 %; the threshold does not
/// change), number of balls and reduced motion. With the fox (HU-13) there
/// are no balls: sensitivity and number of balls are hidden, their saved
/// values untouched, and the fox's size shows instead (plan 002, HU-02).
class AnimationSettingsSection extends StatelessWidget {
  const new({required this.viewModel, super.key});

  final SettingsViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final settings = viewModel.settings;
    String percent(double value) => l10n.settingsPercent((value * 100).round());
    final balls = settings.themeId != BallThemeId.fox;

    return SettingsSection(
      title: l10n.settingsSectionAnimation,
      children: [
        ThemePicker(
          selected: settings.themeId,
          onChanged: (id) => unawaited(viewModel.setTheme(id)),
        ),
        if (!balls)
          SettingsSliderRow(
            label: l10n.settingsPetSize,
            valueText: percent(settings.petSize),
            semanticValue: percent,
            value: settings.petSize,
            min: AppSettings.minPetSize,
            max: AppSettings.maxPetSize,
            step: AppSettings.petSizeStep,
            onChanged: (value) =>
                unawaited(viewModel.setPetSize(value, save: false)),
            onChangeEnd: (value) => unawaited(viewModel.setPetSize(value)),
          ),
        if (!balls)
          SettingsSwitchRow(
            label: l10n.settingsAnimatedBackground,
            value: settings.animatedBackground,
            onChanged: (value) =>
                unawaited(viewModel.setAnimatedBackground(value)),
          ),
        if (balls)
          SettingsSliderRow(
            label: l10n.settingsSensitivity,
            valueText: percent(settings.sensitivity),
            semanticValue: percent,
            value: settings.sensitivity,
            min: AppSettings.minSensitivity,
            max: AppSettings.maxSensitivity,
            step: AppSettings.sensitivityStep,
            onChanged: (value) =>
                unawaited(viewModel.setSensitivity(value, save: false)),
            onChangeEnd: (value) => unawaited(viewModel.setSensitivity(value)),
          ),
        if (balls) BallCountRow(viewModel: viewModel),
        ReduceMotionRow(viewModel: viewModel),
      ],
    );
  }
}
