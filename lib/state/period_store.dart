import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../logic/date_utils.dart';
import '../models/period_record.dart';

/// Owns the recorded periods and persists them in `shared_preferences`.
/// Period dates never leave the device except through `CalendarService`.
class PeriodStore extends ChangeNotifier {
  static const String storageKey = 'periods_v1';

  /// How far back a period may be logged when nothing else constrains it.
  static const int earliestStartWindowDays = 365;

  final SharedPreferences _prefs;
  final List<PeriodRecord> _records;

  PeriodStore._(this._prefs, this._records);

  static Future<PeriodStore> load() async {
    final prefs = await SharedPreferences.getInstance();
    final records = <PeriodRecord>[];
    final raw = prefs.getString(storageKey);
    if (raw != null && raw.isNotEmpty) {
      try {
        final decoded = jsonDecode(raw);
        if (decoded is List) {
          for (final item in decoded) {
            if (item is Map<String, dynamic>) {
              records.add(PeriodRecord.fromJson(item));
            }
          }
        }
      } on FormatException {
        records.clear();
        await prefs.remove(storageKey);
      }
    }
    records.sort((a, b) => a.start.compareTo(b.start));
    return PeriodStore._(prefs, records);
  }

  /// Recorded periods, sorted by start date.
  List<PeriodRecord> get records => List.unmodifiable(_records);

  bool get isEmpty => _records.isEmpty;

  /// The user is on their period iff the latest record has no end date.
  bool get isOnPeriod => _records.isNotEmpty && _records.last.isOpen;

  PeriodRecord? get last => _records.isEmpty ? null : _records.last;

  /// Days since the latest period started, or null when nothing is recorded.
  int? daysSinceLastStart(DateTime referenceDay) {
    final latest = last;
    if (latest == null) return null;
    return daysBetween(latest.start, dateOnly(referenceDay));
  }

  /// Earliest date the picker may offer for a period start.
  DateTime earliestStartDate() {
    final previous = last;
    final windowStart = addDays(today(), -earliestStartWindowDays);
    if (previous == null) return windowStart;
    final previousEnd = previous.end ?? previous.start;
    final afterPrevious = addDays(previousEnd, 1);
    return afterPrevious.isAfter(windowStart) ? afterPrevious : windowStart;
  }

  /// Earliest date the picker may offer for a period end.
  DateTime earliestEndDate() {
    if (!isOnPeriod) return addDays(today(), -earliestStartWindowDays);
    return _records.last.start;
  }

  Future<void> startPeriod(DateTime date) async {
    final start = dateOnly(date);
    if (start.isAfter(today())) {
      throw ArgumentError('A period cannot start in the future.');
    }
    if (isOnPeriod) {
      throw ArgumentError('A period is already in progress.');
    }
    if (start.isBefore(earliestStartDate())) {
      throw ArgumentError('A period cannot start before the previous one ended.');
    }
    _records.add(PeriodRecord(start: start));
    _records.sort((a, b) => a.start.compareTo(b.start));
    await _save();
    notifyListeners();
  }

  Future<void> endPeriod(DateTime date) async {
    if (!isOnPeriod) {
      throw ArgumentError('No period is in progress.');
    }
    final end = dateOnly(date);
    final open = _records.last;
    if (end.isBefore(open.start)) {
      throw ArgumentError('A period cannot end before it started.');
    }
    if (end.isAfter(today())) {
      throw ArgumentError('A period cannot end in the future.');
    }
    _records[_records.length - 1] = open.copyWith(end: end);
    await _save();
    notifyListeners();
  }

  /// Logs a period that has already finished, for example one the user forgot
  /// to record at the time. [end] must be on or after [start].
  Future<void> addPastPeriod({
    required DateTime start,
    required DateTime end,
  }) async {
    final record = PeriodRecord(start: start, end: end);
    _check(record);
    _records.add(record);
    _records.sort((a, b) => a.start.compareTo(b.start));
    await _save();
    notifyListeners();
  }

  /// Replaces the dates of [original], which must be one of [records].
  ///
  /// A null [end] leaves the period open, which is only allowed for the most
  /// recent period (the user is on it now).
  Future<void> updatePeriod(
    PeriodRecord original, {
    required DateTime start,
    DateTime? end,
  }) async {
    final index = _records.indexWhere((record) => identical(record, original));
    if (index < 0) {
      throw ArgumentError('That period is no longer recorded.');
    }
    final updated = PeriodRecord(start: start, end: end);
    if (updated == original) return;
    _check(updated, ignoring: index);
    _records[index] = updated;
    _records.sort((a, b) => a.start.compareTo(b.start));
    await _save();
    notifyListeners();
  }

  /// Removes [record] from the log. Does nothing when it is already gone.
  Future<void> deletePeriod(PeriodRecord record) async {
    final index = _records.indexOf(record);
    if (index < 0) return;
    _records.removeAt(index);
    await _save();
    notifyListeners();
  }

  /// Throws [ArgumentError] with a human-readable message when [candidate]
  /// cannot be stored next to the other records.
  void _check(PeriodRecord candidate, {int? ignoring}) {
    final start = candidate.start;
    final end = candidate.end;
    if (start.isAfter(today())) {
      throw ArgumentError('A period cannot start in the future.');
    }
    if (end != null) {
      if (end.isAfter(today())) {
        throw ArgumentError('A period cannot end in the future.');
      }
      if (end.isBefore(start)) {
        throw ArgumentError('A period cannot end before it started.');
      }
    }

    for (var i = 0; i < _records.length; i++) {
      if (i == ignoring) continue;
      final other = _records[i];
      if (end == null && other.start.isAfter(start)) {
        throw ArgumentError('Only the most recent period can be in progress.');
      }
      // Two periods overlap unless one ends before the other starts. An open
      // period counts as running until the end of time.
      final startsAfterOtherEnd = other.end != null && start.isAfter(other.end!);
      final otherStartsAfterEnd = end != null && other.start.isAfter(end);
      if (!startsAfterOtherEnd && !otherStartsAfterEnd) {
        throw ArgumentError('That overlaps another logged period.');
      }
    }
  }

  Future<void> _save() async {
    final json = jsonEncode(_records.map((record) => record.toJson()).toList());
    await _prefs.setString(storageKey, json);
  }
}
