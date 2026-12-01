/// The one rule of "over the threshold", shared by the alert and the meter
/// (HU-03): what the group sees decides. The level is shown as a whole
/// number, and it is over when that number is above the threshold: 60.4
/// shows "60", which is not over 60.
library;

/// The level 0–100 as the meter shows it.
int shownLevel(double level) => level.round();

/// Whether [level] is over [threshold], as the group sees it.
bool isOverThreshold(double level, int threshold) =>
    shownLevel(level) > threshold;
