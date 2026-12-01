import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/l10n/app_localizations.dart';
import 'package:noisyclass/ui/core/theme/app_colors.dart';
import 'package:noisyclass/ui/core/theme/app_spacing.dart';
import 'package:noisyclass/ui/main/widgets/threshold_focus_shape.dart';
import 'package:noisyclass/ui/main/widgets/threshold_marker_shape.dart';
import 'package:noisyclass/ui/main/widgets/threshold_track_shape.dart';

/// The threshold control on the meter (HU-03): the SDK slider (keyboard
/// arrows, screen-reader adjust actions) drawn as a marker over the bar,
/// 0–100 in steps of 1. Only the marker can be dragged: a stray tap on the
/// bar never moves it. With the alert off it stays visible and movable,
/// dimmed (D7).
class ThresholdSlider extends StatelessWidget {
  const new({
    required this.threshold,
    required this.alertEnabled,
    required this.barThickness,
    required this.onChanged,
    super.key,
  });

  final int threshold;
  final bool alertEnabled;

  /// Height of the meter bar under it; the marker is twice as tall.
  final double barThickness;
  final ValueChanged<int> onChanged;

  /// The bar sits this far inside the control on each side: half the
  /// marker's touch area.
  static const double inset = AppSpacing.minTarget / 2;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.appColors;
    final markerSize = Size(AppSpacing.thresholdMarkerWidth, 2 * barThickness);

    return SliderTheme(
      data: SliderThemeData(
        trackShape: ThresholdTrackShape(thickness: barThickness, inset: inset),
        thumbShape: ThresholdMarkerShape(
          size: markerSize,
          color: colors.thresholdMarker,
          outline: colors.thresholdMarkerOutline,
          outlineWidth: AppSpacing.thresholdMarkerOutline,
          opacity: alertEnabled ? 1 : AppColors.thresholdDimmedOpacity,
        ),
        overlayShape: ThresholdFocusShape(
          touchSize: const Size.square(AppSpacing.minTarget),
          markerSize: markerSize,
          color: colors.focusRing,
          width: AppSpacing.focusRingWidth,
          gap: AppSpacing.focusRingGap,
        ),
        tickMarkShape: SliderTickMarkShape.noTickMark,
        showValueIndicator: ShowValueIndicator.never,
        allowedInteraction: SliderInteraction.slideThumb,
        padding: EdgeInsets.zero,
      ),
      child: SizedBox(
        height: AppSpacing.minTarget,
        child: Slider(
          value: threshold.toDouble(),
          max: 100,
          divisions: 100,
          onChanged: (value) => onChanged(value.round()),
          semanticFormatterCallback: (value) => alertEnabled
              ? l10n.thresholdSemantics(value.round())
              : l10n.thresholdOffSemantics(value.round()),
        ),
      ),
    );
  }
}
