import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/ui/core/theme/app_colors.dart';

/// Neutral glass chrome over the canvas (design.md §3): translucent fill,
/// hairline edge and a soft shadow. High
/// contrast turns it solid with a defined border.
///
/// No blur: the chrome sits over a static background. ponytail: HU-03 adds
/// a blurred variant for the alert capsule; the bright top highlight of
/// design.md (a non-uniform border cannot be rounded) comes with it.
class GlassSurface extends StatelessWidget {
  const new({
    required this.child,
    required this.borderRadius,
    this.padding = EdgeInsets.zero,
    super.key,
  });

  final Widget child;
  final double borderRadius;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final highContrast = MediaQuery.highContrastOf(context);
    final radius = BorderRadius.circular(borderRadius);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: highContrast ? colors.glassSolid : colors.glass,
        borderRadius: radius,
        border: Border.all(
          color: highContrast ? colors.highContrastEdge : colors.glassEdge,
          width: highContrast ? 1 : 0.5,
        ),
        boxShadow: [
          BoxShadow(
            color: colors.shadow,
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Padding(padding: padding, child: child),
    );
  }
}
