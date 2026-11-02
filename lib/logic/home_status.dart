import '../models/period_record.dart';
import 'date_utils.dart';
import 'prediction.dart';

/// What the middle of Home shows. One value per layout, so the screen does not
/// have to combine "is a period open?" and "has the estimate passed?" itself.
sealed class HomeStatus {
  const HomeStatus();
}

/// No period has ever been logged: a dash and the empty-state line.
final class HomeEmpty extends HomeStatus {
  const HomeEmpty();
}

/// A period is in progress and still within its estimated length: the day
/// number and the estimated finish line belong on screen.
final class HomeCurrentPeriod extends HomeStatus {
  const HomeCurrentPeriod({
    required this.dayNumber,
    required this.estimatedFinish,
  });

  final int dayNumber;
  final DateTime estimatedFinish;
}

/// Only the estimate section: either the latest period is finished, or it is
/// still open but has run past its estimated finish, so a day number would no
/// longer mean anything.
final class HomeEstimateOnly extends HomeStatus {
  const HomeEstimateOnly();
}

/// Picks Home's layout for [referenceDay]. [records] must be sorted by start
/// date, as `PeriodStore` keeps them.
HomeStatus homeStatus(List<PeriodRecord> records, DateTime referenceDay) {
  if (records.isEmpty) return const HomeEmpty();

  final reference = dateOnly(referenceDay);
  final latest = records.last;
  if (latest.isOpen) {
    final estimatedFinish = estimatedEndDate(latest.start, records);
    if (!reference.isAfter(estimatedFinish)) {
      return HomeCurrentPeriod(
        dayNumber: daysBetween(latest.start, reference) + 1,
        estimatedFinish: estimatedFinish,
      );
    }
  }
  return const HomeEstimateOnly();
}
