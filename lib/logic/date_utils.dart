/// Calendar-date helpers. Dates are always local midnight with no time-of-day.
///
/// Day arithmetic goes through UTC so daylight-saving changes can never shift a
/// day count. Never subtract raw local `DateTime`s to count days.
library;

const List<String> _monthShort = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', //
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
];

const List<String> _monthLong = [
  'January', 'February', 'March', 'April', 'May', 'June', //
  'July', 'August', 'September', 'October', 'November', 'December',
];

/// Indexed by `DateTime.weekday - 1` (Monday first).
const List<String> _weekdayShort = [
  'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun',
];

const List<String> _weekdayLong = [
  'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday',
];

/// Local midnight of the given date.
DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

/// Local midnight of today.
DateTime today() => dateOnly(DateTime.now());

/// Whole days from [a] to [b]. Negative when [b] is earlier than [a].
int daysBetween(DateTime a, DateTime b) {
  final from = DateTime.utc(a.year, a.month, a.day);
  final to = DateTime.utc(b.year, b.month, b.day);
  return to.difference(from).inDays;
}

/// Calendar day [days] after [d] (negative goes backwards).
DateTime addDays(DateTime d, int days) => DateTime(d.year, d.month, d.day + days);

String _pad2(int value) => value.toString().padLeft(2, '0');

/// `yyyy-MM-dd`.
String toIso(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${_pad2(d.month)}-${_pad2(d.day)}';

DateTime fromIso(String s) {
  final parts = s.split('-');
  if (parts.length != 3) {
    throw FormatException('Expected yyyy-MM-dd', s);
  }
  return DateTime(
    int.parse(parts[0]),
    int.parse(parts[1]),
    int.parse(parts[2]),
  );
}

/// e.g. `Fri 14 Nov`.
String formatShort(DateTime d) =>
    '${_weekdayShort[d.weekday - 1]} ${d.day} ${_monthShort[d.month - 1]}';

/// [formatShort] with non-breaking spaces, so a date never splits across lines.
String formatShortNoBreak(DateTime d) =>
    formatShort(d).replaceAll(' ', '\u00A0');

/// e.g. `14 Nov 2026`.
String formatMedium(DateTime d) =>
    '${d.day} ${_monthShort[d.month - 1]} ${d.year}';

/// e.g. `Friday 14 November 2026`.
String formatLong(DateTime d) =>
    '${_weekdayLong[d.weekday - 1]} ${d.day} ${_monthLong[d.month - 1]} ${d.year}';

/// `1 day` / `3 days`.
String dayCountLabel(int days) => days == 1 ? '1 day' : '$days days';
