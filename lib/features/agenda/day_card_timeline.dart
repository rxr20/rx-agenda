import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../app/app_state.dart';
import '../../app/insights.dart';
import '../../core/date_utils.dart';
import '../../core/theme.dart';
import '../../models/journal_entry.dart';
import '../../models/routine.dart';
import '../../widgets/grade_badge.dart';
import '../../widgets/paper.dart';
import '../today/day_screen.dart';

/// Scrollable personal history: one agenda-page card per day, newest first.
class DayCardTimeline extends StatelessWidget {
  const DayCardTimeline({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    final all = daysBetween(s.trackingStart, s.today).reversed.where((d) {
      return s.statsFor(d).scheduled > 0 || s.entriesOn(d).isNotEmpty || s.tasksForDay(d).isNotEmpty;
    }).toList();
    if (all.isEmpty) {
      return const EmptyState(emoji: '📒', title: 'Your pages will appear here', message: 'Complete habits or write something to start your history.');
    }
    return ListView.builder(
      padding: const EdgeInsets.all(Sp.lg),
      itemCount: all.length,
      itemBuilder: (ctx, i) => DayCard(date: all[i], tilt: i.isEven ? -0.004 : 0.004),
    );
  }
}

class DayCard extends StatelessWidget {
  const DayCard({super.key, required this.date, this.tilt = 0});
  final DateTime date;
  final double tilt;

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    final stats = s.statsFor(date);
    final record = s.dayRecords[dateKey(date)];
    final cs = Theme.of(context).colorScheme;
    final notes = s.entriesOn(date, JournalKind.note).length;
    final dreams = s.entriesOn(date, JournalKind.dream).length;
    final diary = s.entriesOn(date, JournalKind.diary).length;
    final tasks = s.tasksDoneOn(date);
    final mood = s.moodOn(date);

    Widget line(String t) => Padding(padding: const EdgeInsets.symmetric(vertical: 1), child: Text(t, style: const TextStyle(fontSize: 14)));

    return PaperCard(
      tilt: tilt,
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => DayScreen(date: date))),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Text('${monthShort[date.month - 1].toUpperCase()} ${date.day}', style: displayStyle(context, size: 22, color: AppColors.tomato)),
          const SizedBox(width: Sp.sm),
          Text(weekdayNames[date.weekday - 1], style: TextStyle(color: cs.onSurface.withOpacity(0.55))),
          const Spacer(),
          if (mood != null) Text(moodEmojis[mood.round().clamp(0, 10)], style: const TextStyle(fontSize: 20)),
        ]),
        Center(child: Padding(padding: const EdgeInsets.symmetric(vertical: Sp.md), child: GradeBadge(grade: stats.grade, size: 84, animate: false))),
        for (final r in routines)
          if (stats.routines[r.id] != null)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: Row(children: [
                Expanded(child: Text('${r.emoji} ${r.name}')),
                Text('${stats.routines[r.id]!.percent}%', style: TextStyle(fontSize: 12, color: cs.onSurface.withOpacity(0.6))),
              ]),
            ),
        const SizedBox(height: Sp.sm),
        if (stats.scheduled > 0) line('✓ ${stats.completed} habits'),
        if (tasks > 0) line('✓ $tasks tasks'),
        if (notes > 0) line('📝 $notes ${notes == 1 ? 'note' : 'notes'}'),
        if (dreams > 0) line('🌙 $dreams ${dreams == 1 ? 'dream' : 'dreams'}'),
        if (diary > 0) line('📔 $diary diary'),
        if (record != null)
          Padding(
            padding: const EdgeInsets.only(top: Sp.sm),
            child: Align(alignment: Alignment.centerRight, child: Text('💎 +${record.diamonds}', style: displayStyle(context, size: 18, color: AppColors.teal))),
          ),
      ]),
    );
  }
}
