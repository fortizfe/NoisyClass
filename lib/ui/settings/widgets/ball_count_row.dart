import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/domain/physics/ball_count.dart';
import 'package:noisyclass/l10n/app_localizations.dart';
import 'package:noisyclass/ui/settings/view_models/settings_view_model.dart';
import 'package:noisyclass/ui/settings/widgets/settings_slider_row.dart';
import 'package:noisyclass/ui/settings/widgets/settings_switch_row.dart';
import 'package:noisyclass/ui/settings/widgets/settings_value_row.dart';

/// Number of balls: "Automatic" (the default) or a slider from 25 to the
/// most this screen fits.
class BallCountRow extends StatelessWidget {
  const new({required this.viewModel, super.key});

  final SettingsViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final count = viewModel.ballCount;
    final max = viewModel.maxBallCount;
    final manual = !viewModel.automaticBallCount && max > minBallCount;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (manual)
          SettingsSliderRow(
            label: l10n.settingsBallCount,
            valueText: '$count',
            semanticValue: (value) =>
                l10n.settingsBallCountValue(value.round()),
            value: count.toDouble(),
            min: minBallCount.toDouble(),
            max: max.toDouble(),
            divisions: max - minBallCount,
            onChanged: (value) =>
                unawaited(viewModel.setBallCount(value.round(), save: false)),
            onChangeEnd: (value) =>
                unawaited(viewModel.setBallCount(value.round())),
          )
        else
          SettingsValueRow(label: l10n.settingsBallCount, value: '$count'),
        SettingsSwitchRow(
          label: l10n.settingsBallCountAutomatic,
          value: viewModel.automaticBallCount,
          onChanged: (value) =>
              unawaited(viewModel.setAutomaticBallCount(value)),
        ),
      ],
    );
  }
}
