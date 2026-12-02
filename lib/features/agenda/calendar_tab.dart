import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../app/app_state.dart';
import '../../app/insights.dart';
import '../../core/date_utils.dart';
import '../../core/theme.dart';
import '../../models/journal_entry.dart';
import '../../widgets/grade_badge.dart';
import '../../widgets/paper.dart';
import '../../widgets/small_widgets.dart';
import '../today/day_screen.dart';
import 'day_card_timeline.dart';

/// Monthly calendar (primary history navigation) + scrollable day-card timeline.
class CalendarTab extends StatefulWidget {
  const CalendarTab({super.key});

  @override
  State<CalendarTab> createState() => _CalendarTabState();
}

class _CalendarTabState extends State<CalendarTab> {
  DateTime? _month;
  bool _cards = false;

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    final month = _month ?? DateTime(s.today.year, s.today.month, 1);

    return Column(children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(Sp.lg, Sp.sm, Sp.lg, 0),
        child: SegmentedButton<bool>(
          segments: const [
            ButtonSegment(value: false, label: Text('Calendar'), icon: Icon(Icons.calendar_month)),
            ButtonSegment(value: true, label: Text('Day cards'), icon: Icon(Icons.view_agenda_outlined)),
          ],
          selected: {_cards},
          onSelectionChanged: (v) => setState(() => _cards = v.first),
        ),
      ),
      Expanded(
        child: _cards
            ? const DayCardTimeline()
            : ListView(padding: const EdgeInsets.all(Sp.lg), children: [
                PaperCard(
                  child: Column(children: [
                    MonthNav(month: month, onChanged: (m) => setState(() => _month = m)),
                    MonthGrid(month: month, aspect: 0.8, cellBuilder: (ctx, d) => _DayCell(date: d)),
                  ]),
                ),
                Text('Tap a day to open its agenda. Colour shows the grade; dots show tasks ●, notes ●, dreams ●, diary ●.',
                    style: TextStyle(fontSize: 12, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6))),
              ]),
      ),
    ]);
  }
}

class _DayCell extends StatelessWidget {
  const _DayCell({required this.date});
  final DateTime date;

  Color _mood(double m) => Color.lerp(const Color(0xFFD65A5A), const Color(0xFF58A55C), m / 10)!;

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    final future = date.isAfter(s.today);
    final grade = future ? null : s.statsFor(date).grade;
    final c = gradeColor(grade);
    final mood = s.moodOn(date);
    final hasTask = s.tasksForDay(date).isNotEmpty;
    final dots = <Color>[
      if (hasTask) AppColors.sky,
      if (s.entriesOn(date, JournalKind.note).isNotEmpty) AppColors.mustard,
      if (s.entriesOn(date, JournalKind.dream).isNotEmpty) AppColors.plum,
      if (s.entriesOn(date, JournalKind.diary).isNotEmpty) AppColors.pink,
    ];
    return InkWell(
      borderRadius: BorderRadius.circular(10),
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => DayScreen(date: date))),
      child: Container(
        decoration: BoxDecoration(
          color: grade == null ? null : c.withOpacity(0.16),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: sameDay(date, s.today)
                ? AppColors.tomato
                : (mood != null ? _mood(mood).withOpacity(0.7) : Colors.transparent),
            width: sameDay(date, s.today) ? 2 : 1.5,
          ),
        ),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Text('${date.day}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
          if (grade != null) Text(grade, style: displayStyle(context, size: 14, color: c)),
          SizedBox(
            height: 6,
            child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              for (final d in dots)
                Container(width: 5, height: 5, margin: const EdgeInsets.symmetric(horizontal: 1), decoration: BoxDecoration(color: d, shape: BoxShape.circle)),
            ]),
          ),
        ]),
      ),
    );
  }
}
