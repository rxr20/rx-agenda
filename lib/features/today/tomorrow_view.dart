import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../app/app_state.dart';
import '../../app/habit_actions.dart';
import '../../app/insights.dart';
import '../../core/date_utils.dart';
import '../../core/theme.dart';
import '../../logic/schedule.dart';
import '../../models/routine.dart';
import '../../widgets/paper.dart';
import '../../widgets/small_widgets.dart';
import '../book/journal_tile.dart';
import '../todo/task_editor.dart';
import '../todo/task_row.dart';

/// Read-only preview of tomorrow.
class TomorrowView extends StatelessWidget {
  const TomorrowView({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    final date = addDays(s.today, 1);
    final habits = s.habitsScheduledOn(date);
    final tasks = s.tasks.where((t) => !t.completed && t.dueDate == dateKey(date)).toList();
    final entries = s.entriesOn(date);
    final cs = Theme.of(context).colorScheme;

    return ListView(padding: const EdgeInsets.fromLTRB(Sp.lg, Sp.sm, Sp.lg, Sp.xxl), children: [
      PaperCard(
        child: Row(children: [
          const Text('🌤️', style: TextStyle(fontSize: 40)),
          const SizedBox(width: Sp.md),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Tomorrow', style: displayStyle(context, size: 24)),
              Text(fmtLong(date), style: TextStyle(color: cs.onSurface.withOpacity(0.6))),
              Text('${habits.length} habits · ${tasks.length} tasks planned'),
            ]),
          ),
        ]),
      ),
      const SectionTitle('Habits'),
      if (habits.isEmpty)
        Text('No habits scheduled.', style: TextStyle(color: cs.onSurface.withOpacity(0.55)))
      else
        for (final h in habits)
          PaperCard(
            margin: const EdgeInsets.only(bottom: Sp.sm),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            child: Row(children: [
              Text(h.emoji, style: const TextStyle(fontSize: 22)),
              const SizedBox(width: Sp.md),
              Expanded(child: Text(h.name, style: const TextStyle(fontWeight: FontWeight.w600))),
              StarsRow(h.stars, size: 12),
              const SizedBox(width: 8),
              TagChip(routineById(h.routineId).name, color: routineById(h.routineId).color, emoji: routineById(h.routineId).emoji),
            ]),
          ),
      SectionTitle('✅ Tasks',
          trailing: TextButton.icon(
              onPressed: () => showTaskEditor(context, dueDate: date), icon: const Icon(Icons.add, size: 18), label: const Text('Add'))),
      if (tasks.isEmpty)
        Text('No tasks planned.', style: TextStyle(color: cs.onSurface.withOpacity(0.55)))
      else
        for (final t in tasks) TaskRow(task: t),
      if (entries.isNotEmpty) ...[
        const SectionTitle('📖 Scheduled pages'),
        for (final e in entries) JournalTile(entry: e, showDate: false),
      ],
    ]);
  }
}
