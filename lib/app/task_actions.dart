import '../core/date_utils.dart';
import '../core/ids.dart';
import '../models/task.dart';
import 'app_state.dart';

enum TaskSort { manual, priority, dueDate, created, group }

extension TaskSortX on TaskSort {
  String get label => const {
        TaskSort.manual: 'Manual',
        TaskSort.priority: 'Priority',
        TaskSort.dueDate: 'Due date',
        TaskSort.created: 'Created',
        TaskSort.group: 'Group',
      }[this]!;
}

extension TaskActions on AppState {
  void addTask({required String title, required String group, String? dueDate, int priority = 0}) {
    final minOrder = tasks.isEmpty ? 0 : tasks.map((t) => t.order).reduce((a, b) => a < b ? a : b);
    final t = TaskItem(
      id: newId(),
      title: title.trim(),
      group: group,
      completed: false,
      createdAt: DateTime.now(),
      dueDate: dueDate,
      priority: priority,
      order: minOrder - 1, // new tasks appear at the top
    );
    tasks = [t, ...tasks];
    saveDoc('tasks', t.id, t.toJson());
    changed();
  }

  void updateTask(TaskItem t) {
    tasks = [for (final x in tasks) x.id == t.id ? t : x];
    saveDoc('tasks', t.id, t.toJson());
    changed();
  }

  void deleteTask(String id) {
    tasks = tasks.where((t) => t.id != id).toList();
    removeDoc('tasks', id);
    changed();
  }

  void toggleTask(String id) {
    final t = tasks.firstWhere((x) => x.id == id);
    final now = DateTime.now();
    var completedTotal = settings.completedTasks;
    var onTime = settings.tasksOnTime;
    final due = t.dueDate;
    TaskItem next;
    if (!t.completed) {
      next = t.copyWith(completed: true, completedAt: now);
      completedTotal++;
      if (due != null && dateKey(now).compareTo(due) <= 0) onTime++;
    } else {
      next = t.copyWith(completed: false, clearCompletedAt: true);
      if (completedTotal > 0) completedTotal--;
      if (due != null && t.completedAt != null && dateKey(t.completedAt!).compareTo(due) <= 0 && onTime > 0) onTime--;
    }
    saveSettings(settings.copyWith(completedTasks: completedTotal, tasksOnTime: onTime));
    updateTask(next);
  }

  /// Removes completed tasks. The historical completed counter is NOT reduced.
  int purgeDone() {
    final done = tasks.where((t) => t.completed).map((t) => t.id).toList();
    tasks = tasks.where((t) => !t.completed).toList();
    removeDocs('tasks', done);
    changed();
    return done.length;
  }

  /// Reorders within the currently visible active list (Manual sort).
  void reorderTasks(List<TaskItem> visible, int oldIndex, int newIndex) {
    if (newIndex > oldIndex) newIndex -= 1;
    final moved = [...visible];
    final item = moved.removeAt(oldIndex);
    moved.insert(newIndex, item);
    final slots = visible.map((t) => t.order).toList()..sort();
    final updated = <String, TaskItem>{};
    for (var i = 0; i < moved.length; i++) {
      if (moved[i].order != slots[i]) {
        final t = moved[i].copyWith(order: slots[i]);
        updated[t.id] = t;
        saveDoc('tasks', t.id, t.toJson());
      }
    }
    tasks = [for (final t in tasks) updated[t.id] ?? t];
    changed();
  }

  List<TaskItem> sortedTasks(TaskSort sort, {String? group, bool completed = false}) {
    final list = tasks.where((t) => t.completed == completed && (group == null || t.group == group)).toList();
    int byOrder(TaskItem a, TaskItem b) => a.order.compareTo(b.order);
    switch (sort) {
      case TaskSort.manual:
        list.sort(byOrder);
      case TaskSort.priority:
        list.sort((a, b) => b.priority != a.priority ? b.priority.compareTo(a.priority) : byOrder(a, b));
      case TaskSort.dueDate:
        list.sort((a, b) {
          if (a.dueDate == null && b.dueDate == null) return byOrder(a, b);
          if (a.dueDate == null) return 1;
          if (b.dueDate == null) return -1;
          return a.dueDate!.compareTo(b.dueDate!);
        });
      case TaskSort.created:
        list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      case TaskSort.group:
        int gi(TaskItem t) => taskGroups.indexWhere((g) => g.id == t.group);
        list.sort((a, b) => gi(a) != gi(b) ? gi(a).compareTo(gi(b)) : byOrder(a, b));
    }
    return list;
  }
}
