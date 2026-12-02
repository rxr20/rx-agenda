import '../core/date_utils.dart';
import '../data/grades.dart';
import '../logic/schedule.dart';
import '../logic/day_stats.dart';
import '../logic/streaks.dart';
import '../models/habit.dart';
import '../models/journal_entry.dart';
import '../models/task.dart';
import 'app_state.dart';

class HabitStats {
  const HabitStats({
    required this.current,
    required this.best,
    required this.completed,
    required this.scheduled,
    required this.weekly,
    required this.monthly,
  });
  final int current;
  final int best;
  final int completed;
  final int scheduled;
  final List<int?> weekly; // last 8 weeks, oldest first, percent
  final List<int?> monthly; // last 6 months
  int get rate => scheduled == 0 ? 0 : (completed * 100 / scheduled).round();
}

class RoutineStats {
  const RoutineStats({
    required this.current,
    required this.best,
    required this.scheduled,
    required this.completed,
    required this.percent,
    required this.habitCount,
    required this.weekly,
    required this.monthly,
  });
  final int current;
  final int best;
  final int scheduled;
  final int completed;
  final int? percent;
  final int habitCount;
  final List<int?> weekly;
  final List<int?> monthly;
  String get grade => percent == null ? '-' : gradeRuleFor(percent!).grade;
}

/// Read-only derived data. Nothing here is stored.
extension Insights on AppState {
  /// Day streak: consecutive days with grade C or better. Days with nothing scheduled are neutral.
  Streak dayStreak([DateTime? upTo]) {
    final end = upTo ?? today;
    final seq = <bool?>[];
    for (final d in daysBetween(trackingStart, end)) {
      final sc = statsFor(d).score;
      bool? v = sc == null ? null : sc >= goodDayMinScore;
      if (v == false && sameDay(d, today)) v = null; // today still in progress
      seq.add(v);
    }
    return computeStreak(seq);
  }

  Streak routineStreak(String routineId) {
    final seq = <bool?>[];
    for (final d in daysBetween(trackingStart, today)) {
      final r = statsFor(d).routines[routineId];
      bool? v = r == null ? null : r.completed == r.scheduled;
      if (v == false && sameDay(d, today)) v = null;
      seq.add(v);
    }
    return computeStreak(seq);
  }

  HabitStats habitStats(Habit h) {
    final start = h.start.isBefore(trackingStart) ? h.start : trackingStart;
    final from = start.isBefore(addDays(today, -1100)) ? addDays(today, -1100) : start;
    final seq = <bool?>[];
    var completed = 0;
    var scheduled = 0;
    for (final d in daysBetween(from, today)) {
      if (!isScheduledOn(h, d)) {
        seq.add(null);
        continue;
      }
      scheduled++;
      final done = completions.contains(completionKey(h.id, d));
      if (done) completed++;
      bool? v = done;
      if (!done && sameDay(d, today)) v = null;
      seq.add(v);
    }
    final st = computeStreak(seq);
    (int, int) day(DateTime d) {
      if (!isScheduledOn(h, d)) return (0, 0);
      return (completions.contains(completionKey(h.id, d)) ? 1 : 0, 1);
    }

    return HabitStats(
      current: st.current,
      best: st.best,
      completed: completed,
      scheduled: scheduled,
      weekly: trend(8, false, day),
      monthly: trend(6, true, day),
    );
  }

  RoutineStats routineStats(String routineId) {
    var scheduled = 0;
    var completed = 0;
    var stars = 0;
    var doneStars = 0;
    for (final d in daysBetween(trackingStart, today)) {
      final r = statsFor(d).routines[routineId];
      if (r == null) continue;
      scheduled += r.scheduled;
      completed += r.completed;
      stars += r.stars;
      doneStars += r.doneStars;
    }
    (int, int) day(DateTime d) {
      final r = statsFor(d).routines[routineId];
      return r == null ? (0, 0) : (r.doneStars, r.stars);
    }

    final st = routineStreak(routineId);
    return RoutineStats(
      current: st.current,
      best: st.best,
      scheduled: scheduled,
      completed: completed,
      percent: stars == 0 ? null : (doneStars * 100 / stars).round(),
      habitCount: habits.where((h) => h.routineId == routineId).length,
      weekly: trend(8, false, day),
      monthly: trend(6, true, day),
    );
  }

  /// Percent per bucket (weeks start Monday, or calendar months), oldest first.
  List<int?> trend(int count, bool monthly, (int, int) Function(DateTime) f) {
    final out = <int?>[];
    for (var i = count - 1; i >= 0; i--) {
      final DateTime from;
      DateTime to;
      if (monthly) {
        from = DateTime(today.year, today.month - i, 1);
        to = DateTime(from.year, from.month + 1, 0);
      } else {
        from = addDays(mondayOf(today), -7 * i);
        to = addDays(from, 6);
      }
      if (to.isAfter(today)) to = today;
      var done = 0;
      var total = 0;
      for (final d in daysBetween(from, to)) {
        final r = f(d);
        done += r.$1;
        total += r.$2;
      }
      out.add(total == 0 ? null : (done * 100 / total).round());
    }
    return out;
  }

  // ---- per-day content lookups ----
  List<TaskItem> tasksForDay(DateTime d) {
    final k = dateKey(d);
    return tasks.where((t) => t.dueDate == k || (t.completedAt != null && dateKey(t.completedAt!) == k)).toList();
  }

  int tasksDoneOn(DateTime d) {
    final k = dateKey(d);
    final live = tasks.where((t) => t.completed && t.completedAt != null && dateKey(t.completedAt!) == k).length;
    final snap = dayRecords[k]?.tasksDone ?? 0; // survives Purge Done
    return live > snap ? live : snap;
  }

  List<JournalEntry> entriesOn(DateTime d, [JournalKind? kind]) {
    final k = dateKey(d);
    return journal.where((e) => e.date == k && (kind == null || e.kind == kind)).toList()
      ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
  }

  double? moodOn(DateTime d) {
    final moods = entriesOn(d, JournalKind.diary).where((e) => e.mood != null).map((e) => e.mood!).toList();
    if (moods.isEmpty) return null;
    return moods.reduce((a, b) => a + b) / moods.length;
  }
}
