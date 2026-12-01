import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/l10n/app_localizations.dart';
import 'package:noisyclass/ui/core/widgets/control_button.dart';
import 'package:noisyclass/ui/core/widgets/labeled_control_button.dart';
import 'package:noisyclass/ui/settings/widgets/show_settings.dart';

/// Opens the settings: an icon in the compact control bar, icon and label
/// in the expanded strip.
class SettingsButton extends StatelessWidget {
  const new({this.showLabel = false, super.key});

  final bool showLabel;

  @override
  Widget build(BuildContext context) {
    final label = AppLocalizations.of(context).settingsTitle;
    void open() => unawaited(showSettings(context));
    return showLabel
        ? LabeledControlButton(
            icon: Icons.settings_rounded,
            label: label,
            onPressed: open,
          )
        : ControlButton(
            icon: Icons.settings_rounded,
            label: label,
            onPressed: open,
          );
  }
}
