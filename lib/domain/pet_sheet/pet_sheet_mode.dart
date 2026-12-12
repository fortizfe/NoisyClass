/// How a row of a pet sheet plays (NoisyClass Pet Sheet v1, plan 010).
enum PetSheetMode {
  /// Over and over: walk, idle, sad, asleep.
  loop,

  /// Once, then the next state: entries, exits and tricks.
  once;

  /// The mode named [name] in a manifest, or null if there is none.
  static PetSheetMode? named(String name) {
    for (final mode in values) {
      if (mode.name == name) return mode;
    }
    return null;
  }
}
