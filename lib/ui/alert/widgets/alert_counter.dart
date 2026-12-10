import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/l10n/app_localizations.dart';
import 'package:noisyclass/ui/alert/view_models/alert_view_model.dart';
import 'package:noisyclass/ui/core/widgets/session_counter.dart';
import 'package:noisyclass/ui/core/widgets/session_counter_texts.dart';
import 'package:provider/provider.dart';

/// How many alerts fired this session, with a button that resets it after a
/// confirmation dialog (HU-05, design.md §4.2–4.3, §4.6): a
/// [SessionCounter].
///
/// Compact: "Alerts 2" and a round reset button. Expanded meter strip
/// ([pill], plan 007 HU-02): "Alerts 2 ↺" on a capsule, without "Alerts"
/// when the strip is short of room ([showLabel] false). Reset is disabled while
/// the count is 0. Never announces itself when it grows (the alert message
/// already speaks).
class AlertCounter extends StatelessWidget {
  const new({this.pill = false, this.showLabel = true, super.key});

  /// Expanded meter strip: the counter's pill.
  final bool pill;

  /// "Alerts" before the number.
  final bool showLabel;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final count = context.select<AlertViewModel, int>((a) => a.count);
    return SessionCounter(
      count: count,
      // Nothing to reset at 0: the button is off until the first alert.
      canReset: count > 0,
      onReset: context.read<AlertViewModel>().resetCount,
      pill: pill,
      texts: SessionCounterTexts(
        semantics: l10n.alertCounterSemantics(count),
        label: showLabel ? l10n.alertCounterLabel : null,
        resetLabel: l10n.alertCounterResetLabel,
        resetTitle: l10n.alertCounterResetTitle,
        resetCancel: l10n.alertCounterResetCancel,
        resetConfirm: l10n.alertCounterResetConfirm,
      ),
    );
  }
}
