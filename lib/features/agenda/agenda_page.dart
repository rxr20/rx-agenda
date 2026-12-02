import 'package:flutter/material.dart';
import '../../shared/group_scaffold.dart';
import '../habits/habits_tab.dart';
import '../todo/todo_tab.dart';
import 'calendar_tab.dart';

class AgendaPage extends StatelessWidget {
  const AgendaPage({super.key});

  @override
  Widget build(BuildContext context) => GroupScaffold(
        title: 'Agenda 🗓️',
        tabs: [
          GroupTab('Calendar', (_) => const CalendarTab()),
          GroupTab('Habits', (_) => const HabitsTab()),
          GroupTab('To-Do', (_) => const TodoTab()),
        ],
      );
}
