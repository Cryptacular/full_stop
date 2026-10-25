import 'package:flutter/material.dart';

import '../models/period_record.dart';
import '../state/period_store.dart';
import '../theme.dart';
import '../widgets/big_button.dart';
import '../widgets/period_tile.dart';
import 'edit_period_screen.dart';

/// Lists every logged period, newest first. Tapping one opens it for editing,
/// and the button at the bottom logs a period the user missed.
class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key, required this.periods});

  final PeriodStore periods;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: const Text('History')),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: periods,
          builder: (context, _) {
            final records = periods.records.reversed.toList();
            return Padding(
              padding: const EdgeInsets.all(kScreenPadding),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: records.isEmpty
                        ? Center(
                            child: Text(
                              'No periods logged yet.',
                              style: textTheme.bodyLarge,
                              textAlign: TextAlign.center,
                            ),
                          )
                        : ListView.builder(
                            itemCount: records.length,
                            itemBuilder: (context, index) {
                              final record = records[index];
                              return PeriodTile(
                                record: record,
                                onTap: () => _openEditor(context, record),
                              );
                            },
                          ),
                  ),
                  const SizedBox(height: kSpaceWithinGroup),
                  BigButton(
                    label: 'Log a past period',
                    secondary: true,
                    onPressed: () => _openEditor(context, null),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  void _openEditor(BuildContext context, PeriodRecord? record) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => EditPeriodScreen(store: periods, record: record),
      ),
    );
  }
}
