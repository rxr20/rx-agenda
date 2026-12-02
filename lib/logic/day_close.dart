import '../data/grades.dart';
import '../core/date_utils.dart';
import '../models/day_record.dart';
import 'day_stats.dart';

/// Pure: builds the immutable record for closing a day.
DayRecord buildDayRecord({
  required DateTime date,
  required DayStats stats,
  required int tasksDone,
  required int streak,
  required DateTime now,
}) {
  final score = stats.score;
  var base = 0;
  var bonus = 0;
  var grade = '-';
  if (score != null) {
    final rule = gradeRuleFor(score);
    grade = rule.grade;
    base = rule.diamonds;
    if (stats.isPerfect) bonus += perfectDayBonus;
    bonus += streakBonuses[streak] ?? 0;
  }
  return DayRecord(
    date: dateKey(date),
    score: score ?? 0,
    grade: grade,
    diamonds: base + bonus,
    bonus: bonus,
    closedAt: now,
    habitsDone: stats.completed,
    habitsScheduled: stats.scheduled,
    tasksDone: tasksDone,
    streak: streak,
  );
}

/// Dates that can be closed: from [firstUse] up to the last eligible day, not yet closed.
/// Eligible through yesterday once local time is 03:00 or later, otherwise through the day before.
List<DateTime> pendingCloseDatesFor({
  required DateTime now,
  required DateTime firstUse,
  required Set<String> closedKeys,
}) {
  final today = dateOnly(now);
  final end = now.hour >= 3 ? addDays(today, -1) : addDays(today, -2);
  return daysBetween(firstUse, end).where((d) => !closedKeys.contains(dateKey(d))).toList();
}
