import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/l10n/app_localizations.dart';
import 'package:noisyclass/ui/core/theme/app_spacing.dart';
import 'package:noisyclass/ui/core/theme/app_typography.dart';
import 'package:noisyclass/ui/core/widgets/labeled_control_button.dart';
import 'package:noisyclass/ui/settings/view_models/settings_view_model.dart';
import 'package:noisyclass/ui/settings/widgets/alert_settings_section.dart';
import 'package:noisyclass/ui/settings/widgets/animation_settings_section.dart';
import 'package:noisyclass/ui/settings/widgets/appearance_picker.dart';
import 'package:noisyclass/ui/settings/widgets/countdown_settings_section.dart';
import 'package:noisyclass/ui/settings/widgets/language_picker.dart';
import 'package:noisyclass/ui/settings/widgets/microphone_picker.dart';
import 'package:noisyclass/ui/settings/widgets/reset_settings_button.dart';
import 'package:noisyclass/ui/settings/widgets/star_settings_section.dart';
import 'package:provider/provider.dart';

/// The content of the settings, the same in the sheet (compact) and the
/// side panel (expanded): a large title with "Close" (first in focus
/// order), then the sections, scrolling. Each section is one widget: a
/// new one (or a new row in one) does not touch the others.
class SettingsPanel extends StatefulWidget {
  const new({super.key});

  @override
  State<SettingsPanel> createState() => _SettingsPanelState();
}

class _SettingsPanelState extends State<SettingsPanel> {
  @override
  void initState() {
    super.initState();
    // Microphones come and go: asked again each time the panel opens.
    unawaited(context.read<SettingsViewModel>().loadDevices());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final viewModel = context.watch<SettingsViewModel>();

    final titleBar = Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.xs,
        AppSpacing.xs,
        AppSpacing.xs,
      ),
      // Close goes under the title when both do not fit on a line (large
      // text), so the title never breaks letter by letter.
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        runSpacing: AppSpacing.xxs,
        children: [
          // Already large text: it grows up to 130 % only, so it leaves
          // room for the settings (design.md §2.3).
          MediaQuery.withClampedTextScaling(
            maxScaleFactor: AppTypography.titleMaxTextScale,
            child: Semantics(
              header: true,
              child: Text(
                l10n.settingsTitle,
                style: Theme.of(context).textTheme.headlineLarge,
              ),
            ),
          ),
          LabeledControlButton(
            icon: Icons.close_rounded,
            label: l10n.settingsClose,
            onPressed: () => Navigator.of(context).maybePop(),
          ),
        ],
      ),
    );
    // A handful of rows: built at once, so keyboard focus can reach every
    // one and scroll it into view.
    final rows = SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.xs,
        AppSpacing.md,
        AppSpacing.xl,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AlertSettingsSection(viewModel: viewModel),
          StarSettingsSection(viewModel: viewModel),
          CountdownSettingsSection(viewModel: viewModel),
          AnimationSettingsSection(viewModel: viewModel),
          MicrophonePicker(viewModel: viewModel),
          AppearancePicker(viewModel: viewModel),
          LanguagePicker(viewModel: viewModel),
          ResetSettingsButton(onReset: viewModel.reset),
        ],
      ),
    );

    return Material(
      type: MaterialType.transparency,
      // The title bar first, then the rows in reading order: once the rows
      // scroll under the fixed title bar, Close still comes first.
      child: FocusTraversalGroup(
        policy: OrderedTraversalPolicy(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            FocusTraversalOrder(
              order: const NumericFocusOrder(0),
              child: FocusTraversalGroup(child: titleBar),
            ),
            Expanded(
              child: FocusTraversalOrder(
                order: const NumericFocusOrder(1),
                child: FocusTraversalGroup(child: rows),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
