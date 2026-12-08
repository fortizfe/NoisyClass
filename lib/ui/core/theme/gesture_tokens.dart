/// Playing with the balls (design.md §7, plan.md HU-07). The only place
/// with these values.
abstract final class GestureTokens {
  /// Fastest throw, px/s…
  static const double throwSpeed = 4000;

  /// …and with reduced motion.
  static const double reducedThrowSpeed = 800;

  /// A touch or pen grabs a ball within this radius of its centre, however
  /// small the ball (a 44-point target).
  static const double touchTargetRadius = 22;

  /// A tap moves less than this…
  static const double tapSlop = 10;

  /// …and lasts less than this.
  static const Duration tapTimeout = Duration(milliseconds: 250);

  /// A tap on empty space makes the balls on the floor jump at this share
  /// of a full jump.
  static const double tapJumpShare = 0.6;
}
