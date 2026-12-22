// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:full_stop/models/period_record.dart';
import 'package:full_stop/state/period_store.dart';

import 'seeded_period_store.dart';

/// Loads a [PeriodStore] seeded from [records] and hands it to [builder].
///
/// Home and History read `today()` when they build, so use cases describe
/// their records relative to today instead of using fixed dates.
class SeededStorePreview extends StatefulWidget {
  const SeededStorePreview({
    super.key,
    required this.records,
    required this.builder,
  });

  final List<PeriodRecord> records;

  final Widget Function(BuildContext context, PeriodStore periods) builder;

  @override
  State<SeededStorePreview> createState() => _SeededStorePreviewState();
}

class _SeededStorePreviewState extends State<SeededStorePreview> {
  late final Future<PeriodStore> _periods = seededPeriodStore(widget.records);

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<PeriodStore>(
      future: _periods,
      builder: (context, snapshot) {
        final periods = snapshot.data;
        if (periods == null) return const SizedBox.shrink();
        return widget.builder(context, periods);
      },
    );
  }
}
