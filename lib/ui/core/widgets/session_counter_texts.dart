import 'package:meta/meta.dart';

/// The texts of a `SessionCounter`.
@immutable
class SessionCounterTexts {
  const new({
    required this.semantics,
    required this.resetLabel,
    required this.resetTitle,
    required this.resetCancel,
    required this.resetConfirm,
    this.label,
  });

  /// What screen readers hear on the reading ("Alerts this session: 2").
  final String semantics;

  /// Short label ("Alerts"); null: no label, only its leading widget and
  /// the number.
  final String? label;

  /// The reset button's tooltip and accessible name ("Reset alert
  /// counter"): it shows only its icon.
  final String resetLabel;

  /// The confirmation dialog.
  final String resetTitle;
  final String resetCancel;
  final String resetConfirm;
}
