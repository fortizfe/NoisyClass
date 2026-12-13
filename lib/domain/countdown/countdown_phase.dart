/// The colour of what is left (plan 012, HU-01): green while more than half
/// is left, amber from half, red in the last fifth, grey once finished.
enum CountdownPhase {
  /// More than 50 % left.
  plenty,

  /// 50 % or less.
  half,

  /// 20 % or less.
  last,

  /// Finished: nothing left.
  spent,
}
