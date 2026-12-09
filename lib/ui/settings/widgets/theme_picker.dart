import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/domain/models/ball_theme_id.dart';
import 'package:noisyclass/l10n/app_localizations.dart';
import 'package:noisyclass/ui/bunny/widgets/bunny_preview_painter.dart';
import 'package:noisyclass/ui/core/theme/app_spacing.dart';
import 'package:noisyclass/ui/fox/widgets/fox_preview_painter.dart';
import 'package:noisyclass/ui/playground/skins/ball_skins.dart';
import 'package:noisyclass/ui/settings/widgets/theme_card.dart';
import 'package:noisyclass/ui/settings/widgets/theme_group.dart';
import 'package:noisyclass/ui/settings/widgets/theme_preview_painter.dart';

/// The themes in two groups (plan 004, HU-01): first the pets, in the order
/// they came (the fox, HU-13; the bunny, plan 003), then every theme of
/// balls in `BallSkins` (HU-08 and HU-09 add theirs there, nothing to
/// change here), two per row. A saved theme of balls without its skin yet
/// shows coloured balls chosen, as the play area does.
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
    ThemeCard card(BallThemeId id, String label, CustomPainter preview) =>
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
          child: Semantics(
            header: true,
            child: Text(
              l10n.settingsTheme,
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
        ),
        ThemeGroup(
          title: l10n.settingsThemePets,
          cards: [
            card(
              BallThemeId.fox,
              l10n.themeFox,
              FoxPreviewPainter(night: night),
            ),
            card(
              BallThemeId.bunny,
              l10n.themeBunny,
              BunnyPreviewPainter(night: night),
            ),
          ],
        ),
        ThemeGroup(
          title: l10n.settingsThemeBalls,
          cards: [
            for (final skin in BallSkins.all)
              card(
                skin.id,
                skin.label(l10n),
                ThemePreviewPainter(skin: skin, brightness: brightness),
              ),
          ],
        ),
      ],
    );
  }
}
