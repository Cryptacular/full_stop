import 'package:flutter_test/flutter_test.dart';
import 'package:full_stop/logic/calendar_events.dart';
import 'package:full_stop/logic/date_utils.dart';
import 'package:full_stop/models/period_record.dart';

PeriodRecord _record(String start, [String? end]) =>
    PeriodRecord(start: fromIso(start), end: end == null ? null : fromIso(end));

void main() {
  final today = DateTime(2026, 11, 1);

  test('no records means no events', () {
    expect(buildCalendarEvents(const [], today), isEmpty);
  });

  test('one closed record gives one recorded and three estimated events', () {
    final events = buildCalendarEvents(
      [_record('2026-10-20', '2026-10-24')],
      today,
    );
    expect(events, hasLength(4));
    expect(events.first.title, recordedTitle);
    expect(events.first.firstDay, DateTime(2026, 10, 20));
    expect(events.first.lastDay, DateTime(2026, 10, 24));

    final estimated = events.sublist(1);
    expect(estimated.every((e) => e.title == estimatedTitle), isTrue);
    // Start + default 29 day cycle, average period length 5.
    expect(estimated[0].firstDay, DateTime(2026, 11, 18));
    expect(estimated[0].lastDay, DateTime(2026, 11, 22));
    expect(estimated[1].firstDay, DateTime(2026, 12, 17));
    expect(estimated[2].firstDay, DateTime(2027, 1, 15));
  });

  test('an open record lasts the average period length', () {
    // The default 5-day length, starting 2 days before today.
    final events = buildCalendarEvents([_record('2026-10-30')], today);
    expect(events.first.firstDay, DateTime(2026, 10, 30));
    expect(events.first.lastDay, DateTime(2026, 11, 3));
  });

  test('an open record never ends before today', () {
    // Five days would end on 2026-10-28, but the period is still ongoing.
    final events = buildCalendarEvents([_record('2026-10-24')], today);
    expect(events.first.lastDay, today);
  });

  test('an open record uses the average of finished periods', () {
    final events = buildCalendarEvents(
      [
        _record('2026-09-01', '2026-09-08'), // 8 days
        _record('2026-09-29', '2026-10-06'), // 8 days
        _record('2026-10-30'),
      ],
      today,
    );
    final open = events.firstWhere(
      (e) => e.firstDay == DateTime(2026, 10, 30),
    );
    expect(open.lastDay, DateTime(2026, 11, 6));
  });

  test('estimated events never start before today', () {
    // The estimate (2026-10-29) is in the past, so it is skipped but the next
    // two cycles are still in the future.
    final events = buildCalendarEvents(
      [_record('2026-09-30', '2026-10-04')],
      today,
    );
    final estimated = events.where((e) => e.title == estimatedTitle).toList();
    expect(estimated, hasLength(2));
    expect(estimated.every((e) => !e.firstDay.isBefore(today)), isTrue);
    expect(estimated[0].firstDay, DateTime(2026, 11, 27));
  });

  test('estimated length follows the average period length', () {
    final events = buildCalendarEvents(
      [
        _record('2026-08-24', '2026-08-30'), // 7 days
        _record('2026-09-22', '2026-09-28'), // 7 days
        _record('2026-10-20', '2026-10-26'), // 7 days
      ],
      today,
    );
    final estimated = events.firstWhere((e) => e.title == estimatedTitle);
    expect(daysBetween(estimated.firstDay, estimated.lastDay), 6);
  });
}
