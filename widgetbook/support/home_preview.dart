import 'package:flutter/material.dart';
import 'package:full_stop/models/period_record.dart';
import 'package:full_stop/screens/home_screen.dart';
import 'package:full_stop/state/period_store.dart';

import 'seeded_period_store.dart';

/// Renders [HomeScreen] with a store seeded from [records].
///
/// Home reads `today()` when it builds, so use cases that show a day count
/// ("Day 4") build their records relative to today instead of using fixed
/// dates.
class HomePreview extends StatefulWidget {
  const HomePreview({super.key, required this.records});

  final List<PeriodRecord> records;

  @override
  State<HomePreview> createState() => _HomePreviewState();
}

class _HomePreviewState extends State<HomePreview> {
  late final Future<PeriodStore> _periods = seededPeriodStore(widget.records);

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<PeriodStore>(
      future: _periods,
      builder: (context, snapshot) {
        final periods = snapshot.data;
        if (periods == null) return const SizedBox.shrink();
        return HomeScreen(
          periods: periods,
          settingsScreenBuilder: (_) => const _SettingsPlaceholder(),
        );
      },
    );
  }
}

/// Settings is wired to services the catalog does not start, so the button
/// opens this placeholder instead.
class _SettingsPlaceholder extends StatelessWidget {
  const _SettingsPlaceholder();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(child: Text('Settings is not part of the catalog')),
    );
  }
}
