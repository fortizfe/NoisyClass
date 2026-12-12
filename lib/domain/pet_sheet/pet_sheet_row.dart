import 'package:meta/meta.dart';
import 'package:noisyclass/domain/pet_sheet/pet_sheet_mode.dart';

/// One row of a pet sheet: a state, its frames' durations and how it plays.
@immutable
class PetSheetRow {
  const new({
    required this.state,
    required this.durations,
    required this.mode,
    this.gentle = false,
  });

  final String state;

  /// One entry per frame, in ms.
  final List<int> durations;
  final PetSheetMode mode;

  /// The trick the pet does with reduced motion.
  final bool gentle;

  int get frames => durations.length;

  Map<String, Object?> toJson() => {
    'state': state,
    'mode': mode.name,
    if (gentle) 'gentle': true,
    'durations': durations,
  };
}
