import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/domain/models/alert_sound.dart';
import 'package:noisyclass/l10n/app_localizations.dart';
import 'package:noisyclass/ui/core/theme/app_colors.dart';
import 'package:noisyclass/ui/core/theme/app_spacing.dart';
import 'package:noisyclass/ui/settings/view_models/settings_view_model.dart';

/// Sound of the alert (HU-04): Shh (the default), Beep or No sound.
/// Choosing one saves it and plays a short preview (none for "No sound").
/// One tab stop; the arrow keys move between the options.
class AlertSoundPicker extends StatelessWidget {
  const new({required this.viewModel, super.key});

  final SettingsViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final textTheme = Theme.of(context).textTheme;
    final colors = context.appColors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.md,
            AppSpacing.sm,
            AppSpacing.md,
            0,
          ),
          child: Semantics(
            header: true,
            child: Text(l10n.settingsAlertSound, style: textTheme.titleMedium),
          ),
        ),
        RadioGroup<AlertSound>(
          groupValue: viewModel.settings.alertSound,
          onChanged: (sound) {
            if (sound != null) unawaited(viewModel.setAlertSound(sound));
          },
          child: Column(
            children: [
              for (final (sound, name) in [
                (AlertSound.shh, l10n.settingsAlertSoundShh),
                (AlertSound.beep, l10n.settingsAlertSoundBeep),
                (AlertSound.none, l10n.settingsAlertSoundNone),
              ])
                // Material on every platform, as in the language picker:
                // the unselected Cupertino radio is too faint (< 3:1).
                RadioListTile<AlertSound>(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                  ),
                  fillColor: WidgetStateProperty.resolveWith(
                    (states) => states.contains(WidgetState.selected)
                        ? colors.accent
                        : colors.labelSecondary,
                  ),
                  value: sound,
                  title: Text(name, style: textTheme.titleMedium),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
