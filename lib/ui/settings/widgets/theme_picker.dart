import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/domain/models/ball_theme_id.dart';
import 'package:noisyclass/l10n/app_localizations.dart';
import 'package:noisyclass/ui/core/theme/app_spacing.dart';
import 'package:noisyclass/ui/playground/skins/ball_skins.dart';
import 'package:noisyclass/ui/settings/widgets/theme_card.dart';

/// Every theme of balls in `BallSkins` (HU-08 and HU-09 add theirs there,
/// nothing to change here), two per row. A saved theme without its skin
/// yet shows coloured balls chosen, as the play area does.
class ThemePicker extends StatelessWidget {
  const new({required this.selected, required this.onChanged, super.key});

  final BallThemeId selected;
  final ValueChanged<BallThemeId> onChanged;

  @override
  Widget build(BuildContext context) {
    final shown = BallSkins.of(selected).id;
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
            AppLocalizations.of(context).settingsTheme,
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
                        skin: skin,
                        selected: skin.id == shown,
                        onPressed: () => onChanged(skin.id),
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
