import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/ui/core/theme/app_colors.dart';
import 'package:noisyclass/ui/core/theme/app_radii.dart';
import 'package:noisyclass/ui/core/theme/app_spacing.dart';
import 'package:noisyclass/ui/core/widgets/glass_surface.dart';
import 'package:noisyclass/ui/settings/widgets/settings_panel.dart';

/// Compact: the settings as a floating glass sheet that blurs the balls
/// behind it, with a handle on top (the whole sheet can be dragged away).
/// The glass runs one corner radius past the bottom edge, so only its top
/// corners are rounded.
class SettingsSheet extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final height = constraints.maxHeight + AppRadii.panel;
        return OverflowBox(
          alignment: Alignment.topCenter,
          minHeight: height,
          maxHeight: height,
          child: GlassSurface(
            borderRadius: AppRadii.panel,
            floating: true,
            padding: const EdgeInsets.only(bottom: AppRadii.panel),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
                  // Decorative: "Close", Esc and back close the sheet too.
                  child: Container(
                    width: AppSpacing.sheetHandleWidth,
                    height: AppSpacing.sheetHandleHeight,
                    decoration: BoxDecoration(
                      color: context.appColors.labelSecondary,
                      borderRadius: BorderRadius.circular(
                        AppSpacing.sheetHandleHeight / 2,
                      ),
                    ),
                  ),
                ),
                const Expanded(child: SettingsPanel()),
              ],
            ),
          ),
        );
      },
    );
  }
}
