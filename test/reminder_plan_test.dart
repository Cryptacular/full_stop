import 'package:flutter_test/flutter_test.dart';
import 'package:full_stop/logic/date_utils.dart';
import 'package:full_stop/logic/prediction.dart';
import 'package:full_stop/logic/reminder_plan.dart';
import 'package:full_stop/models/reminder_type.dart';

Prediction _predictionOn(String iso, {int cycle = 29, int used = 0}) =>
    Prediction(
      nextStart: fromIso(iso),
      cycleLengthDays: cycle,
      cyclesUsed: used,
    );

bool _allEnabled(ReminderType type) => true;

void main() {
  test('plans all four reminders when the estimate is far ahead', () {
    final plan = planReminders(
      prediction: _predictionOn('2026-11-14'),
      openPeriodStart: null,
      isEnabled: _allEnabled,
      now: DateTime(2026, 11, 1, 8),
    );
    expect(plan.map((r) => r.type).toList(), [
      ReminderType.threeDaysBefore,
      ReminderType.dayOf,
      ReminderType.twoDaysLate,
      ReminderType.sevenDaysLate,
    ]);
    expect(plan[0].when, DateTime(2026, 11, 11, 9));
    expect(plan[1].when, DateTime(2026, 11, 14, 9));
    expect(plan[2].when, DateTime(2026, 11, 16, 9));
    expect(plan[3].when, DateTime(2026, 11, 21, 9));
  });

  test('skips reminders whose time has passed', () {
    final plan = planReminders(
      prediction: _predictionOn('2026-11-14'),
      openPeriodStart: null,
      isEnabled: _allEnabled,
      now: DateTime(2026, 11, 12),
    );
    expect(plan.map((r) => r.type).toList(), [
      ReminderType.dayOf,
      ReminderType.twoDaysLate,
      ReminderType.sevenDaysLate,
    ]);
  });

  test('skips disabled reminders', () {
    final plan = planReminders(
      prediction: _predictionOn('2026-11-14'),
      openPeriodStart: null,
      isEnabled: (type) => type != ReminderType.twoDaysLate,
      now: DateTime(2026, 11, 1),
    );
    expect(plan.map((r) => r.type).toList(), [
      ReminderType.threeDaysBefore,
      ReminderType.dayOf,
      ReminderType.sevenDaysLate,
    ]);
  });

  test('returns nothing without a prediction and without an open period', () {
    final plan = planReminders(
      prediction: null,
      openPeriodStart: null,
      isEnabled: _allEnabled,
      now: DateTime(2026, 11, 1),
    );
    expect(plan, isEmpty);
  });

  test('skips a reminder at exactly the current time', () {
    final plan = planReminders(
      prediction: _predictionOn('2026-11-14'),
      openPeriodStart: null,
      isEnabled: _allEnabled,
      now: DateTime(2026, 11, 11, 9),
    );
    expect(plan.map((r) => r.type).toList(), [
      ReminderType.dayOf,
      ReminderType.twoDaysLate,
      ReminderType.sevenDaysLate,
    ]);
  });

  group('on period', () {
    test('asks whether the period has finished 3 days after it started', () {
      final plan = planReminders(
        prediction: _predictionOn('2026-11-24'),
        openPeriodStart: fromIso('2026-11-08'),
        isEnabled: _allEnabled,
        now: DateTime(2026, 11, 8, 12),
      );
      final finished = plan.where(
        (r) => r.type == ReminderType.periodFinished,
      );
      expect(finished, hasLength(1));
      expect(finished.first.when, DateTime(2026, 11, 11, 9));
    });

    test('the finished reminder is first when it comes first', () {
      final plan = planReminders(
        prediction: _predictionOn('2026-11-24'),
        openPeriodStart: fromIso('2026-11-08'),
        isEnabled: _allEnabled,
        now: DateTime(2026, 11, 8, 12),
      );
      expect(plan.first.type, ReminderType.periodFinished);
    });

    test('skips the finished reminder when it is disabled', () {
      final plan = planReminders(
        prediction: _predictionOn('2026-11-24'),
        openPeriodStart: fromIso('2026-11-08'),
        isEnabled: (type) => type != ReminderType.periodFinished,
        now: DateTime(2026, 11, 8, 12),
      );
      expect(
        plan.map((r) => r.type),
        isNot(contains(ReminderType.periodFinished)),
      );
    });

    test('skips the finished reminder when day 3 has already passed', () {
      final plan = planReminders(
        prediction: _predictionOn('2026-11-24'),
        openPeriodStart: fromIso('2026-11-08'),
        isEnabled: _allEnabled,
        now: DateTime(2026, 11, 14),
      );
      expect(
        plan.map((r) => r.type),
        isNot(contains(ReminderType.periodFinished)),
      );
    });

    test('a period started today still gets the finished reminder', () {
      final plan = planReminders(
        prediction: _predictionOn('2026-12-07'),
        openPeriodStart: fromIso('2026-11-08'),
        isEnabled: _allEnabled,
        now: DateTime(2026, 11, 8, 8),
      );
      expect(
        plan.firstWhere((r) => r.type == ReminderType.periodFinished).when,
        DateTime(2026, 11, 11, 9),
      );
    });
  });
}
