import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../app/app_state.dart';
import '../../app/habit_actions.dart';
import '../../logic/schedule.dart';
import '../../models/habit.dart';
import '../../models/routine.dart';
import '../../widgets/paper.dart';
import '../../core/theme.dart';
import '../../widgets/small_widgets.dart';
import 'habit_detail_screen.dart';

/// Checkable habit row for a given day. Tap = complete/uncomplete, long-press/chevron = details.
class HabitTile extends StatelessWidget {
  const HabitTile({super.key, required this.habit, required this.date});
  final Habit habit;
  final DateTime date;

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    final done = s.isDone(habit, date);
    final enabled = s.canToggle(habit, date);
    final color = routineById(habit.routineId).color;
    void open() => Navigator.push(context, MaterialPageRoute(builder: (_) => HabitDetailScreen(habitId: habit.id)));

    return PaperCard(
      margin: const EdgeInsets.only(bottom: Sp.sm),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      onTap: enabled
          ? () {
              HapticFeedback.lightImpact();
              s.toggleCompletion(habit, date);
            }
          : null,
      onLongPress: open,
      child: Row(children: [
        AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          width: 28,
          height: 28,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: done ? color : Colors.transparent,
            border: Border.all(color: color, width: 2),
          ),
          child: AnimatedScale(
            scale: done ? 1 : 0,
            duration: const Duration(milliseconds: 180),
            curve: Curves.easeOutBack,
            child: const Icon(Icons.check, size: 18, color: Colors.white),
          ),
        ),
        const SizedBox(width: 12),
        Text(habit.emoji, style: const TextStyle(fontSize: 22)),
        const SizedBox(width: 10),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(habit.name,
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  decoration: done ? TextDecoration.lineThrough : null,
                  color: Theme.of(context).colorScheme.onSurface.withOpacity(done ? 0.55 : 1),
                )),
            Row(children: [
              StarsRow(habit.stars, size: 12),
              const SizedBox(width: 6),
              Text(starLabels[habit.stars], style: const TextStyle(fontSize: 11)),
            ]),
          ]),
        ),
        IconButton(visualDensity: VisualDensity.compact, onPressed: open, icon: const Icon(Icons.chevron_right)),
      ]),
    );
  }
}
