import 'package:material_ui/material_ui.dart';

/// The platform's page transition (with the back swipe of iOS and macOS),
/// or none with reduced motion.
class ManualRoute<T> extends MaterialPageRoute<T> {
  new({required this.reduced, required super.builder});

  /// Reduced motion when the route was pushed.
  final bool reduced;

  @override
  Duration get transitionDuration =>
      reduced ? Duration.zero : super.transitionDuration;

  @override
  Duration get reverseTransitionDuration =>
      reduced ? Duration.zero : super.reverseTransitionDuration;
}
