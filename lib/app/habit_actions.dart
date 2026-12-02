import '../core/date_utils.dart';
import '../logic/day_stats.dart';
import '../logic/schedule.dart';
import '../models/habit.dart';
import 'app_state.dart';

extension HabitActions on AppState {
  void saveHabit(Habit h) {
    final i = habits.indexWhere((x) => x.id == h.id);
    final list = [...habits];
    if (i < 0) {
      list.add(h);
    } else {
      list[i] = h;
    }
    habits = list;
    saveDoc('habits', h.id, h.toJson());
    changed();
  }

  /// Removes the habit AND its completion history. Callers must confirm first.
  void deleteHabit(String id) {
    habits = habits.where((h) => h.id != id).toList();
    final gone = completions.where((k) => k.startsWith('$id|')).toList();
    completions = completions.where((k) => !k.startsWith('$id|')).toSet();
    removeDoc('habits', id);
    removeDocs('completions', gone);
    changed();
  }

  int completionCountFor(String habitId) => completions.where((k) => k.startsWith('$habitId|')).length;

  bool canToggle(Habit h, DateTime date) => !dateOnly(date).isAfter(today) && isScheduledOn(h, date);

  /// Complete/uncomplete, including retroactively. Returns false if not allowed.
  bool toggleCompletion(Habit h, DateTime date) {
    if (!canToggle(h, date)) return false;
    final key = completionKey(h.id, date);
    final next = {...completions};
    if (next.contains(key)) {
      next.remove(key);
      removeDoc('completions', key);
    } else {
      next.add(key);
      saveDoc('completions', key, {'id': key, 'habitId': h.id, 'date': dateKey(date)});
    }
    completions = next;
    changed();
    return true;
  }

  bool isDone(Habit h, DateTime date) => completions.contains(completionKey(h.id, date));

  List<Habit> habitsScheduledOn(DateTime d) {
    final list = habits.where((h) => isScheduledOn(h, d)).toList();
    list.sort((a, b) => b.stars.compareTo(a.stars));
    return list;
  }

  /// Last [n] scheduled days (up to today) with completion flags, oldest first.
  List<(DateTime, bool)> recentHistory(Habit h, int n) {
    final out = <(DateTime, bool)>[];
    var d = today;
    final start = h.start;
    var guard = 0;
    while (out.length < n && !d.isBefore(start) && guard++ < 800) {
      if (isScheduledOn(h, d)) out.add((d, isDone(h, d)));
      d = addDays(d, -1);
    }
    return out.reversed.toList();
  }
}
