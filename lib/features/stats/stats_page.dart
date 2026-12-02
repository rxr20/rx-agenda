import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../app/app_state.dart';
import '../../app/insights.dart';
import '../../core/date_utils.dart';
import '../../core/responsive.dart';
import '../../core/theme.dart';
import '../../data/garden_items.dart';
import '../../models/journal_entry.dart';
import '../../models/routine.dart';
import '../../widgets/grade_badge.dart';
import '../../widgets/paper.dart';
import '../../widgets/small_widgets.dart';
import '../../widgets/stat_tile.dart';
import 'range_summary.dart';

class StatsPage extends StatelessWidget {
  const StatsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    final cs = Theme.of(context).colorScheme;
    final today = s.today;
    final streak = s.dayStreak();
    final days = daysBetween(s.trackingStart, today);
    final perfect = days.where((d) => s.statsFor(d).isPerfect).length;
    final aDays = days.where((d) => (s.statsFor(d).score ?? -1) >= 80).length;
    final week = RangeSummary.of(s, mondayOf(today), today);
    final month = RangeSummary.of(s, DateTime(today.year, today.month, 1), today);
    final totalDone = s.completions.length;
    final earned = s.dayRecords.values.fold(0, (a, r) => a + r.diamonds);
    var gardenValue = 0;
    for (final p in s.placements) {
      gardenValue += gardenItemsById[p.itemId]?.basePrice ?? 0;
    }

    final last30 = daysBetween(addDays(today, -29), today);
    final heatDays = daysBetween(addDays(mondayOf(today), -7 * 11), addDays(mondayOf(today), 6));
    final taskDays = daysBetween(addDays(today, -13), today);
    final overall = s.trend(8, false, (d) {
      final st = s.statsFor(d);
      return (st.doneStars, st.totalStars);
    });
    final moodDays = last30.where((d) => s.moodOn(d) != null).toList();
    final moods = {for (final d in moodDays) d: s.moodOn(d)!};
    DateTime? best, worst;
    for (final e in moods.entries) {
      if (best == null || e.value > moods[best]!) best = e.key;
      if (worst == null || e.value < moods[worst]!) worst = e.key;
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Stats 📊')),
      body: PaperBackground(
        child: ContentWidth(
          child: ListView(padding: const EdgeInsets.all(Sp.lg), children: [
            StatWrap(tiles: [
              StatTile(emoji: '🔥', label: 'Current streak', value: '${streak.current}', color: AppColors.tomato),
              StatTile(emoji: '🏅', label: 'Best streak', value: '${streak.best}', color: AppColors.mustard),
              StatTile(emoji: '🌈', label: 'Perfect days', value: '$perfect', color: AppColors.plum),
              StatTile(emoji: '🅰️', label: 'A days', value: '$aDays', color: AppColors.leaf),
              StatTile(emoji: '📅', label: 'Weekly score', value: week.avgScore == null ? '–' : '${week.avgScore}%', color: AppColors.sky),
              StatTile(emoji: '🗓️', label: 'Monthly score', value: month.avgScore == null ? '–' : '${month.avgScore}%', color: AppColors.teal),
              StatTile(emoji: '✔️', label: 'Habits completed', value: '$totalDone', color: AppColors.leaf),
              StatTile(emoji: '✅', label: 'Tasks completed', value: '${s.settings.completedTasks}', color: AppColors.sky),
              StatTile(emoji: '💎', label: 'Diamonds earned', value: '$earned', color: AppColors.teal),
              StatTile(emoji: '🌳', label: 'Garden', value: '${s.placements.length} · 💎$gardenValue', color: AppColors.leaf),
            ]),
            const SectionTitle('Routine performance'),
            PaperCard(
              child: Column(children: [
                for (final r in routines) _RoutineRow(routine: r),
              ]),
            ),
            const SectionTitle('Daily grades · last 30 days'),
            PaperCard(
              child: MiniBars(
                height: 70,
                values: [for (final d in last30) s.statsFor(d).score?.toDouble()],
                colors: [for (final d in last30) gradeColor(s.statsFor(d).grade)],
              ),
            ),
            const SectionTitle('Habit heatmap · last 12 weeks'),
            PaperCard(
              child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                for (var w = 0; w < 12; w++)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 2),
                    child: Column(children: [
                      for (var d = 0; d < 7; d++)
                        _HeatCell(day: heatDays[w * 7 + d], s: s),
                    ]),
                  ),
              ]),
            ),
            const SectionTitle('Weekly trend · last 8 weeks'),
            PaperCard(child: MiniBars(values: [for (final v in overall) v?.toDouble()], labels: [for (var i = 1; i <= 8; i++) 'W$i'], color: AppColors.teal)),
            const SectionTitle('Tasks completed · last 14 days'),
            PaperCard(
              child: MiniBars(
                height: 60,
                max: [1, ...taskDays.map((d) => s.tasksDoneOn(d))].reduce((a, b) => a > b ? a : b).toDouble(),
                values: [for (final d in taskDays) s.tasksDoneOn(d).toDouble()],
                color: AppColors.sky,
              ),
            ),
            const SectionTitle('Mood · last 30 days'),
            PaperCard(
              child: moodDays.isEmpty
                  ? const Text('Write a diary entry with a mood to see your trend.')
                  : Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      CellStrip(size: 16, colors: [
                        for (final d in last30)
                          moods[d] == null ? cs.outlineVariant.withOpacity(0.5) : Color.lerp(const Color(0xFFD65A5A), const Color(0xFF58A55C), moods[d]! / 10)!,
                      ]),
                      const SizedBox(height: Sp.sm),
                      Text('Week average: ${week.avgMood?.toStringAsFixed(1) ?? '–'}  ·  Month average: ${month.avgMood?.toStringAsFixed(1) ?? '–'}'),
                      if (best != null) Text('Best day: ${fmtMonthDay(best)} ${moodEmojis[moods[best]!.round()]}'),
                      if (worst != null) Text('Lowest day: ${fmtMonthDay(worst)} ${moodEmojis[moods[worst]!.round()]}'),
                    ]),
            ),
          ]),
        ),
      ),
    );
  }
}

