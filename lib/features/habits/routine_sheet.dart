import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../app/app_state.dart';
import '../../app/insights.dart';
import '../../core/theme.dart';
import '../../models/routine.dart';
import '../../widgets/grade_badge.dart';
import '../../widgets/small_widgets.dart';
import '../../widgets/stat_tile.dart';
import '../../widgets/paper.dart';

Future<void> showRoutineSheet(BuildContext context, Routine routine) => showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _RoutineSheet(routine: routine),
    );

class _RoutineSheet extends StatelessWidget {
  const _RoutineSheet({required this.routine});
  final Routine routine;

  @override
  Widget build(BuildContext context) {
    final st = context.watch<AppState>().routineStats(routine.id);
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(Sp.xl, 0, Sp.xl, Sp.xl),
      child: RoutineStatsBody(routine: routine, stats: st),
    );
  }
}

/// Routine stats: streaks, completion %, counts, grade, weekly/monthly trend.
class RoutineStatsBody extends StatelessWidget {
  const RoutineStatsBody({super.key, required this.routine, required this.stats});
  final Routine routine;
  final RoutineStats stats;

  @override
  Widget build(BuildContext context) {
    final grade = stats.percent == null ? null : stats.grade;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        GradeBadge(grade: grade, size: 64),
        const SizedBox(width: Sp.lg),
        Expanded(child: Text('${routine.emoji} ${routine.name}', style: displayStyle(context, size: 26, color: routine.color))),
      ]),
      const SizedBox(height: Sp.lg),
      StatWrap(tiles: [
        StatTile(emoji: '📈', label: 'Completion', value: stats.percent == null ? '–' : '${stats.percent}%', color: routine.color),
        StatTile(emoji: '🔥', label: 'Current streak', value: '${stats.current}', color: AppColors.tomato),
        StatTile(emoji: '🏅', label: 'Best streak', value: '${stats.best}', color: AppColors.mustard),
        StatTile(emoji: '✔️', label: 'Done / scheduled', value: '${stats.completed}/${stats.scheduled}', color: AppColors.leaf),
        StatTile(emoji: '🌱', label: 'Habits', value: '${stats.habitCount}', color: AppColors.teal),
      ]),
      const SectionTitle('Weekly trend'),
      MiniBars(values: [for (final v in stats.weekly) v?.toDouble()], labels: [for (var i = 0; i < stats.weekly.length; i++) 'W${i + 1}'], color: routine.color),
      const SectionTitle('Monthly trend'),
      MiniBars(values: [for (final v in stats.monthly) v?.toDouble()], labels: [for (var i = 0; i < stats.monthly.length; i++) 'M${i + 1}'], color: routine.color),
    ]);
  }
}
