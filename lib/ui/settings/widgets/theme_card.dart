import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/l10n/app_localizations.dart';
import 'package:noisyclass/ui/core/theme/app_colors.dart';
import 'package:noisyclass/ui/core/theme/app_radii.dart';
import 'package:noisyclass/ui/core/theme/app_spacing.dart';
import 'package:noisyclass/ui/core/widgets/pressable.dart';
import 'package:noisyclass/ui/playground/skins/ball_skin.dart';
import 'package:noisyclass/ui/settings/widgets/theme_preview_painter.dart';

/// One theme in the picker: a still preview and its name. The chosen one
/// has an accent border and a check mark, and is announced as selected
/// (never by colour alone).
class ThemeCard extends StatelessWidget {
  const new({
    required this.skin,
    required this.selected,
    required this.onPressed,
    super.key,
  });

  final BallSkin skin;
  final bool selected;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    const radius = BorderRadius.all(Radius.circular(AppRadii.control));

    return Pressable(
      onPressed: onPressed,
      borderRadius: radius,
      child: Semantics(
        selected: selected,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: colors.canvas,
            borderRadius: radius,
            border: Border.all(
              color: selected ? colors.accent : colors.glassEdge,
              width: selected ? AppSpacing.focusRingWidth : 1,
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.xs),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  height: AppSpacing.themePreviewHeight,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      CustomPaint(
                        painter: ThemePreviewPainter(
                          skin: skin,
                          brightness: Theme.of(context).brightness,
                        ),
                      ),
                      if (selected)
                        Align(
                          alignment: AlignmentDirectional.topEnd,
                          child: Icon(
                            Icons.check_circle_rounded,
                            size: AppSpacing.controlIcon,
                            color: colors.accent,
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.xxs),
                Text(
                  skin.label(AppLocalizations.of(context)),
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
