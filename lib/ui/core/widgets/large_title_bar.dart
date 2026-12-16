import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/l10n/app_localizations.dart';
import 'package:noisyclass/ui/core/theme/app_spacing.dart';
import 'package:noisyclass/ui/core/theme/app_typography.dart';
import 'package:noisyclass/ui/core/widgets/labeled_control_button.dart';

/// A large title, read as a heading, and "Close", which pops the route:
/// the top of the settings and of the teacher guide.
class LargeTitleBar extends StatelessWidget {
  const new({required this.title, super.key});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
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
          // room for the content (design.md §2.3).
          MediaQuery.withClampedTextScaling(
            maxScaleFactor: AppTypography.titleMaxTextScale,
            child: Semantics(
              header: true,
              child: Text(
                title,
                style: Theme.of(context).textTheme.headlineLarge,
              ),
            ),
          ),
          LabeledControlButton(
            icon: Icons.close_rounded,
            label: AppLocalizations.of(context).settingsClose,
            onPressed: () => Navigator.of(context).maybePop(),
          ),
        ],
      ),
    );
  }
}
