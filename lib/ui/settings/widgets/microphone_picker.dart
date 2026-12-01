import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/domain/models/input_device_option.dart';
import 'package:noisyclass/l10n/app_localizations.dart';
import 'package:noisyclass/ui/core/theme/app_colors.dart';
import 'package:noisyclass/ui/core/theme/app_spacing.dart';
import 'package:noisyclass/ui/settings/view_models/settings_view_model.dart';
import 'package:noisyclass/ui/settings/widgets/microphone_names.dart';
import 'package:noisyclass/ui/settings/widgets/settings_section.dart';
import 'package:noisyclass/ui/settings/widgets/settings_value_row.dart';

/// The microphone: a list with the system default and every input device
/// when there are two or more; the only one, without a choice; or, where
/// the platform picks it (iOS), "System microphone" and why.
class MicrophonePicker extends StatelessWidget {
  const new({required this.viewModel, super.key});

  final SettingsViewModel viewModel;

  /// The "System default" entry of the list (an id no device has).
  static const String _systemDefault = '\u0000system-default';

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final devices = viewModel.devices;

    return SettingsSection(
      title: l10n.settingsSectionMicrophone,
      children: [
        if (!viewModel.platformCanChooseDevice) ...[
          SettingsValueRow(
            label: l10n.settingsMicrophone,
            value: l10n.settingsMicrophoneSystem,
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.xxs,
              AppSpacing.md,
              AppSpacing.sm,
            ),
            child: Text(
              l10n.settingsMicrophoneSystemHelp,
              style: Theme.of(context).textTheme.bodySmall!
                  .copyWith(color: context.appColors.labelSecondary),
            ),
          ),
        ] else if (viewModel.canChooseDevice)
          _list(context, devices!)
        else
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: SettingsValueRow(
              label: l10n.settingsMicrophone,
              // Still loading (a blink): the row keeps its height.
              value: devices == null
                  ? ''
                  : devices.firstOrNull?.label ?? l10n.settingsMicrophoneSystem,
            ),
          ),
      ],
    );
  }

  Widget _list(BuildContext context, List<InputDeviceOption> devices) {
    final l10n = AppLocalizations.of(context);
    final textTheme = Theme.of(context).textTheme;
    // A browser may list one id twice.
    final ids = <String>{};
    final unique = [
      for (final device in devices)
        if (ids.add(device.id)) device,
    ];
    final names = microphoneNames(unique, l10n);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      child: Semantics(
        label: l10n.settingsMicrophone,
        child: DropdownButtonHideUnderline(
          child: DropdownButton<String>(
            isExpanded: true,
            itemHeight: null,
            style: textTheme.bodyLarge,
            value: viewModel.selectedDeviceId ?? _systemDefault,
            items: [
              DropdownMenuItem(
                value: _systemDefault,
                child: Text(l10n.settingsMicrophoneDefault),
              ),
              for (final (i, device) in unique.indexed)
                DropdownMenuItem(value: device.id, child: Text(names[i])),
            ],
            onChanged: (id) => unawaited(
              viewModel.setInputDevice(id == _systemDefault ? null : id),
            ),
          ),
        ),
      ),
    );
  }
}
