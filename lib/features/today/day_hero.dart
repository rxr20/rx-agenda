import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../app/app_state.dart';
import '../../app/day_close_actions.dart';
import '../../app/insights.dart';
import '../../core/date_utils.dart';
import '../../core/theme.dart';
import '../../data/grades.dart';
import '../../widgets/grade_badge.dart';
import '../../widgets/paper.dart';
import '../../widgets/small_widgets.dart';
import 'day_close_flow.dart';

/// Grade is the hero; percentage stays small and secondary.
class DayHero extends StatelessWidget {
  const DayHero({super.key, required this.date});
  final DateTime date;

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    final stats = s.statsFor(date);
    final key = dateKey(date);
    final record = s.dayRecords[key];
    final isToday = sameDay(date, s.today);
    final cs = Theme.of(context).colorScheme;
    final streak = s.dayStreak(date.isAfter(s.today) ? s.today : date).current;

    String message;
    if (stats.scheduled == 0) {
      message = 'Nothing scheduled — a free page.';
    } else if (record != null) {
      message = encouragement(stats.grade);
    } else if (stats.completed == 0) {
      message = 'A fresh page. Start with one small thing.';
    } else if (stats.isPerfect) {
      message = 'Perfect page! ✨';
    } else {
      message = 'Keep going — every checkmark counts.';
    }

    String status;
    if (record != null) {
      status = '✅ Closed · 💎 +${record.diamonds}';
    } else if (isToday) {
      status = '🌙 Closes after 03:00 tomorrow';
    } else if (s.canClose(date)) {
      status = '📕 Ready to close';
    } else if (date.isBefore(s.today)) {
      status = '⏳ Can be closed after 03:00';
    } else {
      status = '📅 Upcoming';
    }

    return Column(children: [
      PaperCard(
        child: Row(children: [
          GradeBadge(grade: stats.grade, size: 96),
          const SizedBox(width: Sp.lg),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(isToday ? 'Today' : fmtLong(date), style: displayStyle(context, size: 24)),
              if (isToday) Text(fmtLong(date), style: TextStyle(color: cs.onSurface.withOpacity(0.6))),
              const SizedBox(height: Sp.sm),
              if (stats.scheduled > 0) ...[
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(value: (stats.score ?? 0) / 100, minHeight: 8),
                ),
                const SizedBox(height: 4),
                Text('${stats.completed}/${stats.scheduled} habits · ${stats.score}%',
                    style: TextStyle(fontSize: 12, color: cs.onSurface.withOpacity(0.65))),
              ],
              const SizedBox(height: 4),
              Text(message),
              const SizedBox(height: Sp.sm),
              Wrap(spacing: 6, runSpacing: 4, children: [
                if (streak > 0) TagChip('🔥 $streak day streak', color: AppColors.tomato),
                TagChip(status, color: cs.onSurface.withOpacity(0.7)),
              ]),
            ]),
          ),
        ]),
      ),
      if (record == null && s.canClose(date))
        PaperCard(
          color: AppColors.mustard.withOpacity(0.15),
          child: Row(children: [
            const Expanded(child: Text('This day is ready to be closed. Review it, then close it to earn your Diamonds.')),
            const SizedBox(width: Sp.md),
            FilledButton(onPressed: () => closeSingleDay(context, date), child: const Text('Close day')),
          ]),
        ),
    ]);
  }
}
