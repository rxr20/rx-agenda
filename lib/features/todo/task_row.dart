import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../app/app_state.dart';
import '../../app/task_actions.dart';
import '../../core/date_utils.dart';
import '../../core/theme.dart';
import '../../models/task.dart';
import '../../widgets/paper.dart';
import '../../widgets/small_widgets.dart';

class TaskRow extends StatelessWidget {
  const TaskRow({super.key, required this.task, this.trailing, this.onTap, this.compact = false});
  final TaskItem task;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final g = taskGroupById(task.group);
    final cs = Theme.of(context).colorScheme;
    final overdue = !task.completed && task.dueDate != null && task.dueDate!.compareTo(dateKey(DateTime.now())) < 0;
    return PaperCard(
      margin: const EdgeInsets.only(bottom: Sp.sm),
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
      onTap: onTap,
      child: Row(children: [
        Checkbox(
          value: task.completed,
          activeColor: g.color,
          shape: const CircleBorder(),
          onChanged: (_) => context.read<AppState>().toggleTask(task.id),
        ),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(task.title,
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  decoration: task.completed ? TextDecoration.lineThrough : null,
                  color: cs.onSurface.withOpacity(task.completed ? 0.5 : 1),
                )),
            if (!compact)
              Padding(
                padding: const EdgeInsets.only(top: 3),
                child: Wrap(spacing: 6, runSpacing: 4, children: [
                  TagChip(g.name, color: g.color, emoji: g.emoji),
                  if (task.dueDate != null)
                    TagChip('Due ${fmtMonthDay(parseKey(task.dueDate!))}',
                        color: overdue ? AppColors.danger : cs.onSurface.withOpacity(0.6)),
                  if (task.priority > 0) TagChip(priorityLabels[task.priority], color: AppColors.tomato),
                ]),
              ),
          ]),
        ),
        if (trailing != null) trailing!,
      ]),
    );
  }
}
