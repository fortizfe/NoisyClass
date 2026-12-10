import 'package:noisyclass/ui/core/theme/app_spacing.dart';

/// How the expanded meter strip fits its top row (plan 007 HU-02): the
/// cuts it takes, in order, when the row is short of room.
enum StripFit {
  /// One row, labelled buttons; the counters' labels fade if short of room.
  labelled,

  /// One row, icon-only buttons; the counters without labels.
  iconButtons,

  /// Number and status on top; counters and buttons in a row below.
  twoRows;

  /// The cut for a row [available] wide. [lead]: the number, its gap and
  /// the widest status. [counters]: the pills without labels, with the gap
  /// between them. [labelledButtons] / [iconButtons]: the buttons with
  /// their gaps. None of them may depend on the state (level, microphone,
  /// full screen), or a button would move under the finger.
  static StripFit choose({
    required double available,
    required double lead,
    required double counters,
    required double labelledButtons,
    required double iconButtons,
  }) {
    const separatorRoom = 2 * AppSpacing.sm + AppSpacing.stripDividerWidth;
    final fixed = lead + AppSpacing.md + counters + separatorRoom;
    if (fixed + labelledButtons <= available) return StripFit.labelled;
    if (fixed + iconButtons <= available) return StripFit.iconButtons;
    return StripFit.twoRows;
  }
}
