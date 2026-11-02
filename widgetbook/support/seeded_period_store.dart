import 'dart:convert';

import 'package:full_stop/models/period_record.dart';
import 'package:full_stop/state/period_store.dart';

import 'seed_preferences.dart';

/// Builds a [PeriodStore] that already holds [records], so a catalog use case
/// can show one data state without logging periods by hand. [preferences] are
/// seeded next to the records for screens that also read settings.
Future<PeriodStore> seededPeriodStore(
  List<PeriodRecord> records, {
  Map<String, Object> preferences = const <String, Object>{},
}) async {
  final sorted = [...records]..sort((a, b) => a.start.compareTo(b.start));
  seedPreferences({
    ...preferences,
    PeriodStore.storageKey: jsonEncode(
      sorted.map((record) => record.toJson()).toList(),
    ),
  });
  return PeriodStore.load();
}
