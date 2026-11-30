import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/domain/models/listening_status.dart';
import 'package:noisyclass/ui/core/theme/app_spacing.dart';
import 'package:noisyclass/ui/core/widgets/fill_viewport_scroll.dart';
import 'package:noisyclass/ui/start/widgets/decorative_ball_row.dart';
import 'package:noisyclass/ui/start/widgets/start_body.dart';

/// Desktop, board or tablet: the same single action, centred at most 480
/// wide with a bigger mark; the ball row spans the whole width.
class StartExpandedLayout extends StatelessWidget {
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
            padding: const EdgeInsets.all(AppSpacing.screenExpanded),
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: AppSpacing.startMaxWidth,
              ),
              child: StartBody(
                status: status,
                attempt: attempt,
                onStart: onStart,
                brandWidth: 168,
              ),
            ),
          ),
          const DecorativeBallRow(),
        ],
      ),
    );
  }
}
