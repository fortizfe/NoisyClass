import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/ui/core/theme/app_breakpoints.dart';
import 'package:noisyclass/ui/core/theme/app_colors.dart';
import 'package:noisyclass/ui/core/theme/app_radii.dart';
import 'package:noisyclass/ui/core/theme/app_spacing.dart';
import 'package:noisyclass/ui/core/theme/motion_tokens.dart';
import 'package:noisyclass/ui/core/widgets/glass_surface.dart';
import 'package:noisyclass/ui/core/widgets/reduced_motion.dart';
import 'package:noisyclass/ui/countdown/widgets/countdown_control.dart';
import 'package:noisyclass/ui/countdown/widgets/countdown_popover.dart';
import 'package:noisyclass/ui/settings/widgets/settings_anchor.dart';

/// Opens the countdown's control from [context] (its time), like
/// `showSettings`. Compact: a floating glass sheet as tall as its content
/// (it scrolls with large text), in the thumb zone. Expanded: a popover
/// below the meter strip, aligned with the time. Both close with Esc, a
/// tap outside or back (Android, iOS) and give the focus back to the time.
Future<void> showCountdownControl(BuildContext context) {
  final reduced = isReducedMotion(context);

  if (!AppBreakpoints.isExpanded(context)) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      elevation: 0,
      barrierColor: context.appColors.scrim,
      sheetAnimationStyle: reduced
          ? AnimationStyle.noAnimation
          : const AnimationStyle(
              duration: MotionTokens.sheet,
              reverseDuration: MotionTokens.sheet,
              curve: MotionTokens.sheetCurve,
            ),
      builder: (_) => const SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.all(AppSpacing.md),
          child: GlassSurface(
            borderRadius: AppRadii.panel,
            floating: true,
            child: SingleChildScrollView(
              padding: EdgeInsets.all(AppSpacing.md),
              child: SizedBox(
                width: double.infinity,
                child: CountdownControl(),
              ),
            ),
          ),
        ),
      ),
    );
  }

  return showGeneralDialog<void>(
    context: context,
    barrierDismissible: true,
    barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
    barrierColor: Colors.transparent,
    // The default transition is 200 ms: MotionTokens.fade. The popover
    // fades itself on its curve: no second, linear fade from the route.
    transitionBuilder: (_, _, _, child) => child,
    pageBuilder: (_, animation, _) => CountdownPopover(
      animation: animation,
      time: () => _rectOf(context),
      stripBottom: () => SettingsAnchor.bottomOf(context),
    ),
  );
}

/// [context]'s box in global logical px, as last laid out.
Rect? _rectOf(BuildContext context) {
  if (!context.mounted) return null;
  final box = context.findRenderObject();
  if (box is! RenderBox || !box.hasSize) return null;
  return box.localToGlobal(Offset.zero) & box.size;
}
