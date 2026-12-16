import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/l10n/app_localizations.dart';
import 'package:noisyclass/ui/core/theme/app_colors.dart';
import 'package:noisyclass/ui/core/theme/app_radii.dart';
import 'package:noisyclass/ui/core/theme/app_spacing.dart';
import 'package:noisyclass/ui/core/widgets/pressable.dart';
import 'package:noisyclass/ui/manual/widgets/show_manual.dart';

/// "How does it work? Read the guide": a text button, quieter than the
/// start screen's main action, that opens the teacher guide.
class ManualLink extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Pressable(
        onPressed: () => unawaited(showManual(context)),
        borderRadius: const BorderRadius.all(Radius.circular(AppRadii.control)),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: AppSpacing.minTarget),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
            child: Center(
              widthFactor: 1,
              heightFactor: 1,
              child: Text(
                AppLocalizations.of(context).manualOpen,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleMedium!
                    .copyWith(color: context.appColors.accent),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
