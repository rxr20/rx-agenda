import 'package:flutter/material.dart';
import '../../core/theme.dart';
import 'day_hero.dart';
import 'day_sections.dart';

/// The agenda page for one date. Used for Today and for any date picked in the calendar.
class DayView extends StatelessWidget {
  const DayView({super.key, required this.date});
  final DateTime date;

  @override
  Widget build(BuildContext context) => ListView(
        padding: const EdgeInsets.fromLTRB(Sp.lg, Sp.sm, Sp.lg, Sp.xxl),
        children: [
          DayHero(date: date),
          DayHabitsSection(date: date),
          DayTasksSection(date: date),
          DayJournalSection(date: date),
        ],
      );
}
