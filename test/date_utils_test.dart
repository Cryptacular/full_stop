import 'package:flutter_test/flutter_test.dart';
import 'package:full_stop/logic/date_utils.dart';

void main() {
  group('dateOnly', () {
    test('strips the time of day', () {
      final result = dateOnly(DateTime(2026, 3, 29, 23, 45, 12));
      expect(result, DateTime(2026, 3, 29));
    });
  });

  group('daysBetween', () {
    test('counts whole days across a DST change', () {
      // Clocks move forward on 2026-03-29 in European zones.
      final from = DateTime(2026, 3, 28);
      final to = DateTime(2026, 3, 30);
      expect(daysBetween(from, to), 2);
    });

    test('is zero for the same date at different times', () {
      expect(
        daysBetween(DateTime(2026, 5, 1, 8), DateTime(2026, 5, 1, 22)),
        0,
      );
    });

    test('is negative when the second date is earlier', () {
      expect(daysBetween(DateTime(2026, 5, 10), DateTime(2026, 5, 1)), -9);
    });

    test('counts across a year boundary', () {
      expect(daysBetween(DateTime(2026, 12, 31), DateTime(2027, 1, 1)), 1);
      expect(daysBetween(DateTime(2027, 1, 1), DateTime(2026, 12, 31)), -1);
      expect(daysBetween(DateTime(2026, 12, 31), DateTime(2027, 2, 1)), 32);
    });
  });

  group('addDays', () {
    test('crosses a month end', () {
      expect(addDays(DateTime(2026, 1, 30), 3), DateTime(2026, 2, 2));
    });

    test('crosses a leap day', () {
      expect(addDays(DateTime(2028, 2, 28), 1), DateTime(2028, 2, 29));
    });

    test('goes backwards', () {
      expect(addDays(DateTime(2026, 3, 1), -1), DateTime(2026, 2, 28));
    });

    test('crosses a year boundary', () {
      expect(addDays(DateTime(2026, 12, 31), 1), DateTime(2027, 1, 1));
      expect(addDays(DateTime(2027, 1, 1), -1), DateTime(2026, 12, 31));
    });

    test('handles a leap year February', () {
      expect(addDays(DateTime(2028, 2, 29), 1), DateTime(2028, 3, 1));
      expect(addDays(DateTime(2028, 3, 1), -1), DateTime(2028, 2, 29));
    });
  });

  group('ISO', () {
    test('round trips', () {
      final date = DateTime(2026, 9, 1);
      expect(toIso(date), '2026-09-01');
      expect(fromIso(toIso(date)), date);
    });

    test('pads single digit months and days', () {
      expect(toIso(DateTime(2027, 1, 2)), '2027-01-02');
    });
  });

  group('formatting', () {
    test('formatShort', () {
      expect(formatShort(DateTime(2026, 11, 14)), 'Sat 14 Nov');
    });

    test('formatShortNoBreak only uses non-breaking spaces', () {
      final result = formatShortNoBreak(DateTime(2026, 11, 14));
      expect(result, 'Sat\u00A014\u00A0Nov');
      expect(result.contains(' '), isFalse);
    });

    test('formatLong', () {
      expect(formatLong(DateTime(2026, 11, 14)), 'Saturday 14 November 2026');
    });

    test('formatMedium', () {
      expect(formatMedium(DateTime(2026, 11, 14)), '14 Nov 2026');
    });
  });
}
