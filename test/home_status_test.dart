import 'package:flutter_test/flutter_test.dart';
import 'package:full_stop/logic/home_status.dart';
import 'package:full_stop/models/period_record.dart';

PeriodRecord _record(String start, [String? end]) => PeriodRecord(
  start: DateTime.parse(start),
  end: end == null ? null : DateTime.parse(end),
);

void main() {
  group('homeStatus', () {
    test('no records is the empty variation', () {
      expect(homeStatus(const [], DateTime(2026, 9, 1)), isA<HomeEmpty>());
    });

    test('an open period inside its estimated length shows the day count', () {
      final status = homeStatus([_record('2026-09-01')], DateTime(2026, 9, 3));

      expect(status, isA<HomeCurrentPeriod>());
      final current = status as HomeCurrentPeriod;
      expect(current.dayNumber, 3);
      expect(current.estimatedFinish, DateTime(2026, 9, 5));
    });

    test('the estimated finish day itself still shows the day count', () {
      final status = homeStatus([_record('2026-09-01')], DateTime(2026, 9, 5));

      expect(status, isA<HomeCurrentPeriod>());
      expect((status as HomeCurrentPeriod).dayNumber, 5);
    });

    test(
      'an open period one day past the estimate shows only the estimate',
      () {
        final status = homeStatus([
          _record('2026-09-01'),
        ], DateTime(2026, 9, 6));

        expect(status, isA<HomeEstimateOnly>());
      },
    );

    test('a finished period shows only the estimate', () {
      final status = homeStatus([
        _record('2026-09-01', '2026-09-05'),
      ], DateTime(2026, 9, 10));

      expect(status, isA<HomeEstimateOnly>());
    });

    test('the estimated length follows the average of finished periods', () {
      final records = [
        _record('2026-08-01', '2026-08-07'), // 7 days
        _record('2026-09-01'),
      ];

      final onDaySeven = homeStatus(records, DateTime(2026, 9, 7));
      expect(onDaySeven, isA<HomeCurrentPeriod>());
      expect((onDaySeven as HomeCurrentPeriod).dayNumber, 7);
      expect(onDaySeven.estimatedFinish, DateTime(2026, 9, 7));

      expect(
        homeStatus(records, DateTime(2026, 9, 8)),
        isA<HomeEstimateOnly>(),
      );
    });
  });
}
