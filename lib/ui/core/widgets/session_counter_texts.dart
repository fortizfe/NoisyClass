import 'package:meta/meta.dart';

/// The texts of a `SessionCounter`.
@immutable
class SessionCounterTexts {
  const new({
    required this.semantics,
    required this.labelLong,
    required this.reset,
    required this.resetLabel,
    required this.resetTitle,
    required this.resetCancel,
    required this.resetConfirm,
    this.label,
  });

  /// What screen readers hear on the reading ("Alerts this session: 2").
  final String semantics;

  /// Compact label ("Alerts"); null: no label, only its leading widget
  /// and the number.
  final String? label;

  /// Expanded label ("Alerts this session").
  final String labelLong;

  /// The reset button's visible text ("Reset") and its accessible label
  /// ("Reset counter").
  final String reset;
  final String resetLabel;

  /// The confirmation dialog.
  final String resetTitle;
  final String resetCancel;
  final String resetConfirm;
}
