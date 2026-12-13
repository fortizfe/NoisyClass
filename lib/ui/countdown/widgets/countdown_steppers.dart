import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/ui/core/theme/app_colors.dart';
import 'package:noisyclass/ui/core/theme/app_spacing.dart';
import 'package:noisyclass/ui/core/theme/app_typography.dart';
import 'package:noisyclass/ui/core/widgets/text_width.dart';
import 'package:noisyclass/ui/countdown/widgets/countdown_stepper.dart';

/// The countdown control's minutes : seconds (plan 012, HU-02, design.md
/// §9), in one row, centred; stacked (minutes above seconds,
/// no colon) when their figures do not fit the width, never shrunk.
class CountdownSteppers extends StatelessWidget {
  const new({required this.minutes, required this.seconds, super.key});

  final Widget minutes;
  final Widget seconds;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final scaler = MediaQuery.textScalerOf(context)
        .clamp(maxScaleFactor: AppTypography.numberMaxTextScale);
    final colonWidth = textWidth(
      context,
      ':',
      AppTypography.counterExpanded,
      textScaler: scaler,
    );
    final rowWidth =
        2 * CountdownStepper.rowWidth(context) +
        colonWidth +
        2 * AppSpacing.xxs;

    return LayoutBuilder(
      builder: (context, constraints) {
        if (rowWidth > constraints.maxWidth) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                minutes,
                const SizedBox(height: AppSpacing.xs),
                seconds,
              ],
            ),
          );
        }
        return Center(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              minutes,
              ExcludeSemantics(
                child: MediaQuery.withClampedTextScaling(
                  maxScaleFactor: AppTypography.numberMaxTextScale,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.xxs,
                    ),
                    child: SizedBox(
                      height: AppSpacing.minTarget,
                      child: Center(
                        child: Text(
                          ':',
                          style: AppTypography.counterExpanded.copyWith(
                            color: colors.labelSecondary,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              seconds,
            ],
          ),
        );
      },
    );
  }
}
