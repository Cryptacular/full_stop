import '../logic/date_utils.dart';

/// A single recorded period. [start] and [end] are calendar dates.
/// An open period (`end == null`) means the user is currently on their period.
class PeriodRecord {
  final DateTime start;
  final DateTime? end;

  PeriodRecord({required DateTime start, DateTime? end})
      : start = dateOnly(start),
        end = end == null ? null : dateOnly(end);

  bool get isOpen => end == null;

  /// Calendar days the period covered, or null while it is still open.
  int? get lengthDays {
    final last = end;
    return last == null ? null : daysBetween(start, last) + 1;
  }

  PeriodRecord copyWith({DateTime? start, DateTime? end}) =>
      PeriodRecord(start: start ?? this.start, end: end ?? this.end);

  Map<String, dynamic> toJson() => {
        'start': toIso(start),
        if (end != null) 'end': toIso(end!),
      };

  factory PeriodRecord.fromJson(Map<String, dynamic> json) {
    final start = json['start'] as String?;
    if (start == null) {
      throw const FormatException('PeriodRecord is missing "start"');
    }
    final end = json['end'] as String?;
    return PeriodRecord(
      start: fromIso(start),
      end: end == null ? null : fromIso(end),
    );
  }

  @override
  String toString() => 'PeriodRecord(${toIso(start)}..${end == null ? '-' : toIso(end!)})';

  @override
  bool operator ==(Object other) =>
      other is PeriodRecord && other.start == start && other.end == end;

  @override
  int get hashCode => Object.hash(start, end);
}
