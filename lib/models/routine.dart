import 'package:flutter/material.dart';

/// Routines are hardcoded; users cannot add, edit or delete them.
class Routine {
  const Routine(this.id, this.name, this.emoji, this.color);
  final String id;
  final String name;
  final String emoji;
  final Color color;
}

const routines = [
  Routine('morning', 'Morning', '🌅', Color(0xFFF4A259)),
  Routine('health', 'Health', '💪', Color(0xFF58A55C)),
  Routine('work', 'Work', '💼', Color(0xFF4F9DDE)),
  Routine('personal', 'Personal', '❤️', Color(0xFFE5668D)),
  Routine('evening', 'Evening', '🌙', Color(0xFF8E6BBF)),
];

bool isRoutineId(String id) => routines.any((r) => r.id == id);

Routine routineById(String id) => routines.firstWhere((r) => r.id == id, orElse: () => routines.first);
