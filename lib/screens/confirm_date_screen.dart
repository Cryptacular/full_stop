// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../logic/date_utils.dart';
import '../state/period_store.dart';
import '../theme.dart';
import '../widgets/big_button.dart';

enum ConfirmMode { start, end }

/// Asks for the date a period started or finished and saves it.
class ConfirmDateScreen extends StatefulWidget {
  const ConfirmDateScreen({super.key, required this.store, required this.mode});

  final PeriodStore store;
  final ConfirmMode mode;

  @override
  State<ConfirmDateScreen> createState() => _ConfirmDateScreenState();
}

class _ConfirmDateScreenState extends State<ConfirmDateScreen> {
  late DateTime _selected;

  @override
  void initState() {
    super.initState();
    _selected = _clamp(today());
  }

  DateTime get _firstDate => widget.mode == ConfirmMode.start
      ? widget.store.earliestStartDate()
      : widget.store.earliestEndDate();

  DateTime get _lastDate => today();

  DateTime _clamp(DateTime date) {
    if (date.isBefore(_firstDate)) return _firstDate;
    if (date.isAfter(_lastDate)) return _lastDate;
    return date;
  }

  String get _heading => widget.mode == ConfirmMode.start
      ? 'When did your period start?'
      : 'When did your period finish?';

  Future<void> _changeDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selected,
      firstDate: _firstDate,
      lastDate: _lastDate,
      helpText: 'Select date',
    );
    if (picked != null && mounted) {
      setState(() => _selected = _clamp(picked));
    }
  }

  Future<void> _confirm() async {
    try {
      if (widget.mode == ConfirmMode.start) {
        await widget.store.startPeriod(_selected);
      } else {
        await widget.store.endPeriod(_selected);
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
    return Scaffold(
      appBar: AppBar(),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(kScreenPadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(_heading, style: textTheme.headlineMedium),
              const SizedBox(height: kSpaceBetweenGroups),
              Expanded(
                child: Center(
                  child: SingleChildScrollView(
                    child: Text(
                      formatLong(_selected),
                      style: textTheme.displaySmall,
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
              ),
              BigButton(
                label: 'Change date',
                secondary: true,
                onPressed: _changeDate,
              ),
              const SizedBox(height: kSpaceWithinGroup),
              BigButton(label: 'Confirm', onPressed: _confirm),
            ],
          ),
        ),
      ),
    );
  }
}
