import 'dart:convert';

import 'package:full_stop/models/period_record.dart';
import 'package:full_stop/state/period_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Builds a [PeriodStore] that already holds [records], so a catalog use case
/// can show one data state without logging periods by hand.
///
/// The store reads and writes `shared_preferences`' in-memory backend, so the
/// catalog never touches the real period data on the device.
Future<PeriodStore> seededPeriodStore(List<PeriodRecord> records) async {
  final sorted = [...records]..sort((a, b) => a.start.compareTo(b.start));
  // Marked `visibleForTesting`, but it is also the only supported way to swap
  // in the in-memory backend at runtime. Using the real store here would
  // overwrite the periods saved on the device the catalog runs on.
  // ignore: invalid_use_of_visible_for_testing_member
  SharedPreferences.setMockInitialValues({
    PeriodStore.storageKey: jsonEncode(
      sorted.map((record) => record.toJson()).toList(),
    ),
  });
  return PeriodStore.load();
}
