import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../app/app_state.dart';
import '../../app/day_close_actions.dart';
import '../../core/date_utils.dart';
import '../../core/theme.dart';
import '../../widgets/grade_badge.dart';
import 'day_screen.dart';
import 'end_of_day_report.dart';

/// Shown when the app opens and one or more previous days are eligible for closing.
Future<void> promptDayClose(BuildContext context) async {
  final s = context.read<AppState>();
  final pending = s.pendingCloseDates();
  if (pending.isEmpty || !context.mounted) return;

  final choice = await showModalBottomSheet<String>(
    context: context,
    showDragHandle: true,
    builder: (_) => _ClosePrompt(date: pending.first, count: pending.length),
  );
  if (!context.mounted || choice == null) return;

  switch (choice) {
    case 'close':
      await closeSingleDay(context, pending.first);
      if (context.mounted) await promptDayClose(context);
    case 'all':
      await _closeAll(context, pending);
    case 'review':
      await Navigator.push(context, MaterialPageRoute(builder: (_) => DayScreen(date: pending.first)));
      if (context.mounted) await promptDayClose(context);
  }
}

Future<void> closeSingleDay(BuildContext context, DateTime date) async {
  final record = context.read<AppState>().closeDay(date);
  if (record != null && context.mounted) await showEndOfDayReport(context, record);
}

Future<void> _closeAll(BuildContext context, List<DateTime> dates) async {
  final s = context.read<AppState>();
  var total = 0;
  var closed = 0;
  for (final d in dates) {
    final r = s.closeDay(d);
    if (r != null) {
      total += r.diamonds;
      closed++;
    }
  }
  if (!context.mounted) return;
  await showDialog<void>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('🌙 Days closed'),
      content: Text('$closed days closed.\n\n💎 +$total'),
      actions: [FilledButton(onPressed: () => Navigator.pop(ctx), child: const Text('Continue'))],
    ),
  );
}

class _ClosePrompt extends StatelessWidget {
  const _ClosePrompt({required this.date, required this.count});
  final DateTime date;
  final int count;

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    final stats = s.statsFor(date);
    return Padding(
      padding: const EdgeInsets.fromLTRB(Sp.xl, 0, Sp.xl, Sp.xl),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Text('🌙 Time to close', style: displayStyle(context, size: 24)),
        const SizedBox(height: Sp.xs),
        Text(fmtFull(date)),
        const SizedBox(height: Sp.lg),
        GradeBadge(grade: stats.grade, size: 80),
        const SizedBox(height: Sp.sm),
        Text(stats.scheduled == 0
            ? 'Nothing was scheduled.'
            : '${stats.completed}/${stats.scheduled} habits completed so far.'),
        const SizedBox(height: Sp.xs),
        const Text('You can still edit this day before closing it.', style: TextStyle(fontSize: 12)),
        const SizedBox(height: Sp.lg),
        Row(children: [
          Expanded(child: OutlinedButton(onPressed: () => Navigator.pop(context, 'review'), child: const Text('Review day'))),
          const SizedBox(width: Sp.md),
          Expanded(child: FilledButton(onPressed: () => Navigator.pop(context, 'close'), child: const Text('Close day'))),
        ]),
        if (count > 1)
          TextButton(onPressed: () => Navigator.pop(context, 'all'), child: Text('Close all $count waiting days')),
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Later')),
      ]),
    );
  }
}
