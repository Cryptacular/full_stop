import 'package:flutter_test/flutter_test.dart';
import 'package:full_stop/logic/date_utils.dart';
import 'package:full_stop/models/period_record.dart';
import 'package:full_stop/state/period_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('starts empty', () async {
    final store = await PeriodStore.load();
    expect(store.records, isEmpty);
    expect(store.isOnPeriod, isFalse);
    expect(store.last, isNull);
    expect(store.daysSinceLastStart(today()), isNull);
  });

  test('start then end persists across reload', () async {
    final store = await PeriodStore.load();
    final start = addDays(today(), -10);

    await store.startPeriod(start);
    expect(store.isOnPeriod, isTrue);
    expect(store.last!.start, start);
    expect(store.daysSinceLastStart(today()), 10);

    await store.endPeriod(addDays(start, 4));
    expect(store.isOnPeriod, isFalse);

    final reloaded = await PeriodStore.load();
    expect(reloaded.records, hasLength(1));
    expect(reloaded.records.first.start, start);
    expect(reloaded.records.first.end, addDays(start, 4));
    expect(reloaded.isOnPeriod, isFalse);
  });

  test('cannot start while on period', () async {
    final store = await PeriodStore.load();
    await store.startPeriod(addDays(today(), -3));
    expect(
      () => store.startPeriod(today()),
      throwsArgumentError,
    );
  });

  test('cannot end before start', () async {
    final store = await PeriodStore.load();
    final start = addDays(today(), -10);
    await store.startPeriod(start);
    expect(
      () => store.endPeriod(addDays(start, -1)),
      throwsArgumentError,
    );
  });

  test('cannot start in the future', () async {
    final store = await PeriodStore.load();
    expect(
      () => store.startPeriod(addDays(today(), 1)),
      throwsArgumentError,
    );
  });

  test('cannot end in the future', () async {
    final store = await PeriodStore.load();
    await store.startPeriod(addDays(today(), -2));
    expect(
      () => store.endPeriod(addDays(today(), 1)),
      throwsArgumentError,
    );
  });

  test('cannot end when no period is open', () async {
    final store = await PeriodStore.load();
    expect(() => store.endPeriod(today()), throwsArgumentError);
  });

  test('cannot start before the previous period ended', () async {
    final store = await PeriodStore.load();
    final firstStart = addDays(today(), -20);
    await store.startPeriod(firstStart);
    await store.endPeriod(addDays(firstStart, 4));

    expect(
      () => store.startPeriod(firstStart),
      throwsArgumentError,
    );
    expect(store.earliestStartDate(), addDays(firstStart, 5));

    await store.startPeriod(addDays(firstStart, 5));
    expect(store.records, hasLength(2));
  });

  test('first start may not be more than a year back', () async {
    final store = await PeriodStore.load();
    expect(store.earliestStartDate(), addDays(today(), -365));
    expect(
      () => store.startPeriod(addDays(today(), -366)),
      throwsArgumentError,
    );
  });

  test('earliest end date is the open period start', () async {
    final store = await PeriodStore.load();
    final start = addDays(today(), -6);
    await store.startPeriod(start);
    expect(store.earliestEndDate(), start);
  });

  test('notifies listeners on change', () async {
    final store = await PeriodStore.load();
    var notifications = 0;
    store.addListener(() => notifications++);
    await store.startPeriod(addDays(today(), -2));
    await store.endPeriod(today());
    expect(notifications, 2);
  });

  test('rejects a start before the previous end with a message', () async {
    final store = await PeriodStore.load();
    final firstStart = addDays(today(), -30);
    await store.startPeriod(firstStart);
    await store.endPeriod(addDays(firstStart, 5));

    try {
      await store.startPeriod(addDays(firstStart, 4));
      fail('A start before the previous end should be rejected');
    } on ArgumentError catch (error) {
      expect(error.message, isNotEmpty);
    }
  });

  test('loads an open period that started last year', () async {
    SharedPreferences.setMockInitialValues({
      'periods_v1': '[{"start":"2025-12-20"}]',
    });
    final store = await PeriodStore.load();

    expect(store.records, hasLength(1));
    expect(store.isOnPeriod, isTrue);
    expect(store.last!.start, DateTime(2025, 12, 20));
    expect(store.daysSinceLastStart(today()), greaterThan(300));
  });

  group('logging a past period', () {
    test('adds a finished period and persists it', () async {
      final store = await PeriodStore.load();
      final start = addDays(today(), -40);
      final end = addDays(start, 4);

      await store.addPastPeriod(start: start, end: end);

      expect(store.records, hasLength(1));
      expect(store.records.single.start, start);
      expect(store.records.single.end, end);
      expect(store.records.single.lengthDays, 5);
      expect(store.isOnPeriod, isFalse);

      final reloaded = await PeriodStore.load();
      expect(reloaded.records.single.end, end);
    });

    test('keeps records sorted by start', () async {
      final store = await PeriodStore.load();
      final newer = addDays(today(), -10);
      final older = addDays(today(), -40);

      await store.addPastPeriod(start: newer, end: addDays(newer, 4));
      await store.addPastPeriod(start: older, end: addDays(older, 4));

      expect(store.records.map((r) => r.start), [older, newer]);
    });

    test('rejects a period that overlaps another', () async {
      final store = await PeriodStore.load();
      final start = addDays(today(), -40);
      await store.addPastPeriod(start: start, end: addDays(start, 4));

      expect(
        () => store.addPastPeriod(
          start: addDays(start, 3),
          end: addDays(start, 8),
        ),
        throwsArgumentError,
      );
    });

    test('rejects an end before the start', () async {
      final store = await PeriodStore.load();
      final start = addDays(today(), -40);

      expect(
        () => store.addPastPeriod(start: start, end: addDays(start, -1)),
        throwsArgumentError,
      );
    });

    test('rejects dates in the future', () async {
      final store = await PeriodStore.load();

      expect(
        () => store.addPastPeriod(
          start: addDays(today(), 1),
          end: addDays(today(), 3),
        ),
        throwsArgumentError,
      );
      expect(
        () => store.addPastPeriod(start: today(), end: addDays(today(), 1)),
        throwsArgumentError,
      );
    });
  });

  group('deleting a period', () {
    test('removes it and persists the change', () async {
      final store = await PeriodStore.load();
      final first = addDays(today(), -40);
      final second = addDays(today(), -10);
      await store.addPastPeriod(start: first, end: addDays(first, 4));
      await store.addPastPeriod(start: second, end: addDays(second, 4));

      await store.deletePeriod(store.records.first);

      expect(store.records.single.start, second);
      final reloaded = await PeriodStore.load();
      expect(reloaded.records.single.start, second);
    });

    test('can remove the period that is in progress', () async {
      final store = await PeriodStore.load();
      await store.startPeriod(addDays(today(), -2));
      expect(store.isOnPeriod, isTrue);

      await store.deletePeriod(store.records.single);

      expect(store.records, isEmpty);
      expect(store.isOnPeriod, isFalse);
      expect((await PeriodStore.load()).records, isEmpty);
    });

    test('notifies listeners once', () async {
      final store = await PeriodStore.load();
      final start = addDays(today(), -10);
      await store.addPastPeriod(start: start, end: addDays(start, 4));

      var notifications = 0;
      store.addListener(() => notifications++);
      await store.deletePeriod(store.records.single);

      expect(notifications, 1);
    });

    test('ignores a period that is no longer recorded', () async {
      final store = await PeriodStore.load();
      final start = addDays(today(), -10);
      await store.addPastPeriod(start: start, end: addDays(start, 4));
      final missing = PeriodRecord(start: addDays(today(), -20));

      var notifications = 0;
      store.addListener(() => notifications++);
      await store.deletePeriod(missing);

      expect(store.records, hasLength(1));
      expect(notifications, 0);
    });
  });

  group('editing a period', () {
    test('moves the dates and persists them', () async {
      final store = await PeriodStore.load();
      final start = addDays(today(), -40);
      await store.addPastPeriod(start: start, end: addDays(start, 4));

      await store.updatePeriod(
        store.records.single,
        start: addDays(start, 1),
        end: addDays(start, 6),
      );

      expect(store.records.single.start, addDays(start, 1));
      expect(store.records.single.end, addDays(start, 6));

      final reloaded = await PeriodStore.load();
      expect(reloaded.records.single.start, addDays(start, 1));
      expect(reloaded.records.single.end, addDays(start, 6));
    });

    test('rejects a move onto another period', () async {
      final store = await PeriodStore.load();
      final first = addDays(today(), -40);
      final second = addDays(today(), -10);
      await store.addPastPeriod(start: first, end: addDays(first, 4));
      await store.addPastPeriod(start: second, end: addDays(second, 4));

      expect(
        () => store.updatePeriod(
          store.records.first,
          start: first,
          end: addDays(second, 1),
        ),
        throwsArgumentError,
      );
    });

    test('re-sorts when a period moves before another', () async {
      final store = await PeriodStore.load();
      final first = addDays(today(), -40);
      final second = addDays(today(), -10);
      await store.addPastPeriod(start: first, end: addDays(first, 4));
      await store.addPastPeriod(start: second, end: addDays(second, 4));

      final moved = addDays(today(), -60);
      await store.updatePeriod(
        store.records.last,
        start: moved,
        end: addDays(moved, 4),
      );

      expect(store.records.map((r) => r.start), [moved, first]);
    });

    test('can reopen the most recent period', () async {
      final store = await PeriodStore.load();
      final start = addDays(today(), -6);
      await store.startPeriod(start);
      await store.endPeriod(addDays(start, 4));
      expect(store.isOnPeriod, isFalse);

      await store.updatePeriod(store.records.single, start: start, end: null);

      expect(store.isOnPeriod, isTrue);
      expect(store.last!.end, isNull);
    });

    test('cannot reopen an older period', () async {
      final store = await PeriodStore.load();
      final older = addDays(today(), -40);
      final newer = addDays(today(), -10);
      await store.addPastPeriod(start: older, end: addDays(older, 4));
      await store.addPastPeriod(start: newer, end: addDays(newer, 4));

      expect(
        () => store.updatePeriod(store.records.first, start: older, end: null),
        throwsArgumentError,
      );
    });

    test('rejects a period that is not recorded', () async {
      final store = await PeriodStore.load();
      final start = addDays(today(), -3);

      expect(
        () => store.updatePeriod(
          PeriodRecord(start: start),
          start: start,
        ),
        throwsArgumentError,
      );
    });

    test('saving unchanged dates does not notify', () async {
      final store = await PeriodStore.load();
      final start = addDays(today(), -40);
      final end = addDays(start, 4);
      await store.addPastPeriod(start: start, end: end);

      var notifications = 0;
      store.addListener(() => notifications++);
      await store.updatePeriod(store.records.single, start: start, end: end);

      expect(notifications, 0);
    });
  });
}
