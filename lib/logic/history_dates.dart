import '../models/period_record.dart';
import 'date_utils.dart';
import 'prediction.dart';

/// The end date the History list shows for [record]: its recorded end, or —
/// once an open period has run past its estimated finish — that estimated
/// finish, so a forgotten open period stops reading "ongoing" forever. Null
/// while the period is genuinely still ongoing. The estimate is the same one
/// Home uses, so the two screens always agree.
DateTime? historyEndDate(
  PeriodRecord record,
  List<PeriodRecord> records,
  DateTime referenceDay,
) {
  final end = record.end;
  if (end != null) return end;
  final estimatedFinish = estimatedEndDate(record.start, records);
  if (daysBetween(estimatedFinish, referenceDay) > 0) return estimatedFinish;
  return null;
}

/// e.g. `14 Oct 2026 – 18 Oct 2026`, or `14 Oct 2026 – ongoing` when [end] is
/// null.
String historyRangeLabel(PeriodRecord record, DateTime? end) => end == null
    ? '${formatMedium(record.start)} – ongoing'
    : '${formatMedium(record.start)} – ${formatMedium(end)}';

/// e.g. `5 days`, or null while [end] is null.
String? historyLengthLabel(PeriodRecord record, DateTime? end) =>
    end == null ? null : dayCountLabel(daysBetween(record.start, end) + 1);
