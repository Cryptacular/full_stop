// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../logic/constants.dart';
import '../logic/date_utils.dart';
import '../models/period_record.dart';
import '../state/period_store.dart';
import '../theme.dart';
import '../widgets/big_button.dart';
import '../widgets/date_field.dart';

/// Logs a period the user missed, or changes the dates of one already recorded.
class EditPeriodScreen extends StatefulWidget {
  const EditPeriodScreen({super.key, required this.store, this.record});

  final PeriodStore store;

  /// The period to edit, or null to log a new one in the past.
  final PeriodRecord? record;

  @override
  State<EditPeriodScreen> createState() => _EditPeriodScreenState();
}

class _EditPeriodScreenState extends State<EditPeriodScreen> {
  DateTime? _start;
  DateTime? _end;

  bool get _isNew => widget.record == null;

  /// Only the most recent period may be left open, so only it can go back to
  /// "not finished".
  bool get _canStayOpen =>
      !_isNew && identical(widget.record, widget.store.last);

  bool get _canSave => _start != null && (_end != null || _canStayOpen);

  @override
  void initState() {
    super.initState();
    _start = widget.record?.start;
    _end = widget.record?.end;
  }

  DateTime get _firstDate {
    final window = addDays(today(), -PeriodStore.earliestStartWindowDays);
    final start = _start;
    return start != null && start.isBefore(window) ? start : window;
  }

  DateTime get _lastDate => today();

  Future<void> _pickStart() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _start ?? _lastDate,
      firstDate: _firstDate,
      lastDate: _lastDate,
      helpText: 'Select start date',
    );
    if (picked == null || !mounted) return;
    setState(() {
      _start = picked;
      if (_isNew) {
        // A missed period is usually a few days long; offer that and let the
        // user adjust it.
        final guess = addDays(picked, defaultPeriodLengthDays - 1);
        _end = guess.isAfter(_lastDate) ? _lastDate : guess;
      } else if (_end != null && _end!.isBefore(picked)) {
        _end = picked;
      }
    });
  }

  Future<void> _pickEnd() async {
    final start = _start;
    if (start == null) return;
    final picked = await showDatePicker(
      context: context,
      initialDate: _end ?? start,
      firstDate: start,
      lastDate: _lastDate,
      helpText: 'Select end date',
    );
    if (picked != null && mounted) setState(() => _end = picked);
  }

  Future<void> _save() async {
    final start = _start;
    if (start == null) return;
    try {
      if (_isNew) {
        await widget.store.addPastPeriod(start: start, end: _end ?? start);
      } else {
        await widget.store.updatePeriod(
          widget.record!,
          start: start,
          end: _end,
        );
      }
      if (mounted) Navigator.of(context).pop();
    } on ArgumentError catch (error) {
      final message = error.message?.toString() ?? 'That date cannot be used.';
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final end = _end;
    return Scaffold(
      appBar: AppBar(),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(kScreenPadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                _isNew ? 'Log a past period' : 'Edit period',
                style: textTheme.headlineMedium,
              ),
              const SizedBox(height: kSpaceBetweenGroups),
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      DateField(
                        label: 'Start',
                        value: _start == null
                            ? 'Choose a date'
                            : formatLong(_start!),
                        onTap: _pickStart,
                      ),
                      const SizedBox(height: kSpaceWithinGroup),
                      DateField(
                        label: 'End',
                        value: end != null
                            ? formatLong(end)
                            : (_canStayOpen ? 'Not set' : 'Choose a date'),
                        onTap: _start == null ? null : _pickEnd,
                      ),
                      if (_canStayOpen && end != null) ...[
                        const SizedBox(height: 8),
                        Align(
                          alignment: Alignment.centerLeft,
                          child: TextButton(
                            onPressed: () => setState(() => _end = null),
                            child: const Text('Not finished yet'),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              BigButton(label: 'Save', onPressed: _canSave ? _save : null),
            ],
          ),
        ),
      ),
    );
  }
}
