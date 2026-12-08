import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/domain/models/app_settings.dart';
import 'package:noisyclass/l10n/app_localizations.dart';
import 'package:noisyclass/ui/core/theme/motion_tokens.dart';
import 'package:noisyclass/ui/core/widgets/reduced_motion.dart';
import 'package:noisyclass/ui/settings/view_models/settings_view_model.dart';
import 'package:noisyclass/ui/settings/widgets/alert_sound_picker.dart';
import 'package:noisyclass/ui/settings/widgets/settings_section.dart';
import 'package:noisyclass/ui/settings/widgets/settings_slider_row.dart';
import 'package:noisyclass/ui/settings/widgets/settings_switch_row.dart';

/// Alert: on/off and threshold (the same one as the meter's, HU-03); with
/// the alert on, its times and its sound.
class AlertSettingsSection extends StatelessWidget {
  const new({required this.viewModel, super.key});

  final SettingsViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final settings = viewModel.settings;

    return SettingsSection(
      title: l10n.settingsSectionAlert,
      children: [
        SettingsSwitchRow(
          label: l10n.settingsAlertEnabled,
          value: settings.alertEnabled,
          onChanged: (value) => unawaited(viewModel.setAlertEnabled(value)),
        ),
        SettingsSliderRow(
          label: l10n.settingsThreshold,
          valueText: '${settings.threshold}',
          semanticValue: (value) => l10n.settingsThresholdValue(value.round()),
          value: settings.threshold.toDouble(),
          min: AppSettings.minThreshold.toDouble(),
          max: AppSettings.maxThreshold.toDouble(),
          divisions: AppSettings.maxThreshold - AppSettings.minThreshold,
          onChanged: (value) =>
              unawaited(viewModel.setThreshold(value.round(), save: false)),
          onChangeEnd: (value) =>
              unawaited(viewModel.setThreshold(value.round())),
        ),
        AnimatedSwitcher(
          duration: isReducedMotion(context)
              ? Duration.zero
              : MotionTokens.fade,
          switchInCurve: MotionTokens.fadeCurve,
          switchOutCurve: MotionTokens.fadeCurve,
          child: settings.alertEnabled
              ? Column(
                  key: const ValueKey('alert-on'),
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SettingsSliderRow(
                      label: l10n.settingsSustain,
                      valueText: l10n.settingsSecondsShort(
                        settings.sustainSeconds,
                      ),
                      semanticValue: l10n.settingsSeconds,
                      value: settings.sustainSeconds,
                      min: AppSettings.minSustainSeconds,
                      max: AppSettings.maxSustainSeconds,
                      divisions: _divisions(
                        AppSettings.minSustainSeconds,
                        AppSettings.maxSustainSeconds,
                        AppSettings.sustainStep,
                      ),
                      onChanged: (value) => unawaited(
                        viewModel.setSustainSeconds(value, save: false),
                      ),
                      onChangeEnd: (value) =>
                          unawaited(viewModel.setSustainSeconds(value)),
                    ),
                    SettingsSliderRow(
                      label: l10n.settingsCooldown,
                      valueText: l10n.settingsSecondsShort(
                        settings.cooldownSeconds,
                      ),
                      semanticValue: l10n.settingsSeconds,
                      value: settings.cooldownSeconds,
                      min: AppSettings.minCooldownSeconds,
                      max: AppSettings.maxCooldownSeconds,
                      divisions: _divisions(
                        AppSettings.minCooldownSeconds,
                        AppSettings.maxCooldownSeconds,
                        AppSettings.cooldownStep,
                      ),
                      onChanged: (value) => unawaited(
                        viewModel.setCooldownSeconds(value, save: false),
                      ),
                      onChangeEnd: (value) =>
                          unawaited(viewModel.setCooldownSeconds(value)),
                    ),
                    // HU-04: hidden with the times when the alert is off.
                    AlertSoundPicker(viewModel: viewModel),
                  ],
                )
              : const SizedBox.shrink(key: ValueKey('alert-off')),
        ),
      ],
    );
  }

  static int _divisions(double min, double max, double step) =>
      ((max - min) / step).round();
}
