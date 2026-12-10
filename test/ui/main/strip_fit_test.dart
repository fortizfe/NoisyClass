import 'package:flutter_test/flutter_test.dart';
import 'package:noisyclass/ui/core/theme/app_spacing.dart';
import 'package:noisyclass/ui/main/widgets/strip_fit.dart';

/// Which of the three cuts the expanded meter strip takes (plan 007 HU-02).
void main() {
  const lead = 300.0;
  const counters = 214.0;
  const labelled = 530.0;
  const icons = 160.0;
  // Number and status, the shortest gap, the pills without labels and the
  // divider with its room on both sides.
  const fixed =
      lead +
      AppSpacing.md +
      counters +
      2 * AppSpacing.sm +
      AppSpacing.stripDividerWidth;

  StripFit choose(double available) => StripFit.choose(
    available: available,
    lead: lead,
    counters: counters,
    labelledButtons: labelled,
    iconButtons: icons,
  );

  test('labelled buttons when the row fits them exactly', () {
    expect(choose(fixed + labelled), StripFit.labelled);
    expect(choose(fixed + labelled + 400), StripFit.labelled);
  });

  test('icon-only buttons half a pixel short of the labelled ones', () {
    expect(choose(fixed + labelled - 0.5), StripFit.iconButtons);
    expect(choose(fixed + icons), StripFit.iconButtons);
  });

  test('two rows half a pixel short of the icon-only buttons', () {
    expect(choose(fixed + icons - 0.5), StripFit.twoRows);
    expect(choose(0), StripFit.twoRows);
  });

  test('a wider row never takes a worse cut (monotonic)', () {
    var previous = choose(0);
    for (var available = 0.0; available <= 2000; available += 0.5) {
      final fit = choose(available);
      expect(
        fit.index,
        lessThanOrEqualTo(previous.index),
        reason: '$available',
      );
      previous = fit;
    }
    expect(previous, StripFit.labelled);
  });
}
