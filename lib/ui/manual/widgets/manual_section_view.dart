import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/ui/core/theme/app_colors.dart';
import 'package:noisyclass/ui/core/theme/app_spacing.dart';
import 'package:noisyclass/ui/manual/manual_section.dart';

/// One section of the teacher guide: its heading and its paragraphs, each
/// with the control's icon when it has one (decorative).
class ManualSectionView extends StatelessWidget {
  const new({required this.section, super.key});

  final ManualSection section;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final iconColor = context.appColors.labelSecondary;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: Text(section.title, style: textTheme.titleLarge),
        ),
        for (final step in section.steps)
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.sm),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (step.icon case final icon?) ...[
                  ExcludeSemantics(
                    child: Icon(
                      icon,
                      size: AppSpacing.controlIcon,
                      color: iconColor,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                ],
                Expanded(child: Text(step.text, style: textTheme.bodyLarge)),
              ],
            ),
          ),
      ],
    );
  }
}
