import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/l10n/app_localizations.dart';
import 'package:noisyclass/ui/core/widgets/chevron_row.dart';
import 'package:noisyclass/ui/manual/widgets/show_manual.dart';
import 'package:noisyclass/ui/settings/widgets/settings_section.dart';

/// Help: one row, "User guide", that opens the teacher guide over the
/// settings (plan 020). Closing the guide comes back to the settings as
/// they were, with the focus on the row.
class ManualSettingsSection extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SettingsSection(
      title: l10n.manualHelpSection,
      children: [
        ChevronRow(
          title: l10n.manualTitle,
          icon: Icons.menu_book_rounded,
          onPressed: () => unawaited(showManual(context)),
        ),
      ],
    );
  }
}
