import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/ui/core/theme/app_colors.dart';
import 'package:noisyclass/ui/core/theme/app_materials.dart';
import 'package:noisyclass/ui/core/widgets/glass_highlight_painter.dart';

/// Neutral glass chrome over the canvas (design.md §3): translucent fill,
/// hairline edge and a soft shadow. High contrast turns it solid with a
/// defined border.
///
/// By default no blur: the chrome sits over a static background. [floating]
/// glass passes over moving balls (the alert capsule): it blurs what is
/// behind it, casts the big shadow and catches light on its top edge.
///
/// [presence] (0–1) materialises the glass: blur, fill, edge and shadow
/// grow together. Used instead of an `Opacity` around it, which would hide
/// what the blur needs to see.
class GlassSurface extends StatelessWidget {
  const new({
    required this.child,
    required this.borderRadius,
    this.padding = EdgeInsets.zero,
    this.floating = false,
    this.presence = 1,
    super.key,
  });

  final Widget child;
  final double borderRadius;
  final EdgeInsetsGeometry padding;
  final bool floating;
  final double presence;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final highContrast = MediaQuery.highContrastOf(context);
    final radius = BorderRadius.circular(borderRadius);
    final amount = presence.clamp(0.0, 1.0);
    Color faded(Color color) => color.withValues(alpha: color.a * amount);

    final shadow = BoxDecoration(
      borderRadius: radius,
      boxShadow: [
        BoxShadow(
          color: faded(floating ? colors.shadowLarge : colors.shadow),
          blurRadius: floating
              ? AppMaterials.shadowLargeBlur
              : AppMaterials.shadowBlur,
          offset: floating
              ? AppMaterials.shadowLargeOffset
              : AppMaterials.shadowOffset,
        ),
      ],
    );
    Widget surface = DecoratedBox(
      decoration: BoxDecoration(
        color: faded(highContrast ? colors.glassSolid : colors.glass),
        borderRadius: radius,
        border: Border.all(
          color: faded(
            highContrast ? colors.highContrastEdge : colors.glassEdge,
          ),
          width: highContrast
              ? AppMaterials.edgeWidthHighContrast
              : AppMaterials.edgeWidth,
        ),
      ),
      child: Padding(padding: padding, child: child),
    );

    if (floating && !highContrast) {
      surface = CustomPaint(
        foregroundPainter: GlassHighlightPainter(
          color: faded(colors.glassHighlight),
          borderRadius: borderRadius,
          width: AppMaterials.edgeWidth,
        ),
        child: surface,
      );
      final sigma = AppMaterials.floatingBlurSigma * amount;
      if (sigma > 0) {
        // Clipped so the blur stays inside the glass; the shadow is
        // painted outside the clip.
        surface = ClipRRect(
          borderRadius: radius,
          child: BackdropFilter(
            filter: ui.ImageFilter.blur(sigmaX: sigma, sigmaY: sigma),
            child: surface,
          ),
        );
      }
    }
    return DecoratedBox(decoration: shadow, child: surface);
  }
}
