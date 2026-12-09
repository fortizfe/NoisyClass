import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/ui/alert/widgets/alert_counter.dart';
import 'package:noisyclass/ui/core/theme/app_spacing.dart';
import 'package:noisyclass/ui/core/widgets/glass_surface.dart';
import 'package:noisyclass/ui/stars/view_models/stars_view_model.dart';
import 'package:noisyclass/ui/stars/widgets/star_counter.dart';
import 'package:provider/provider.dart';

/// Phone: the session's counters in a glass capsule just above the control
/// bar (plan 005): "Alerts 2 ⟲" (HU-05) and "★ 2 ⟲". Each takes the room it
/// needs; the alerts' label fades first when short of it. With the stars
/// off (HU-02), the alerts alone.
class MainCounters extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final stars = context.select<StarsViewModel, bool>((s) => s.enabled);
    return GlassSurface(
      borderRadius: (AppSpacing.minTarget + 2 * AppSpacing.xs) / 2,
      padding: const EdgeInsets.all(AppSpacing.xs),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Flexible(child: AlertCounter()),
          if (stars) ...const [
            SizedBox(width: AppSpacing.xs),
            Flexible(child: StarCounter()),
          ],
        ],
      ),
    );
  }
}
