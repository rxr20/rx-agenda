import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../app/app_state.dart';
import '../../app/task_actions.dart';
import '../../core/theme.dart';
import '../../models/task.dart';
import '../../widgets/paper.dart';
import '../../widgets/small_widgets.dart';
import 'task_editor.dart';
import 'task_row.dart';

class TodoTab extends StatefulWidget {
  const TodoTab({super.key});

  @override
  State<TodoTab> createState() => _TodoTabState();
}

class _TodoTabState extends State<TodoTab> {
  TaskSort _sort = TaskSort.manual;
  String? _group;

  Future<void> _purge(AppState s) async {
    final n = s.tasks.where((t) => t.completed).length;
    if (n == 0) return showSnack(context, 'No completed tasks to purge.');
    final ok = await confirmDialog(context,
        title: 'Purge $n done tasks?',
        message: 'Completed tasks will be removed from the list. Your "tasks completed" total stays unchanged.',
        confirmLabel: 'Purge');
    if (ok && mounted) s.purgeDone();
  }

  Future<void> _delete(AppState s, TaskItem t) async {
    final ok = await confirmDialog(context, title: 'Delete task?', message: '"${t.title}" will be removed.');
    if (ok) s.deleteTask(t.id);
  }

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    final active = s.sortedTasks(_sort, group: _group);
    final done = s.sortedTasks(TaskSort.manual, group: _group, completed: true)..sort((a, b) => (b.completedAt ?? b.createdAt).compareTo(a.completedAt ?? a.createdAt));
    final manual = _sort == TaskSort.manual;

    Widget menu(TaskItem t) => PopupMenuButton<String>(
          onSelected: (v) => v == 'edit' ? showTaskEditor(context, task: t) : _delete(s, t),
          itemBuilder: (_) => const [PopupMenuItem(value: 'edit', child: Text('Edit')), PopupMenuItem(value: 'delete', child: Text('Delete'))],
        );

    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: FloatingActionButton(heroTag: 'fab_todo', onPressed: () => showTaskEditor(context), child: const Icon(Icons.add)),
      body: CustomScrollView(slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(Sp.lg, Sp.sm, Sp.lg, 0),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Expanded(child: Text('✓ ${s.settings.completedTasks} tasks completed', style: displayStyle(context, size: 18))),
                PopupMenuButton<TaskSort>(
                  tooltip: 'Sort',
                  icon: const Icon(Icons.sort),
                  onSelected: (v) => setState(() => _sort = v),
                  itemBuilder: (_) => [for (final o in TaskSort.values) CheckedPopupMenuItem(value: o, checked: o == _sort, child: Text(o.label))],
                ),
                TextButton(onPressed: () => _purge(s), child: const Text('Purge Done')),
              ]),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(children: [
                  Padding(padding: const EdgeInsets.only(right: 6), child: ChoiceChip(label: const Text('All'), selected: _group == null, onSelected: (_) => setState(() => _group = null))),
                  for (final g in taskGroups)
                    Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: ChoiceChip(label: Text('${g.emoji} ${g.name}'), selected: _group == g.id, onSelected: (v) => setState(() => _group = v ? g.id : null)),
                    ),
                ]),
              ),
              const SizedBox(height: Sp.sm),
              if (manual && active.length > 1) Text('Drag the handle to reorder.', style: TextStyle(fontSize: 12, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.55))),
              const SizedBox(height: Sp.sm),
            ]),
          ),
        ),
        if (active.isEmpty && done.isEmpty)
          const SliverFillRemaining(hasScrollBody: false, child: EmptyState(emoji: '📝', title: 'Nothing to do', message: 'Tap + to add a task. Give it a date to see it in that day\'s agenda.')),
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: Sp.lg),
          sliver: SliverReorderableList(
            itemCount: active.length,
            onReorder: (a, b) {
              if (manual) s.reorderTasks(active, a, b);
            },
            itemBuilder: (ctx, i) {
              final t = active[i];
              return KeyedSubtree(
                key: ValueKey(t.id),
                child: TaskRow(
                  task: t,
                  onTap: () => showTaskEditor(context, task: t),
                  trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                    if (manual) ReorderableDragStartListener(index: i, child: const Padding(padding: EdgeInsets.all(8), child: Icon(Icons.drag_handle))),
                    menu(t),
                  ]),
                ),
              );
            },
          ),
        ),
        if (done.isNotEmpty)
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(Sp.lg, Sp.md, Sp.lg, 96),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                Text('Done', style: displayStyle(context, size: 16)),
                const SizedBox(height: Sp.sm),
                for (final t in done) TaskRow(task: t, trailing: menu(t)),
              ]),
            ),
          )
        else
          const SliverToBoxAdapter(child: SizedBox(height: 96)),
      ]),
    );
  }
}
