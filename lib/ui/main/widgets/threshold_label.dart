import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/l10n/app_localizations.dart';
import 'package:noisyclass/ui/core/theme/app_colors.dart';

/// "Threshold 60" under the marker (it follows it, never leaving the
/// meter), plus "Alert off" when the alert is turned off (D7). Screen
/// readers get both from the control itself.
class ThresholdLabel extends StatelessWidget {
  const new({required this.threshold, required this.alertEnabled, super.key});

  final int threshold;
  final bool alertEnabled;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final label = l10n.thresholdLabel(threshold);
    return ExcludeSemantics(
      child: Align(
        alignment: AlignmentDirectional(threshold / 50 - 1, 0),
        child: Text(
          alertEnabled ? label : '$label · ${l10n.thresholdAlertOff}',
          style: Theme.of(context).textTheme.bodyMedium!
              .copyWith(color: context.appColors.labelSecondary),
        ),
      ),
    );
  }
}
