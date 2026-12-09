import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/l10n/app_localizations.dart';
import 'package:noisyclass/ui/core/theme/app_spacing.dart';
import 'package:noisyclass/ui/core/widgets/announce_on_change.dart';
import 'package:noisyclass/ui/core/widgets/session_counter.dart';
import 'package:noisyclass/ui/core/widgets/session_counter_texts.dart';
import 'package:noisyclass/ui/stars/view_models/stars_view_model.dart';
import 'package:noisyclass/ui/stars/widgets/star_badge.dart';
import 'package:provider/provider.dart';

/// The stars of this session (plan 005, HU-01): a [SessionCounter] with the
/// star and its progress ring before the number.
///
/// Compact: "★ 2" and a round reset button. Expanded ([showLabel]):
/// "★ Stars 2" and a labelled "Reset". Reset is disabled with no stars and
/// no progress.
///
/// Each new star is announced once ("New star! 2 stars"): by
/// [AnnounceOnChange] on iOS and the desktops, by a live region of its own
/// on Android and the web. That region is empty at 0 and after a reset, so
/// nothing is said then; the reading "Stars: N" is never live.
class StarCounter extends StatelessWidget {
  const new({this.showLabel = false, super.key});

  /// Expanded layout: label and labelled reset button.
  final bool showLabel;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final model = context.read<StarsViewModel>();
    final (stars, serial, canReset) = context
        .select<StarsViewModel, (int, int, bool)>(
          (s) => (s.stars, s.starSerial, s.canReset),
        );
    final earned = l10n.starCounterEarned(stars);
    final counter = AnnounceOnChange(
      message: earned,
      trigger: serial,
      announceOnAppear: false,
      child: SessionCounter(
        count: stars,
        canReset: canReset,
        onReset: model.reset,
        showLabel: showLabel,
        leading: StarBadge(progress: model.progress, serial: serial),
        leadingWidth: AppSpacing.starBadge,
        texts: SessionCounterTexts(
          semantics: l10n.starCounterSemantics(stars),
          labelLong: l10n.starCounterLabel,
          reset: l10n.starCounterReset,
          resetLabel: l10n.starCounterResetLabel,
          resetTitle: l10n.starCounterResetTitle,
          resetCancel: l10n.starCounterResetCancel,
          resetConfirm: l10n.starCounterResetConfirm,
        ),
      ),
    );
    return Stack(
      children: [
        counter,
        // Android and the web speak a live region when its text changes:
        // "New star! N stars", or nothing at 0. A point in the corner, so
        // touch exploration never lands on it instead of the counter.
        Positioned(
          left: 0,
          top: 0,
          width: 1,
          height: 1,
          child: Semantics(
            liveRegion: true,
            label: stars > 0 ? earned : '',
            child: const SizedBox.expand(),
          ),
        ),
      ],
    );
  }
}
