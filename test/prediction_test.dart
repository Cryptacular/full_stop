import 'package:flutter_test/flutter_test.dart';
import 'package:full_stop/logic/constants.dart';
import 'package:full_stop/logic/date_utils.dart';
import 'package:full_stop/logic/prediction.dart';
import 'package:full_stop/models/period_record.dart';

PeriodRecord _record(String start, [String? end]) =>
    PeriodRecord(start: fromIso(start), end: end == null ? null : fromIso(end));

void main() {
  group('predictNext', () {
    // Most tests look at the dates only, so they ask from shortly after the
    // latest start, where the data still counts as current.
    test('returns null with no records', () {
      expect(predictNext(const [], DateTime(2026, 9, 1)), isNull);
    });

    test('uses the default cycle with a single record', () {
      final prediction = predictNext([
        _record('2026-09-01', '2026-09-05'),
      ], DateTime(2026, 9, 10));
      expect(prediction, isNotNull);
      expect(prediction!.cycleLengthDays, defaultCycleLengthDays);
      expect(prediction.cyclesUsed, 0);
      expect(prediction.nextStart, DateTime(2026, 9, 30));
    });

    test('averages intervals of three starts 28 days apart', () {
      final prediction = predictNext([
        _record('2026-07-01', '2026-07-05'),
        _record('2026-07-29', '2026-08-02'),
        _record('2026-08-26', '2026-08-30'),
      ], DateTime(2026, 9, 1));
      expect(prediction!.cycleLengthDays, 28);
      expect(prediction.cyclesUsed, 2);
      expect(prediction.nextStart, DateTime(2026, 9, 23));
    });

    test('ignores an implausible 90 day interval', () {
      final prediction = predictNext([
        _record('2026-01-01', '2026-01-05'),
        _record('2026-01-29', '2026-02-02'),
        _record('2026-04-29', '2026-05-03'),
      ], DateTime(2026, 5, 5));
      expect(prediction!.cycleLengthDays, 28);
      expect(prediction.cyclesUsed, 1);
      expect(prediction.nextStart, DateTime(2026, 5, 27));
    });

    test('uses only the last 6 intervals', () {
      final starts = <PeriodRecord>[];
      for (var i = 0; i < 8; i++) {
        final start = addDays(DateTime(2026, 1, 1), i * 30);
        starts.add(PeriodRecord(start: start, end: addDays(start, 4)));
      }
      // The oldest interval is 20 days; it must not affect the mean.
      starts[0] = _record('2026-01-11', '2026-01-15');
      final prediction = predictNext(starts, addDays(starts.last.start, 5));
      expect(prediction!.cyclesUsed, maxCyclesToAverage);
      expect(prediction.cycleLengthDays, 30);
    });

    test('sorts unsorted records', () {
      final prediction = predictNext([
        _record('2026-08-26', '2026-08-30'),
        _record('2026-07-29', '2026-08-02'),
      ], DateTime(2026, 9, 1));
      expect(prediction!.nextStart, DateTime(2026, 9, 23));
    });

    test('stops predicting after three cycles without a new record', () {
      final records = [_record('2026-01-01', '2026-01-05')];
      final start = DateTime(2026, 1, 1);
      final limit = addDays(start, staleCycleFactor * defaultCycleLengthDays);

      expect(predictNext(records, limit), isNotNull);
      expect(predictNext(records, addDays(limit, 1)), isNull);
    });
  });

  group('estimatedEndDate', () {
    test('uses the default length when nothing is finished', () {
      expect(
        estimatedEndDate(DateTime(2026, 9, 1), const []),
        DateTime(2026, 9, 5),
      );
    });

    test('uses the average of finished periods', () {
      expect(
        estimatedEndDate(DateTime(2026, 9, 1), [
          _record('2026-07-01', '2026-07-04'), // 4 days
          _record('2026-07-29', '2026-08-03'), // 6 days
        ]),
        DateTime(2026, 9, 5),
      );
    });
  });

  group('averagePeriodDays', () {
    test('defaults to 5 without finished periods', () {
      expect(averagePeriodDays(const []), defaultPeriodLengthDays);
      expect(
        averagePeriodDays([_record('2026-09-01')]),
        defaultPeriodLengthDays,
      );
    });

    test('averages finished period lengths inclusively', () {
      expect(
        averagePeriodDays([
          _record('2026-07-01', '2026-07-04'), // 4 days
          _record('2026-07-29', '2026-08-03'), // 6 days
        ]),
        5,
      );
    });

    test('ignores implausibly long periods', () {
      expect(
        averagePeriodDays([
          _record('2026-07-01', '2026-07-02'), // 2 days
          _record('2026-07-29', '2026-08-30'), // 33 days, ignored
        ]),
        2,
      );
    });
  });
}
