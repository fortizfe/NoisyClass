/// How a theme's balls behave (plan.md, HU-08/HU-09 theme table).
class BallPhysicsProfile {
  const new({
    this.gravityDirection = 1,
    this.sizeFactor = 1,
    this.rolls = false,
    this.popsOnTouch = false,
  });

  /// +1: gravity pulls down (balls rest on the floor). −1: up (bubbles).
  final double gravityDirection;

  /// Multiplies the mean radius of the play area.
  final double sizeFactor;

  /// The sprite turns with the ball's rotation angle.
  final bool rolls;

  /// A touch pops the ball instead of grabbing it (HU-09).
  final bool popsOnTouch;
}
