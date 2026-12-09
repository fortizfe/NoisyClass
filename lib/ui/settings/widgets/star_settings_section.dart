import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/domain/models/app_settings.dart';
import 'package:noisyclass/l10n/app_localizations.dart';
import 'package:noisyclass/ui/core/theme/motion_tokens.dart';
import 'package:noisyclass/ui/core/widgets/reduced_motion.dart';
import 'package:noisyclass/ui/settings/view_models/settings_view_model.dart';
import 'package:noisyclass/ui/settings/widgets/settings_section.dart';
import 'package:noisyclass/ui/settings/widgets/settings_slider_row.dart';
import 'package:noisyclass/ui/settings/widgets/settings_switch_row.dart';

/// Stars (plan 005, HU-02): the counter on or off and, on, the minutes of
/// calm per star. The interval takes effect when the slider is let go.
class StarSettingsSection extends StatelessWidget {
  const new({required this.viewModel, super.key});

  final SettingsViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final settings = viewModel.settings;

    return SettingsSection(
      title: l10n.settingsSectionStars,
      children: [
        SettingsSwitchRow(
          label: l10n.settingsStarsEnabled,
          value: settings.starsEnabled,
          onChanged: (value) => unawaited(viewModel.setStarsEnabled(value)),
        ),
        // The same fade as the alert's times.
        AnimatedSwitcher(
          duration: isReducedMotion(context)
              ? Duration.zero
              : MotionTokens.fade,
          switchInCurve: MotionTokens.fadeCurve,
          switchOutCurve: MotionTokens.fadeCurve,
          child: settings.starsEnabled
              ? SettingsSliderRow(
                  key: const ValueKey('stars-on'),
                  label: l10n.settingsStarInterval,
                  valueText: l10n.settingsMinutesShort(
                    settings.starIntervalMinutes,
                  ),
                  semanticValue: (value) => l10n.settingsMinutes(value.round()),
                  value: settings.starIntervalMinutes.toDouble(),
                  min: AppSettings.minStarIntervalMinutes.toDouble(),
                  max: AppSettings.maxStarIntervalMinutes.toDouble(),
                  onChanged: (value) => unawaited(
                    viewModel.setStarIntervalMinutes(value, save: false),
                  ),
                  onChangeEnd: (value) =>
                      unawaited(viewModel.setStarIntervalMinutes(value)),
                )
              : const SizedBox.shrink(key: ValueKey('stars-off')),
        ),
      ],
    );
  }
}
