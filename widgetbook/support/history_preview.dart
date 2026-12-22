// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:full_stop/models/period_record.dart';
import 'package:full_stop/screens/history_screen.dart';

import 'seeded_store_preview.dart';

/// Renders [HistoryScreen] with a store seeded from [records].
class HistoryPreview extends StatelessWidget {
  const HistoryPreview({super.key, required this.records});

  final List<PeriodRecord> records;

  @override
  Widget build(BuildContext context) {
    return SeededStorePreview(
      records: records,
      builder: (context, periods) => HistoryScreen(periods: periods),
    );
  }
}
