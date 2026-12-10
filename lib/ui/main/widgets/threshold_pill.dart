import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/l10n/app_localizations.dart';
import 'package:noisyclass/ui/core/theme/app_colors.dart';
import 'package:noisyclass/ui/core/theme/app_spacing.dart';
import 'package:noisyclass/ui/core/theme/app_typography.dart';

/// The threshold over the meter bar (plan 007 HU-01): a capsule with a
/// vertical mark and "Threshold 60" beside it (right of the mark when
/// [textOnRight], left otherwise), plus "Alert off" when the alert is
/// turned off (D7), on one line that fades if it does not fit. The mark's
/// centre is `xs + thresholdMarkWidth / 2` from the capsule's edge on the
/// mark side, where `ThresholdGeometry` expects it. At least
/// [AppSpacing.minTarget] tall to grab; a focus ring around the capsule
/// when [focused]. Screen readers get the text from the slider itself.
class ThresholdPill extends StatelessWidget {
  const new({
    required this.threshold,
    required this.alertEnabled,
    required this.textOnRight,
    required this.focused,
    super.key,
  });

  final int threshold;
  final bool alertEnabled;
  final bool textOnRight;
  final bool focused;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.appColors;
    final label = l10n.thresholdLabel(threshold);
    const ringInset = -(AppSpacing.focusRingGap + AppSpacing.focusRingWidth);

    final mark = SizedBox(
      width: AppSpacing.thresholdMarkWidth,
      height: AppSpacing.thresholdMarkHeight,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.thresholdMarkerOutline,
          borderRadius: BorderRadius.circular(
            AppSpacing.thresholdMarkWidth / 2,
          ),
        ),
      ),
    );
    final text = Flexible(
      child: Text(
        alertEnabled ? label : '$label · ${l10n.thresholdAlertOff}',
        maxLines: 1,
        softWrap: false,
        overflow: TextOverflow.fade,
        style: AppTypography.thresholdPill.copyWith(
          color: colors.thresholdMarkerOutline,
        ),
      ),
    );
    const gap = SizedBox(width: AppSpacing.xs);

    final capsule = DecoratedBox(
      decoration: ShapeDecoration(
        // Only the fill is dimmed with the alert off: the text stays
        // ≥ 4.5:1 over whatever is behind it (design.md §2).
        color: alertEnabled
            ? colors.thresholdMarker
            : colors.thresholdMarker.withValues(
                alpha:
                    colors.thresholdMarker.a * AppColors.thresholdDimmedOpacity,
              ),
        shape: StadiumBorder(
          side: BorderSide(
            color: colors.thresholdMarkerOutline,
            width: AppSpacing.thresholdMarkerOutline,
            strokeAlign: BorderSide.strokeAlignOutside,
          ),
        ),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          minHeight: AppSpacing.thresholdPillHeight,
        ),
        child: Padding(
          padding: EdgeInsets.only(
            left: textOnRight ? AppSpacing.xs : AppSpacing.sm,
            right: textOnRight ? AppSpacing.sm : AppSpacing.xs,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: textOnRight ? [mark, gap, text] : [text, gap, mark],
          ),
        ),
      ),
    );

    return ExcludeSemantics(
      // A transparent target at least 48 tall, the capsule centred in it.
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: AppSpacing.minTarget),
        child: Center(
          widthFactor: 1,
          heightFactor: 1,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              capsule,
              if (focused)
                Positioned.fill(
                  left: ringInset,
                  top: ringInset,
                  right: ringInset,
                  bottom: ringInset,
                  child: IgnorePointer(
                    child: DecoratedBox(
                      decoration: ShapeDecoration(
                        shape: StadiumBorder(
                          side: BorderSide(
                            color: colors.focusRing,
                            width: AppSpacing.focusRingWidth,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
