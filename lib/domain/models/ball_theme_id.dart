/// The look of the play area: a theme of balls (HU-02, HU-08, HU-09) or a
/// pet: the fox (HU-13), the bunny (plan 003, HU-01), the elephant (plan
/// 004, HU-02), the panda (plan 008, HU-01), the kitten (plan 009,
/// HU-01), the little penguin (plan 010, HU-03), the little fawn (plan
/// 019, HU-01). A new pet is one
/// more value with `isPet: true` here, and its entry in the pet registry
/// (`Pets`, plan 004, HU-02), in the same order. Saved by name: never
/// rename a value.
enum BallThemeId {
  colorBalls,
  faces,
  numbers,
  eyes,
  bubbles,
  fox(isPet: true),
  bunny(isPet: true),
  elephant(isPet: true),
  panda(isPet: true),
  kitten(isPet: true),
  penguin(isPet: true),
  fawn(isPet: true);

  new({this.isPet = false});

  /// A pet instead of balls: no ball rows in the settings, the pet ones.
  final bool isPet;
}
