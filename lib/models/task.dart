import 'package:flutter/material.dart';

class TaskGroup {
  const TaskGroup(this.id, this.name, this.emoji, this.color);
  final String id;
  final String name;
  final String emoji;
  final Color color;
}

const taskGroups = [
  TaskGroup('important', 'Important', '🔴', Color(0xFFD65A5A)),
  TaskGroup('work', 'Work', '🟠', Color(0xFFF4A259)),
  TaskGroup('personal', 'Personal', '🔵', Color(0xFF4F9DDE)),
  TaskGroup('routine', 'Routine', '🟢', Color(0xFF58A55C)),
  TaskGroup('other', 'Other', '🟣', Color(0xFF8E6BBF)),
];

TaskGroup taskGroupById(String id) => taskGroups.firstWhere((g) => g.id == id, orElse: () => taskGroups.last);

const priorityLabels = ['None', 'Medium', 'High'];

class TaskItem {
  const TaskItem({
    required this.id,
    required this.title,
    required this.group,
    required this.completed,
    required this.createdAt,
    this.completedAt,
    this.dueDate,
    this.priority = 0,
    this.order = 0,
  });

  final String id;
  final String title;
  final String group;
  final bool completed;
  final DateTime createdAt;
  final DateTime? completedAt;
  final String? dueDate; // yyyy-MM-dd
  final int priority; // 0 none, 1 medium, 2 high
  final int order; // manual order, lower = higher in list

  TaskItem copyWith({
    String? title,
    String? group,
    bool? completed,
    DateTime? completedAt,
    bool clearCompletedAt = false,
    String? dueDate,
    bool clearDueDate = false,
    int? priority,
    int? order,
  }) =>
      TaskItem(
        id: id,
        title: title ?? this.title,
        group: group ?? this.group,
        completed: completed ?? this.completed,
        createdAt: createdAt,
        completedAt: clearCompletedAt ? null : (completedAt ?? this.completedAt),
        dueDate: clearDueDate ? null : (dueDate ?? this.dueDate),
        priority: priority ?? this.priority,
        order: order ?? this.order,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'group': group,
        'completed': completed,
        'createdAt': createdAt.toIso8601String(),
        'completedAt': completedAt?.toIso8601String(),
        'dueDate': dueDate,
        'priority': priority,
        'order': order,
      };

  factory TaskItem.fromJson(Map<String, dynamic> j) => TaskItem(
        id: j['id'] as String,
        title: j['title'] as String,
        group: j['group'] as String,
        completed: j['completed'] as bool,
        createdAt: DateTime.parse(j['createdAt'] as String),
        completedAt: j['completedAt'] == null ? null : DateTime.parse(j['completedAt'] as String),
        dueDate: j['dueDate'] as String?,
        priority: (j['priority'] as int?) ?? 0,
        order: (j['order'] as int?) ?? 0,
      );
}
