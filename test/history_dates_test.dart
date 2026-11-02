import 'package:flutter_test/flutter_test.dart';
import 'package:full_stop/logic/history_dates.dart';
import 'package:full_stop/models/period_record.dart';

PeriodRecord _record(String start, [String? end]) => PeriodRecord(
  start: DateTime.parse(start),
  end: end == null ? null : DateTime.parse(end),
);

void main() {
  group('historyEndDate', () {
    test('returns the recorded end', () {
      final record = _record('2026-09-01', '2026-09-05');
      expect(
        historyEndDate(record, [record], DateTime(2026, 9, 20)),
        DateTime(2026, 9, 5),
      );
    });

    test('an open period up to its estimated finish stays ongoing', () {
      final records = [_record('2026-09-01')];
      expect(
        historyEndDate(records.single, records, DateTime(2026, 9, 5)),
        isNull,
      );
    });

    test('an open period one day past the estimate shows the estimate', () {
      final records = [_record('2026-09-01')];
      expect(
        historyEndDate(records.single, records, DateTime(2026, 9, 6)),
        DateTime(2026, 9, 5),
      );
    });

    test('the estimate follows the average length of finished periods', () {
      final records = [
        _record('2026-08-01', '2026-08-07'), // 7 days
        _record('2026-09-01'),
      ];
      final open = records.last;

      expect(historyEndDate(open, records, DateTime(2026, 9, 7)), isNull);
      expect(
        historyEndDate(open, records, DateTime(2026, 9, 8)),
        DateTime(2026, 9, 7),
      );
    });
  });

  group('history labels', () {
    test('an ongoing period reads as ongoing', () {
      final record = _record('2026-09-01');
      expect(historyRangeLabel(record, null), '1 Sep 2026 – ongoing');
      expect(historyLengthLabel(record, null), isNull);
    });

    test('a shown end gives a normal range and length', () {
      final record = _record('2026-09-01');
      final end = DateTime(2026, 9, 5);
      expect(historyRangeLabel(record, end), '1 Sep 2026 – 5 Sep 2026');
      expect(historyLengthLabel(record, end), '5 days');
    });
  });
}
