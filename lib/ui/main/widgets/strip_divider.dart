import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/ui/core/theme/app_colors.dart';
import 'package:noisyclass/ui/core/theme/app_spacing.dart';

/// The 1-px line between the counters' pills and the buttons of the
/// expanded meter strip (plan 007 HU-02), [gap] away from each.
/// Decorative: screen readers skip it.
class StripDivider extends StatelessWidget {
  const new({required this.gap, super.key});

  final double gap;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.symmetric(horizontal: gap),
    child: ExcludeSemantics(
      child: SizedBox(
        width: AppSpacing.stripDividerWidth,
        height: AppSpacing.stripDividerHeight,
        child: ColoredBox(color: context.appColors.separator),
      ),
    ),
  );
}
