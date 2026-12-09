/// The look of the play area: a theme of balls (HU-02, HU-08, HU-09) or a
/// pet: the fox (HU-13) or the bunny (plan 003, HU-01).
enum BallThemeId {
  colorBalls,
  faces,
  numbers,
  eyes,
  bubbles,
  fox,
  bunny;

  /// A pet instead of balls: no ball rows in the settings, the pet ones.
  bool get isPet => this == fox || this == bunny;
}
