import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../app/app_state.dart';
import '../../app/task_actions.dart';
import '../../core/date_utils.dart';
import '../../core/theme.dart';
import '../../models/task.dart';

/// Bottom sheet to add or edit a task. [dueDate] presets the date for new tasks.
Future<void> showTaskEditor(BuildContext context, {TaskItem? task, DateTime? dueDate}) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: _TaskEditor(task: task, presetDue: dueDate),
    ),
  );
}

class _TaskEditor extends StatefulWidget {
  const _TaskEditor({this.task, this.presetDue});
  final TaskItem? task;
  final DateTime? presetDue;

  @override
  State<_TaskEditor> createState() => _TaskEditorState();
}

class _TaskEditorState extends State<_TaskEditor> {
  late final TextEditingController _title = TextEditingController(text: widget.task?.title ?? '');
  late String _group = widget.task?.group ?? 'other';
  late int _priority = widget.task?.priority ?? 0;
  late DateTime? _due = widget.task?.dueDate != null ? parseKey(widget.task!.dueDate!) : widget.presetDue;

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final d = await showDatePicker(
      context: context,
      initialDate: _due ?? now,
      firstDate: DateTime(now.year - 2),
      lastDate: DateTime(now.year + 5),
    );
    if (d != null) setState(() => _due = d);
  }

  void _save() {
    final title = _title.text.trim();
    if (title.isEmpty) return;
    final s = context.read<AppState>();
    final due = _due == null ? null : dateKey(_due!);
    if (widget.task == null) {
      s.addTask(title: title, group: _group, dueDate: due, priority: _priority);
    } else {
      s.updateTask(widget.task!.copyWith(
        title: title,
        group: _group,
        priority: _priority,
        dueDate: due,
        clearDueDate: due == null,
      ));
    }
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(Sp.xl, 0, Sp.xl, Sp.xl),
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(widget.task == null ? 'New task' : 'Edit task', style: displayStyle(context, size: 22)),
        const SizedBox(height: Sp.md),
        TextField(
          controller: _title,
          autofocus: true,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(labelText: 'What needs doing?'),
          onSubmitted: (_) => _save(),
        ),
        const SizedBox(height: Sp.md),
        Wrap(spacing: 8, children: [
          for (final g in taskGroups)
            ChoiceChip(
              label: Text('${g.emoji} ${g.name}'),
              selected: _group == g.id,
              onSelected: (_) => setState(() => _group = g.id),
            ),
        ]),
        const SizedBox(height: Sp.md),
        SegmentedButton<int>(
          segments: [for (var i = 0; i < priorityLabels.length; i++) ButtonSegment(value: i, label: Text(priorityLabels[i]))],
          selected: {_priority},
          onSelectionChanged: (v) => setState(() => _priority = v.first),
        ),
        const SizedBox(height: Sp.md),
        Row(children: [
          OutlinedButton.icon(
            onPressed: _pickDate,
            icon: const Icon(Icons.event),
            label: Text(_due == null ? 'Assign date' : fmtLong(_due!)),
          ),
          if (_due != null) IconButton(onPressed: () => setState(() => _due = null), icon: const Icon(Icons.close)),
        ]),
        const SizedBox(height: Sp.lg),
        Align(alignment: Alignment.centerRight, child: FilledButton(onPressed: _save, child: const Text('Save'))),
      ]),
    );
  }
}
