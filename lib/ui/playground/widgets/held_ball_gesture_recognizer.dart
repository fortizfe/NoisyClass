import 'package:flutter/gestures.dart';

/// Wins the gesture arena at once for a pointer that holds a ball, so a
/// scrolling page around the play area (large text in a short window)
/// does not scroll while a ball is dragged. Other pointers are left to the
/// page. Does nothing with the events itself: the `Listener` of the
/// pointer layer, deeper in the tree, has already handed the down to the
/// hands before this sees it.
class HeldBallGestureRecognizer extends OneSequenceGestureRecognizer {
  new({required this.holds, super.debugOwner});

  /// Whether a pointer holds a ball.
  final bool Function(int pointer) holds;

  @override
  bool isPointerAllowed(PointerDownEvent event) =>
      holds(event.pointer) && super.isPointerAllowed(event);

  @override
  void addAllowedPointer(PointerDownEvent event) {
    super.addAllowedPointer(event);
    resolvePointer(event.pointer, GestureDisposition.accepted);
  }

  @override
  void handleEvent(PointerEvent event) {
    if (event is PointerUpEvent || event is PointerCancelEvent) {
      stopTrackingPointer(event.pointer);
    }
  }

  @override
  void didStopTrackingLastPointer(int pointer) {}

  @override
  String get debugDescription => 'held ball';
}
