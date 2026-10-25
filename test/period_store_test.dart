import 'package:flutter_test/flutter_test.dart';
import 'package:full_stop/logic/date_utils.dart';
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
}
