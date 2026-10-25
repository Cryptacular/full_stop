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

  Future<void> _save() async {
    final json = jsonEncode(_records.map((record) => record.toJson()).toList());
    await _prefs.setString(storageKey, json);
  }
}
