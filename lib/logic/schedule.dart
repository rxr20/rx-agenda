import '../core/date_utils.dart';
import '../models/habit.dart';

/// Is [h] scheduled on [date]? Monthly days that don't exist roll to the month's last day.
bool isScheduledOn(Habit h, DateTime date) {
  final d = dateOnly(date);
  if (dateKey(d).compareTo(h.startDate) < 0) return false;
  switch (h.scheduleType) {
    case ScheduleType.daily:
      return true;
    case ScheduleType.weekly:
      return h.days.contains(d.weekday);
    case ScheduleType.monthly:
      final dim = daysInMonth(d.year, d.month);
      return h.days.any((x) => (x > dim ? dim : x) == d.day);
  }
}

String scheduleLabel(Habit h) {
  switch (h.scheduleType) {
    case ScheduleType.daily:
      return 'Every day';
    case ScheduleType.weekly:
      final sorted = [...h.days]..sort();
      return sorted.map((d) => weekdayShort[d - 1]).join(', ');
    case ScheduleType.monthly:
      final sorted = [...h.days]..sort();
      return 'Monthly: ${sorted.join(', ')}';
  }
}

const starLabels = ['', 'Tiny', 'Small', 'Normal', 'Important', 'Major'];
