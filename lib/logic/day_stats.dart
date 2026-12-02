import '../core/date_utils.dart';
import '../data/grades.dart';
import '../models/habit.dart';
import 'schedule.dart';

String completionKey(String habitId, DateTime date) => '$habitId|${dateKey(date)}';

class RoutineDay {
  const RoutineDay(this.scheduled, this.completed, this.stars, this.doneStars);
  final int scheduled;
  final int completed;
  final int stars;
  final int doneStars;
  int? get percent => stars == 0 ? null : (doneStars * 100 / stars).round();
}

/// Everything derived for one calendar day. Never stored.
class DayStats {
  const DayStats(this.date, this.routines);
  final DateTime date;
  final Map<String, RoutineDay> routines;

  int get scheduled => routines.values.fold(0, (a, r) => a + r.scheduled);
  int get completed => routines.values.fold(0, (a, r) => a + r.completed);
  int get totalStars => routines.values.fold(0, (a, r) => a + r.stars);
  int get doneStars => routines.values.fold(0, (a, r) => a + r.doneStars);

  /// score = completed scheduled stars / total scheduled stars * 100 (null if nothing scheduled).
  int? get score => totalStars == 0 ? null : (doneStars * 100 / totalStars).round();
  String? get grade => score == null ? null : gradeRuleFor(score!).grade;
  bool get isPerfect => scheduled > 0 && completed == scheduled;
}

DayStats computeDayStats(DateTime date, List<Habit> habits, Set<String> completions) {
  final sched = <String, int>{};
  final done = <String, int>{};
  final stars = <String, int>{};
  final doneStars = <String, int>{};
  for (final h in habits) {
    if (!isScheduledOn(h, date)) continue;
    sched[h.routineId] = (sched[h.routineId] ?? 0) + 1;
    stars[h.routineId] = (stars[h.routineId] ?? 0) + h.stars;
    if (completions.contains(completionKey(h.id, date))) {
      done[h.routineId] = (done[h.routineId] ?? 0) + 1;
      doneStars[h.routineId] = (doneStars[h.routineId] ?? 0) + h.stars;
    }
  }
  return DayStats(
    dateOnly(date),
    {
      for (final id in sched.keys)
        id: RoutineDay(sched[id]!, done[id] ?? 0, stars[id]!, doneStars[id] ?? 0),
    },
  );
}