class _HeatCell extends StatelessWidget {
  const _HeatCell({required this.day, required this.s});
  final DateTime day;
  final AppState s;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final sc = day.isAfter(s.today) ? null : s.statsFor(day).score;
    final color = sc == null ? cs.outlineVariant.withOpacity(0.35) : AppColors.leaf.withOpacity(0.15 + 0.85 * sc / 100);
    return Tooltip(
      message: '${fmtMonthDay(day)}${sc == null ? '' : ' · $sc%'}',
      child: Container(width: 16, height: 16, margin: const EdgeInsets.symmetric(vertical: 2), decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(4))),
    );
  }
}

class _RoutineRow extends StatelessWidget {
  const _RoutineRow({required this.routine});
  final Routine routine;

  @override
  Widget build(BuildContext context) {
    final st = context.watch<AppState>().routineStats(routine.id);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(children: [
        SizedBox(width: 92, child: Text('${routine.emoji} ${routine.name}')),
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(value: (st.percent ?? 0) / 100, minHeight: 10, color: routine.color, backgroundColor: routine.color.withOpacity(0.15)),
          ),
        ),
        const SizedBox(width: Sp.sm),
        SizedBox(width: 38, child: Text(st.percent == null ? '–' : '${st.percent}%', textAlign: TextAlign.right, style: const TextStyle(fontSize: 12))),
        const SizedBox(width: 6),
        GradeBadge(grade: st.percent == null ? null : st.grade, size: 28, animate: false),
        const SizedBox(width: 6),
        Text('🔥${st.current}', style: const TextStyle(fontSize: 12)),
      ]),
    );
  }
}
