import 'package:meta/meta.dart';
import 'package:noisyclass/domain/pet_sheet/pet_sheet_problem.dart';

/// One thing wrong with a pet sheet, with where it is: the row's [state],
/// its [row] (0 at the top) and the [frame] (0 on the left), when they
/// apply. Messages are in English, like the manifest's keys.
@immutable
class PetSheetIssue {
  const new(this.problem, this.detail, {this.state, this.row, this.frame});

  final PetSheetProblem problem;
  final String detail;
  final String? state;
  final int? row;
  final int? frame;

  @override
  String toString() {
    final where = [
      if (row != null)
        'row $row${state == null ? '' : ' ($state)'}'
      else
        ?state,
      if (frame != null) 'frame $frame',
    ].join(', ');
    return where.isEmpty ? detail : '$where: $detail';
  }
}
