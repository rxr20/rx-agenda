import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../app/app_state.dart';
import '../../app/habit_actions.dart';
import '../../app/insights.dart';
import '../../core/date_utils.dart';
import '../../core/responsive.dart';
import '../../core/theme.dart';
import '../../logic/schedule.dart';
import '../../models/routine.dart';
import '../../widgets/paper.dart';
import '../../widgets/small_widgets.dart';
import '../../widgets/stat_tile.dart';
import 'habit_form_screen.dart';

/// Habit calendar + stats. Tapping a calendar day completes/uncompletes it (retroactive edits).
class HabitDetailScreen extends StatefulWidget {
  const HabitDetailScreen({super.key, required this.habitId});
  final String habitId;

  @override
  State<HabitDetailScreen> createState() => _HabitDetailScreenState();
}

class _HabitDetailScreenState extends State<HabitDetailScreen> {
  DateTime? _month;

  Future<void> _delete() async {
    final s = context.read<AppState>();
    final h = s.habits.firstWhere((x) => x.id == widget.habitId);
    final n = s.completionCountFor(h.id);
    final ok = await confirmDialog(context,
        title: 'Delete "${h.name}"?',
        message: 'This permanently deletes the habit and its $n recorded completions. Past grades and streaks will be recalculated without it. Diamonds already awarded are kept. This cannot be undone.');
    if (ok && mounted) {
      s.deleteHabit(h.id);
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    final idx = s.habits.indexWhere((h) => h.id == widget.habitId);
    if (idx < 0) return const Scaffold(body: SizedBox.shrink());
    final h = s.habits[idx];
    final routine = routineById(h.routineId);
    final st = s.habitStats(h);
    final month = _month ?? DateTime(s.today.year, s.today.month, 1);
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: Text('${h.emoji} ${h.name}'), actions: [
        IconButton(onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => HabitFormScreen(habit: h))), icon: const Icon(Icons.edit_outlined)),
        IconButton(onPressed: _delete, icon: const Icon(Icons.delete_outline)),
      ]),
      body: PaperBackground(
        child: ContentWidth(
          child: ListView(padding: const EdgeInsets.all(Sp.lg), children: [
            Wrap(spacing: 8, runSpacing: 4, crossAxisAlignment: WrapCrossAlignment.center, children: [
              TagChip(routine.name, color: routine.color, emoji: routine.emoji),
              StarsRow(h.stars, size: 16),
              Text('${starLabels[h.stars]} · ${scheduleLabel(h)}'),
            ]),
            const SizedBox(height: Sp.md),
            StatWrap(tiles: [
              StatTile(emoji: '🔥', label: 'Current streak', value: '${st.current}', color: AppColors.tomato),
              StatTile(emoji: '🏅', label: 'Best streak', value: '${st.best}', color: AppColors.mustard),
              StatTile(emoji: '📈', label: 'Completion', value: '${st.rate}%', color: routine.color),
              StatTile(emoji: '✔️', label: 'Total done', value: '${st.completed}', color: AppColors.leaf),
              StatTile(emoji: '🗓️', label: 'Scheduled', value: '${st.scheduled}', color: AppColors.sky),
            ]),
            const SizedBox(height: Sp.md),
            PaperCard(
              child: Column(children: [
                MonthNav(month: month, onChanged: (m) => setState(() => _month = m)),
                MonthGrid(
                  month: month,
                  cellBuilder: (ctx, d) {
                    final sched = isScheduledOn(h, d);
                    final done = sched && s.isDone(h, d);
                    final missed = sched && !done && d.isBefore(s.today);
                    return InkWell(
                      borderRadius: BorderRadius.circular(8),
                      onTap: s.canToggle(h, d) ? () => s.toggleCompletion(h, d) : null,
                      child: Container(
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: done ? routine.color : (missed ? cs.outlineVariant.withOpacity(0.5) : null),
                          borderRadius: BorderRadius.circular(8),
                          border: sched && !done && !missed ? Border.all(color: routine.color.withOpacity(0.6)) : null,
                        ),
                        child: Text('${d.day}', style: TextStyle(fontSize: 12, color: done ? Colors.white : cs.onSurface.withOpacity(sched ? 1 : 0.35))),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 6),
                Text('Tap a scheduled day to complete or uncomplete it.', style: TextStyle(fontSize: 12, color: cs.onSurface.withOpacity(0.6))),
              ]),
            ),
            const SectionTitle('Weekly trend'),
            MiniBars(values: [for (final v in st.weekly) v?.toDouble()], labels: [for (var i = 1; i <= st.weekly.length; i++) 'W$i'], color: routine.color),
            const SectionTitle('Monthly trend'),
            MiniBars(values: [for (final v in st.monthly) v?.toDouble()], labels: [for (var i = 1; i <= st.monthly.length; i++) 'M$i'], color: routine.color),
          ]),
        ),
      ),
    );
  }
}
