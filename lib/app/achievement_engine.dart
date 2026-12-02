import '../core/date_utils.dart';
import '../data/achievements_data.dart';
import '../data/garden_items.dart';
import '../logic/achievements.dart';
import '../logic/streaks.dart';
import '../models/journal_entry.dart';
import '../models/routine.dart';
import 'app_state.dart';
import 'insights.dart';
import '../models/achievement_progress.dart';

extension AchievementEngine on AppState {
  Map<String, int> computeMetrics() {
    final routineOfHabit = {for (final h in habits) h.id: h.routineId};
    final perRoutine = <String, int>{};
    for (final key in completions) {
      final hid = key.split('|').first;
      final rid = routineOfHabit[hid];
      if (rid != null) perRoutine[rid] = (perRoutine[rid] ?? 0) + 1;
    }

    final perfectSeq = <bool?>[];
    var aDays = 0;
    for (final d in daysBetween(trackingStart, today)) {
      final sc = statsFor(d).score;
      if (sc == null) {
        perfectSeq.add(null);
        continue;
      }
      if (sc >= 80) aDays++;
      bool? v = sc == 100;
      if (v == false && sameDay(d, today)) v = null;
      perfectSeq.add(v);
    }

    var placedValue = 0;
    for (final p in placements) {
      placedValue += gardenItemsById[p.itemId]?.basePrice ?? 0;
    }
    inventory.forEach((id, qty) => placedValue += (gardenItemsById[id]?.basePrice ?? 0) * qty);

    int countKind(JournalKind k) => journal.where((e) => e.kind == k).length;

    final metrics = <String, int>{
      'habitCompletions': completions.length,
      'bestStreak': this.dayStreak().best,
      'closedDays': dayRecords.length,
      'aDays': aDays,
      'perfectRun': computeStreak(perfectSeq).best,
      'habitCount': habits.length,
      'tasksCompleted': settings.completedTasks,
      'tasksOnTime': settings.tasksOnTime,
      'notes': countKind(JournalKind.note),
      'dreams': countKind(JournalKind.dream),
      'diary': countKind(JournalKind.diary),
      'placedItems': placements.length,
      'gardenValue': placedValue,
      'purchases': settings.purchases,
      'diamondsEarned': dayRecords.values.fold(0, (a, r) => a + r.diamonds),
    };
    for (final r in routines) {
      metrics['routine:${r.id}'] = perRoutine[r.id] ?? 0;
      metrics['routineStreak:${r.id}'] = this.routineStreak(r.id).best;
    }
    return metrics;
  }

  void refreshAchievements() {
    final updated = evaluateAchievements(
      defs: achievementDefs,
      metrics: computeMetrics(),
      previous: achievements,
      todayKey: dateKey(today),
    );
    for (final p in updated.values) {
      final old = achievements[p.id];
      final same = old != null &&
          old.progress == p.progress &&
          old.level == p.level &&
          old.unlockedAt == p.unlockedAt;
      if (same) continue;
      if (loaded && p.level > (old?.level ?? 0)) pendingUnlocks.add(UnlockEvent(p.id, p.level));
      achievements[p.id] = p;
      saveDoc('achievements', p.id, p.toJson());
    }
  }
}
