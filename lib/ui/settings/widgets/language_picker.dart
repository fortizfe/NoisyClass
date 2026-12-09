import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/domain/models/app_language.dart';
import 'package:noisyclass/l10n/app_localizations.dart';
import 'package:noisyclass/ui/settings/view_models/settings_view_model.dart';
import 'package:noisyclass/ui/settings/widgets/settings_radio_group.dart';
import 'package:noisyclass/ui/settings/widgets/settings_section.dart';

/// Language: System (the default), Español or English. Every text changes
/// at once.
class LanguagePicker extends StatelessWidget {
  const new({required this.viewModel, super.key});

  final SettingsViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SettingsSection(
      title: l10n.settingsSectionLanguage,
      children: [
        SettingsRadioGroup<AppLanguage>(
          value: viewModel.settings.language,
          options: [
            (AppLanguage.system, l10n.settingsLanguageSystem),
            (AppLanguage.es, l10n.settingsLanguageEs),
            (AppLanguage.en, l10n.settingsLanguageEn),
          ],
          onChanged: (language) => unawaited(viewModel.setLanguage(language)),
        ),
      ],
    );
  }
}
