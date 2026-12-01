/// One recording of an alert sound (HU-04), with how long it lasts in
/// seconds: the alert does not listen while it plays (plus a short tail),
/// so the app never alerts about its own sound.
enum AlertClip {
  /// "Shush!" by OwlStorm (Freesound 151224, CC0).
  shh1(0.547),

  /// "sh sound effect (voice shh)" by connerdrake98 (Freesound 701175, CC0).
  shh2(0.859),

  /// "Beep warning" by SamsterBirdies (Freesound 467882, CC0), cut to two
  /// beeps.
  beep(0.6);

  const AlertClip(this.seconds);

  final double seconds;
}
