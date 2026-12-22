// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:full_stop/models/period_record.dart';
import 'package:full_stop/screens/home_screen.dart';

import 'seeded_store_preview.dart';

/// Renders [HomeScreen] with a store seeded from [records].
class HomePreview extends StatelessWidget {
  const HomePreview({super.key, required this.records});

  final List<PeriodRecord> records;

  @override
  Widget build(BuildContext context) {
    return SeededStorePreview(
      records: records,
      builder: (context, periods) => HomeScreen(
        periods: periods,
        settingsScreenBuilder: (_) => const _SettingsPlaceholder(),
      ),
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
