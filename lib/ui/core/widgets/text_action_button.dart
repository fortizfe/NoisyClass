import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/ui/core/theme/app_radii.dart';
import 'package:noisyclass/ui/core/theme/app_spacing.dart';
import 'package:noisyclass/ui/core/widgets/pressable.dart';

/// A centred text button with no fill, at least 48 high: quieter than a
/// capsule. "Reset settings" (destructive colour) and the link to the
/// teacher guide (accent).
class TextActionButton extends StatelessWidget {
  const new({
    required this.label,
    required this.color,
    required this.onPressed,
    super.key,
  });

  final String label;
  final Color color;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Pressable(
        onPressed: onPressed,
        borderRadius: const BorderRadius.all(Radius.circular(AppRadii.control)),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: AppSpacing.minTarget),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
            child: Center(
              widthFactor: 1,
              heightFactor: 1,
              child: Text(
                label,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleMedium!
                    .copyWith(color: color),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
