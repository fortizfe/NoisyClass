import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/ui/core/theme/app_breakpoints.dart';
import 'package:noisyclass/ui/core/theme/app_colors.dart';
import 'package:noisyclass/ui/core/theme/app_radii.dart';
import 'package:noisyclass/ui/core/theme/app_spacing.dart';
import 'package:noisyclass/ui/core/theme/motion_tokens.dart';
import 'package:noisyclass/ui/core/widgets/reduced_motion.dart';
import 'package:noisyclass/ui/settings/widgets/settings_anchor.dart';
import 'package:noisyclass/ui/settings/widgets/settings_panel.dart';
import 'package:noisyclass/ui/settings/widgets/settings_side_panel.dart';

/// Opens the settings from [context] (the settings button). Compact: a
/// bottom sheet, 92 % of the height, with a handle to drag it away.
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
      showDragHandle: true,
      backgroundColor: MediaQuery.highContrastOf(context)
          ? colors.glassSolid
          : colors.glass,
      barrierColor: colors.scrim,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppRadii.panel),
        ),
      ),
      sheetAnimationStyle: reduced
          ? AnimationStyle.noAnimation
          : const AnimationStyle(
              duration: MotionTokens.sheet,
              reverseDuration: MotionTokens.sheet,
              curve: MotionTokens.sheetCurve,
            ),
      builder: (_) => const FractionallySizedBox(
        heightFactor: AppSpacing.settingsSheetHeightFactor,
        child: SettingsPanel(),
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
