import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../app/app_state.dart';
import '../../core/date_utils.dart';
import '../../core/theme.dart';
import '../../data/grades.dart';
import '../../models/day_record.dart';
import '../../models/routine.dart';
import '../../widgets/grade_badge.dart';

/// Short celebratory card shown after closing a day.
Future<void> showEndOfDayReport(BuildContext context, DayRecord r) {
  return showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (_) => _Report(record: r),
  );
}

class _Report extends StatelessWidget {
  const _Report({required this.record});
  final DayRecord record;

  @override
  Widget build(BuildContext context) {
    final stats = context.read<AppState>().statsFor(parseKey(record.date));
    final cs = Theme.of(context).colorScheme;
    String? best;
    int bestPct = -1;
    for (final e in stats.routines.entries) {
      final p = e.value.percent ?? 0;
      if (p > bestPct) {
        bestPct = p;
        final r = routineById(e.key);
        best = '${r.emoji} Best routine: ${r.name} $p%';
      }
    }
    Widget fact(String t) => Padding(padding: const EdgeInsets.symmetric(vertical: 2), child: Text(t, style: const TextStyle(fontSize: 15)));

    return Dialog(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 380),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(Sp.xl),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Text('🌙 DAY COMPLETE', style: TextStyle(letterSpacing: 2, fontWeight: FontWeight.w800, color: cs.onSurface.withOpacity(0.7))),
            Text(fmtFull(parseKey(record.date)), style: const TextStyle(fontSize: 12)),
            const SizedBox(height: Sp.lg),
            GradeBadge(grade: record.grade == '-' ? null : record.grade, size: 130),
            const SizedBox(height: Sp.lg),
            const Text('You completed your day.', style: TextStyle(fontSize: 16)),
            const SizedBox(height: Sp.md),
            TweenAnimationBuilder<int>(
              tween: IntTween(begin: 0, end: record.diamonds),
              duration: const Duration(milliseconds: 900),
              curve: Curves.easeOut,
              builder: (_, v, __) => Text('💎 +$v', style: displayStyle(context, size: 34, color: AppColors.teal)),
            ),
            if (record.bonus > 0) Text('includes +${record.bonus} bonus', style: const TextStyle(fontSize: 12)),
            const SizedBox(height: Sp.lg),
            fact('${record.habitsDone} / ${record.habitsScheduled} habits'),
            fact('${record.tasksDone} tasks completed'),
            if (record.streak > 0) fact('🔥 ${record.streak} day streak'),
            if (best != null) fact(best),
            const SizedBox(height: Sp.lg),
            Text(encouragement(record.grade == '-' ? null : record.grade), textAlign: TextAlign.center),
            const SizedBox(height: Sp.lg),
            FilledButton(onPressed: () => Navigator.pop(context), child: const Text('Continue')),
          ]),
        ),
      ),
    );
  }
}
