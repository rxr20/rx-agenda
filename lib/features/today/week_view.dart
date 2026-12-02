import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../app/app_state.dart';
import '../../app/insights.dart';
import '../../core/date_utils.dart';
import '../../core/theme.dart';
import '../../models/journal_entry.dart';
import '../../widgets/grade_badge.dart';
import '../../widgets/paper.dart';
import '../../widgets/small_widgets.dart';
import '../../widgets/stat_tile.dart';
import '../stats/range_summary.dart';
import 'day_screen.dart';

class WeekView extends StatelessWidget {
  const WeekView({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    final monday = mondayOf(s.today);
    final sum = RangeSummary.of(s, monday, addDays(monday, 6));
    final days = daysBetween(monday, addDays(monday, 6));
    final cs = Theme.of(context).colorScheme;
    final streak = s.dayStreak();

    return ListView(padding: const EdgeInsets.fromLTRB(Sp.lg, Sp.sm, Sp.lg, Sp.xxl), children: [
      PaperCard(
        child: Row(children: [
          GradeBadge(grade: sum.grade, size: 76),
          const SizedBox(width: Sp.lg),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('This week', style: displayStyle(context, size: 24)),
              Text('${fmtMonthDay(monday)} – ${fmtMonthDay(addDays(monday, 6))}', style: TextStyle(color: cs.onSurface.withOpacity(0.6))),
              if (sum.avgScore != null) Text('Average ${sum.avgScore}%', style: const TextStyle(fontSize: 12)),
            ]),
          ),
        ]),
      ),
      PaperCard(
        child: Column(children: [
          Row(children: [
            for (final d in days)
              Expanded(
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => DayScreen(date: d))),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Column(children: [
                      Text(weekdayInitial[d.weekday - 1],
                          style: TextStyle(fontSize: 11, color: cs.onSurface.withOpacity(0.6), fontWeight: sameDay(d, s.today) ? FontWeight.w900 : null)),
                      const SizedBox(height: 4),
                      d.isAfter(s.today)
                          ? const SizedBox(height: 34, child: Center(child: Text('·')))
                          : GradeBadge(grade: s.statsFor(d).grade, size: 34, animate: false),
                      const SizedBox(height: 2),
                      Text('${d.day}', style: const TextStyle(fontSize: 11)),
                    ]),
                  ),
                ),
              ),
          ]),
          const SizedBox(height: Sp.md),
          MiniBars(
            height: 56,
            values: [for (final d in days) d.isAfter(s.today) ? null : s.statsFor(d).score?.toDouble()],
            colors: [for (final d in days) gradeColor(s.statsFor(d).grade)],
          ),
        ]),
      ),
      StatWrap(tiles: [
        StatTile(emoji: '✔️', label: 'Habits done', value: '${sum.habitsDone}/${sum.habitsScheduled}', color: AppColors.leaf),
        StatTile(emoji: '✅', label: 'Tasks done', value: '${sum.tasksDone}', color: AppColors.sky),
        StatTile(emoji: '🙂', label: 'Avg mood', value: sum.avgMood == null ? '–' : sum.avgMood!.toStringAsFixed(1), color: AppColors.pink),
        StatTile(emoji: '🔥', label: 'Day streak', value: '${streak.current}', color: AppColors.tomato),
        StatTile(emoji: '💎', label: 'Earned', value: '+${sum.diamonds}', color: AppColors.teal),
        StatTile(emoji: JournalKind.note.emoji, label: 'Notes', value: '${sum.notes}', color: AppColors.mustard),
        StatTile(emoji: JournalKind.dream.emoji, label: 'Dreams', value: '${sum.dreams}', color: AppColors.plum),
        StatTile(emoji: JournalKind.diary.emoji, label: 'Diary', value: '${sum.diary}', color: AppColors.pink),
      ]),
    ]);
  }
}
