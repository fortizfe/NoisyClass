import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/ui/core/theme/app_radii.dart';
import 'package:noisyclass/ui/core/theme/app_spacing.dart';
import 'package:noisyclass/ui/core/theme/motion_tokens.dart';
import 'package:noisyclass/ui/core/widgets/glass_surface.dart';
import 'package:noisyclass/ui/core/widgets/reduced_motion.dart';
import 'package:noisyclass/ui/settings/widgets/settings_panel.dart';

/// Expanded: the settings as a glass panel on the right, below the meter
/// strip (it never covers the meter), blurring the balls behind it. It
/// slides in and out from the right (fades with reduced motion). No
/// dimming: the balls stay in view.
class SettingsSidePanel extends StatefulWidget {
  const new({required this.animation, required this.top, super.key});

  final Animation<double> animation;

  /// Where the panel starts (global logical px): the bottom of the meter
  /// strip, as last laid out; null = the screen margin.
  final double? Function() top;

  @override
  State<SettingsSidePanel> createState() => _SettingsSidePanelState();
}

class _SettingsSidePanelState extends State<SettingsSidePanel> {
  double? _top;

  /// The strip is laid out with the window: after a resize its new bottom
  /// is known one frame later.
  void _followStrip() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && widget.top() != _top) setState(() {});
    });
  }

  @override
  Widget build(BuildContext context) {
    // Rebuilt when the window changes size, to follow the strip.
    MediaQuery.sizeOf(context);
    _top = widget.top();
    _followStrip();
    final curved = CurvedAnimation(
      parent: widget.animation,
      curve: MotionTokens.sheetCurve,
      reverseCurve: MotionTokens.sheetCurve.flipped,
    );
    const panel = GlassSurface(
      borderRadius: AppRadii.panel,
      // Over the balls: blurred, like the alert capsule (HU-03).
      floating: true,
      // The scrolled rows stop at the rounded corners.
      child: ClipRRect(
        borderRadius: BorderRadius.all(Radius.circular(AppRadii.panel)),
        child: SettingsPanel(),
      ),
    );

    return Stack(
      children: [
        PositionedDirectional(
          top: (_top ?? 0) + AppSpacing.md,
          end: AppSpacing.screenExpanded,
          bottom: AppSpacing.screenExpanded,
          width: AppSpacing.settingsPanelWidth,
          child: isReducedMotion(context)
              ? FadeTransition(opacity: curved, child: panel)
              : SlideTransition(
                  position: Tween<Offset>(
                    begin: const Offset(1.2, 0),
                    end: Offset.zero,
                  ).animate(curved),
                  child: panel,
                ),
        ),
      ],
    );
  }
}
