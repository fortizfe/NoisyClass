import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/domain/models/ball_theme_id.dart';
import 'package:noisyclass/l10n/app_localizations.dart';
import 'package:noisyclass/ui/bunny/widgets/bunny_preview_painter.dart';
import 'package:noisyclass/ui/bunny/widgets/meadow_scenery.dart';
import 'package:noisyclass/ui/core/theme/app_spacing.dart';
import 'package:noisyclass/ui/fox/widgets/fox_preview_painter.dart';
import 'package:noisyclass/ui/fox/widgets/mountain_scenery.dart';
import 'package:noisyclass/ui/playground/skins/ball_skins.dart';
import 'package:noisyclass/ui/settings/widgets/theme_card.dart';
import 'package:noisyclass/ui/settings/widgets/theme_preview_painter.dart';

/// Every theme of balls in `BallSkins` (HU-08 and HU-09 add theirs there,
/// nothing to change here) and, last, the pets: the fox (HU-13) and the
/// bunny (plan 003, HU-01), two per row. A saved
/// theme of balls without its skin yet shows coloured balls chosen, as the
/// play area does.
class ThemePicker extends StatelessWidget {
  const new({required this.selected, required this.onChanged, super.key});

  final BallThemeId selected;
  final ValueChanged<BallThemeId> onChanged;

  @override
  Widget build(BuildContext context) {
    final shown = selected.isPet ? selected : BallSkins.of(selected).id;
    final l10n = AppLocalizations.of(context);
    final brightness = Theme.of(context).brightness;
    // Each pet on its own landscape: day, or night in the dark theme.
    final night = brightness == Brightness.dark ? 1.0 : 0.0;
    Widget pet(BallThemeId id, String label, CustomPainter preview) =>
        ThemeCard(
          label: label,
          preview: preview,
          selected: shown == id,
          onPressed: () => onChanged(id),
        );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.md,
            AppSpacing.sm,
            AppSpacing.md,
            0,
          ),
          child: Text(
            l10n.settingsTheme,
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(AppSpacing.sm),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final width = (constraints.maxWidth - AppSpacing.sm) / 2;
              return Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: [
                  for (final skin in BallSkins.all)
                    SizedBox(
                      width: width,
                      child: ThemeCard(
                        label: skin.label(l10n),
                        preview: ThemePreviewPainter(
                          skin: skin,
                          brightness: brightness,
                        ),
                        selected: skin.id == shown,
                        onPressed: () => onChanged(skin.id),
                      ),
                    ),
                  // HU-13
                  SizedBox(
                    width: width,
                    child: pet(
                      BallThemeId.fox,
                      l10n.themeFox,
                      FoxPreviewPainter(
                        palette: MountainScenery.landscape.palette(night),
                      ),
                    ),
                  ),
                  // Plan 003, HU-01
                  SizedBox(
                    width: width,
                    child: pet(
                      BallThemeId.bunny,
                      l10n.themeBunny,
                      BunnyPreviewPainter(
                        palette: MeadowScenery.landscape.palette(night),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }
}
