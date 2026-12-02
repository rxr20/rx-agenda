const monthNames = [
  'January', 'February', 'March', 'April', 'May', 'June',
  'July', 'August', 'September', 'October', 'November', 'December'
];
const monthShort = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
];
const weekdayNames = [
  'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'
];
const weekdayShort = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
const weekdayInitial = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

String _two(int n) => n.toString().padLeft(2, '0');

DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

/// Stable storage key, e.g. 2026-10-06.
String dateKey(DateTime d) => '${d.year.toString().padLeft(4, '0')}-${_two(d.month)}-${_two(d.day)}';

DateTime parseKey(String k) {
  final p = k.split('-');
  if (p.length != 3) throw FormatException('Bad date key: $k');
  return DateTime(int.parse(p[0]), int.parse(p[1]), int.parse(p[2]));
}

bool isValidKey(String k) {
  try {
    parseKey(k);
    return RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(k);
  } catch (_) {
    return false;
  }
}

DateTime addDays(DateTime d, int n) => DateTime(d.year, d.month, d.day + n);
int daysInMonth(int year, int month) => DateTime(year, month + 1, 0).day;
DateTime mondayOf(DateTime d) => addDays(dateOnly(d), 1 - d.weekday);
bool sameDay(DateTime a, DateTime b) => a.year == b.year && a.month == b.month && a.day == b.day;

List<DateTime> daysBetween(DateTime from, DateTime to) {
  final out = <DateTime>[];
  final end = dateOnly(to);
  for (var d = dateOnly(from); !d.isAfter(end); d = addDays(d, 1)) {
    out.add(d);
  }
  return out;
}

String fmtMonthDay(DateTime d) => '${monthShort[d.month - 1]} ${d.day}';
String fmtLong(DateTime d) => '${weekdayNames[d.weekday - 1]}, ${monthShort[d.month - 1]} ${d.day}';
String fmtMonthYear(DateTime d) => '${monthNames[d.month - 1]} ${d.year}';
String fmtFull(DateTime d) => '${fmtLong(d)}, ${d.year}';
