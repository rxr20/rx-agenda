import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../app/app_state.dart';
import '../../app/habit_actions.dart';
import '../../app/insights.dart';
import '../../core/theme.dart';
import '../../logic/schedule.dart';
import '../../models/habit.dart';
import '../../models/routine.dart';
import '../../widgets/paper.dart';
import '../../widgets/small_widgets.dart';
import 'habit_detail_screen.dart';
import 'habit_form_screen.dart';
import 'routine_sheet.dart';

class HabitsTab extends StatelessWidget {
  const HabitsTab({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'fab_habits',
        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const HabitFormScreen())),
        icon: const Icon(Icons.add),
        label: const Text('Habit'),
      ),
      body: s.habits.isEmpty
          ? const EmptyState(emoji: '🌱', title: 'No habits yet', message: 'Add a habit, pick a routine and give it 1-5 stars.')
          : ListView(padding: const EdgeInsets.fromLTRB(Sp.lg, Sp.sm, Sp.lg, 96), children: [
              SizedBox(
                height: 92,
                child: ListView(scrollDirection: Axis.horizontal, children: [
                  for (final r in routines) _RoutineChip(routine: r),
                ]),
              ),
              for (final r in routines)
                if (s.habits.any((h) => h.routineId == r.id)) ...[
                  Padding(
                    padding: const EdgeInsets.only(top: Sp.lg, bottom: Sp.sm),
                    child: Text('${r.emoji}  ${r.name}', style: displayStyle(context, size: 19, color: r.color)),
                  ),
                  for (final h in s.habits.where((h) => h.routineId == r.id)) _HabitRow(habit: h),
                ],
            ]),
    );
  }
}

class _RoutineChip extends StatelessWidget {
  const _RoutineChip({required this.routine});
  final Routine routine;

  @override
  Widget build(BuildContext context) {
    final st = context.watch<AppState>().routineStats(routine.id);
    return SizedBox(
      width: 120,
      child: PaperCard(
        margin: const EdgeInsets.only(right: Sp.sm),
        padding: const EdgeInsets.all(Sp.md),
        borderColor: routine.color.withOpacity(0.5),
        onTap: () => showRoutineSheet(context, routine),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('${routine.emoji} ${routine.name}', style: TextStyle(fontWeight: FontWeight.w700, color: routine.color, fontSize: 13)),
          const Spacer(),
          Text(st.percent == null ? '–' : '${st.percent}%', style: displayStyle(context, size: 20)),
          Text('🔥 ${st.current}', style: const TextStyle(fontSize: 11)),
        ]),
      ),
    );
  }
}

class _HabitRow extends StatelessWidget {
  const _HabitRow({required this.habit});
  final Habit habit;

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    final cs = Theme.of(context).colorScheme;
    final routine = routineById(habit.routineId);
    final hist = s.recentHistory(habit, 14);
    final stats = s.habitStats(habit);
    return PaperCard(
      margin: const EdgeInsets.only(bottom: Sp.sm),
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => HabitDetailScreen(habitId: habit.id))),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Text(habit.emoji, style: const TextStyle(fontSize: 24)),
          const SizedBox(width: Sp.md),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(habit.name, style: const TextStyle(fontWeight: FontWeight.w700)),
              Text(scheduleLabel(habit), style: TextStyle(fontSize: 12, color: cs.onSurface.withOpacity(0.6))),
            ]),
          ),
          StarsRow(habit.stars),
        ]),
        const SizedBox(height: Sp.sm),
        Row(children: [
          Expanded(
            child: CellStrip(colors: [
              for (final h in hist) h.$2 ? routine.color : cs.outlineVariant.withOpacity(0.7),
            ]),
          ),
          TagChip('🔥 ${stats.current}', color: AppColors.tomato),
        ]),
      ]),
    );
  }
}
