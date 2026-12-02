import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../app/app_state.dart';
import '../../app/habit_actions.dart';
import '../../app/insights.dart';
import '../../core/theme.dart';
import '../../models/journal_entry.dart';
import '../../models/routine.dart';
import '../../widgets/paper.dart';
import '../book/journal_editor.dart';
import '../book/journal_tile.dart';
import '../habits/habit_form_screen.dart';
import '../habits/habit_tile.dart';
import '../todo/task_editor.dart';
import '../todo/task_row.dart';

/// Habits of the day grouped by routine, with per-routine completion.
class DayHabitsSection extends StatelessWidget {
  const DayHabitsSection({super.key, required this.date});
  final DateTime date;

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    final scheduled = s.habitsScheduledOn(date);
    if (scheduled.isEmpty) {
      return PaperCard(
        child: EmptyState(
          emoji: '🌱',
          title: s.habits.isEmpty ? 'Plant your first habit' : 'No habits scheduled',
          message: s.habits.isEmpty ? 'Habits are simple yes/no items that build your daily grade.' : 'Enjoy the free page.',
          action: s.habits.isEmpty
              ? FilledButton(
                  onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const HabitFormScreen())),
                  child: const Text('Add a habit'))
              : null,
        ),
      );
    }
    final stats = s.statsFor(date);
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      for (final r in routines)
        if (scheduled.any((h) => h.routineId == r.id)) ...[
          Padding(
            padding: const EdgeInsets.only(top: Sp.sm, bottom: Sp.sm),
            child: Row(children: [
              Text('${r.emoji}  ${r.name}', style: displayStyle(context, size: 19, color: r.color)),
              const Spacer(),
              Text('${stats.routines[r.id]?.percent ?? 0}%',
                  style: TextStyle(fontSize: 12, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6))),
            ]),
          ),
          for (final h in scheduled.where((h) => h.routineId == r.id)) HabitTile(habit: h, date: date),
        ],
    ]);
  }
}

class DayTasksSection extends StatelessWidget {
  const DayTasksSection({super.key, required this.date});
  final DateTime date;

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    final tasks = s.tasksForDay(date);
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      SectionTitle('✅ Tasks',
          trailing: TextButton.icon(
              onPressed: () => showTaskEditor(context, dueDate: date),
              icon: const Icon(Icons.add, size: 18),
              label: const Text('Add'))),
      if (tasks.isEmpty)
        Text('No tasks for this day.', style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.55)))
      else
        for (final t in tasks) TaskRow(task: t),
    ]);
  }
}

class DayJournalSection extends StatelessWidget {
  const DayJournalSection({super.key, required this.date});
  final DateTime date;

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    final entries = s.entriesOn(date);
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const SectionTitle('📖 Notebook'),
      for (final e in entries) JournalTile(entry: e, showDate: false),
      Wrap(spacing: 8, children: [
        for (final k in JournalKind.values)
          ActionChip(
            label: Text('${k.emoji} + ${k.label}'),
            onPressed: () => openJournalEditor(context, k, date: date),
          ),
      ]),
    ]);
  }
}
