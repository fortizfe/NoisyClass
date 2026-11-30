import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/l10n/app_localizations.dart';
import 'package:noisyclass/ui/core/theme/app_colors.dart';
import 'package:noisyclass/ui/core/theme/app_spacing.dart';

/// "Noise level", or "▲ Above the threshold" in the over colour while the
/// level is past it: never colour alone (design.md §2.1). One line in both
/// cases, so nothing moves when it changes. Screen readers get it from the
/// meter's label.
class MeterCaption extends StatelessWidget {
  const new({required this.over, super.key});

  final bool over;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.appColors;
    final style = Theme.of(context).textTheme.bodyMedium!;
    // Same row in both states, as tall as the icon: nothing moves.
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (over)
          Icon(
            Icons.arrow_drop_up_rounded,
            size: AppSpacing.xl,
            color: colors.over,
          )
        else
          const SizedBox(height: AppSpacing.xl),
        Flexible(
          child: Text(
            over ? l10n.thresholdAbove : l10n.meterLabel,
            style: style.copyWith(
              color: over ? colors.over : colors.labelSecondary,
            ),
          ),
        ),
      ],
    );
  }
}
