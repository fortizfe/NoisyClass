import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/ui/core/theme/app_breakpoints.dart';
import 'package:noisyclass/ui/core/theme/app_colors.dart';
import 'package:noisyclass/ui/core/theme/app_spacing.dart';
import 'package:noisyclass/ui/core/theme/motion_tokens.dart';
import 'package:noisyclass/ui/core/widgets/reduced_motion.dart';
import 'package:noisyclass/ui/settings/widgets/settings_anchor.dart';
import 'package:noisyclass/ui/settings/widgets/settings_sheet.dart';
import 'package:noisyclass/ui/settings/widgets/settings_side_panel.dart';

/// Opens the settings from [context] (the settings button). Compact: a
/// glass sheet, 92 % of the height, that can be dragged away.
/// Expanded: a side panel below the meter strip. Both close with "Close",
/// Esc, a tap outside or back (Android, iOS), and return the focus.
Future<void> showSettings(BuildContext context) {
  final reduced = isReducedMotion(context);
  final colors = context.appColors;

  if (!AppBreakpoints.isExpanded(context)) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      // The sheet is the glass of SettingsSheet, blurred.
      backgroundColor: Colors.transparent,
      elevation: 0,
      barrierColor: colors.scrim,
      sheetAnimationStyle: reduced
          ? AnimationStyle.noAnimation
          : const AnimationStyle(
              duration: MotionTokens.sheet,
              reverseDuration: MotionTokens.sheet,
              curve: MotionTokens.sheetCurve,
            ),
      builder: (_) => const FractionallySizedBox(
        heightFactor: AppSpacing.settingsSheetHeightFactor,
        child: SettingsSheet(),
      ),
    );
  }

  return showGeneralDialog<void>(
    context: context,
    barrierDismissible: true,
    barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
    barrierColor: Colors.transparent,
    transitionDuration: reduced ? MotionTokens.fade : MotionTokens.sheet,
    pageBuilder: (_, animation, _) => SettingsSidePanel(
      animation: animation,
      top: () => SettingsAnchor.bottomOf(context),
    ),
  );
}
