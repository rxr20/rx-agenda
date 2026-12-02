import '../../app/app_state.dart';
import '../../app/insights.dart';
import '../../core/date_utils.dart';
import '../../data/grades.dart';
import '../../logic/day_stats.dart';
import '../../models/journal_entry.dart';

/// Aggregates the already-derived per-day data over a date range (future days are ignored).
class RangeSummary {
  RangeSummary({
    required this.days,
    required this.habitsDone,
    required this.habitsScheduled,
    required this.tasksDone,
    required this.notes,
    required this.dreams,
    required this.diary,
    required this.diamonds,
    required this.avgScore,
    required this.avgMood,
  });

  final List<DayStats> days; // every day in range (including future ones)
  final int habitsDone;
  final int habitsScheduled;
  final int tasksDone;
  final int notes;
  final int dreams;
  final int diary;
  final int diamonds;
  final int? avgScore;
  final double? avgMood;

  String? get grade => avgScore == null ? null : gradeRuleFor(avgScore!).grade;

  factory RangeSummary.of(AppState s, DateTime from, DateTime to) {
    final all = daysBetween(from, to);
    final counted = all.where((d) => !d.isAfter(s.today)).toList();
    var done = 0, sched = 0, tasks = 0, notes = 0, dreams = 0, diary = 0, diamonds = 0;
    final scores = <int>[];
    final moods = <double>[];
    for (final d in counted) {
      final st = s.statsFor(d);
      done += st.completed;
      sched += st.scheduled;
      if (st.score != null) scores.add(st.score!);
      tasks += s.tasksDoneOn(d);
      notes += s.entriesOn(d, JournalKind.note).length;
      dreams += s.entriesOn(d, JournalKind.dream).length;
      diary += s.entriesOn(d, JournalKind.diary).length;
      diamonds += s.dayRecords[dateKey(d)]?.diamonds ?? 0;
      final m = s.moodOn(d);
      if (m != null) moods.add(m);
    }
    return RangeSummary(
      days: [for (final d in all) s.statsFor(d)],
      habitsDone: done,
      habitsScheduled: sched,
      tasksDone: tasks,
      notes: notes,
      dreams: dreams,
      diary: diary,
      diamonds: diamonds,
      avgScore: scores.isEmpty ? null : (scores.reduce((a, b) => a + b) / scores.length).round(),
      avgMood: moods.isEmpty ? null : moods.reduce((a, b) => a + b) / moods.length,
    );
  }
}
