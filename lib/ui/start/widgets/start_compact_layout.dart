import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/domain/models/listening_status.dart';
import 'package:noisyclass/ui/core/theme/app_spacing.dart';
import 'package:noisyclass/ui/core/widgets/fill_viewport_scroll.dart';
import 'package:noisyclass/ui/start/widgets/decorative_ball_row.dart';
import 'package:noisyclass/ui/start/widgets/start_body.dart';

/// Phone: one centred column, the button full width in the thumb zone.
/// Scrolls only when large text needs it.
class StartCompactLayout extends StatelessWidget {
  const new({
    required this.status,
    required this.attempt,
    required this.onStart,
    super.key,
  });

  final ListeningStatus status;
  final int attempt;
  final VoidCallback? onStart;

  @override
  Widget build(BuildContext context) {
    return FillViewportScroll(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const SizedBox.shrink(),
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.screenCompact,
              vertical: AppSpacing.xl,
            ),
            child: StartBody(
              status: status,
              attempt: attempt,
              onStart: onStart,
              brandWidth: 112,
            ),
          ),
          const DecorativeBallRow(),
        ],
      ),
    );
  }
}
