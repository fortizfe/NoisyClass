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
/// Each new star is announced once ("New star! 2 stars"); the reading
/// "Stars: N" is a live region for Android and the web. Nothing is
/// announced at 0 or on a reset.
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
    return AnnounceOnChange(
      message: l10n.starCounterEarned(stars),
      trigger: serial,
      announceOnAppear: false,
      child: SessionCounter(
        count: stars,
        canReset: canReset,
        onReset: model.reset,
        showLabel: showLabel,
        liveRegion: true,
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
  }
}
