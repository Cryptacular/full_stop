/// Default cycle length in days (mean menstrual cycle length, ~29 days).
const int defaultCycleLengthDays = 29;

/// Default bleeding duration in days.
const int defaultPeriodLengthDays = 5;

/// Cycle lengths outside this range are treated as data entry mistakes.
const int minPlausibleCycleDays = 15;
const int maxPlausibleCycleDays = 60;

/// Only the most recent cycles are averaged.
const int maxCyclesToAverage = 6;

/// The next period is no longer predicted once the latest one started more
/// than this many cycles ago: the user has probably stopped logging periods.
const int staleCycleFactor = 3;
