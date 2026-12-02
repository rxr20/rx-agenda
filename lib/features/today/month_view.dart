import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../app/app_state.dart';
import '../../app/insights.dart';
import '../../app/shop_actions.dart';
import '../../core/date_utils.dart';
import '../../core/theme.dart';
import '../../data/garden_items.dart';
import '../../logic/shop.dart';
import '../../widgets/grade_badge.dart';
import '../../widgets/paper.dart';
import '../../widgets/small_widgets.dart';
import '../../widgets/stat_tile.dart';
import '../stats/range_summary.dart';
import 'day_screen.dart';

class MonthView extends StatefulWidget {
  const MonthView({super.key});

  @override
  State<MonthView> createState() => _MonthViewState();
}

class _MonthViewState extends State<MonthView> {
  DateTime? _month;

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    final month = _month ?? DateTime(s.today.year, s.today.month, 1);
    final last = DateTime(month.year, month.month + 1, 0);
    final sum = RangeSummary.of(s, month, last);
    final prefix = '${month.year.toString().padLeft(4, '0')}-${month.month.toString().padLeft(2, '0')}';
    final unlocked = s.achievements.values.where((a) => a.unlockedAt != null && a.unlockedAt!.startsWith(prefix)).length;
    final streak = s.dayStreak();

    // Shop highlight: today's best discount that is still in stock.
    final deals = s.todaysShop.where((e) => e.remaining > 0).toList()
      ..sort((a, b) => priceDeltaPercent(gardenItemsById[a.itemId]!.basePrice, a.price)
          .compareTo(priceDeltaPercent(gardenItemsById[b.itemId]!.basePrice, b.price)));
    final deal = deals.isEmpty ? null : deals.first;

    return ListView(padding: const EdgeInsets.fromLTRB(Sp.lg, Sp.sm, Sp.lg, Sp.xxl), children: [
      PaperCard(
        child: Column(children: [
          MonthNav(month: month, onChanged: (m) => setState(() => _month = m)),
          Row(children: [
            GradeBadge(grade: sum.grade, size: 60),
            const SizedBox(width: Sp.md),
            Expanded(child: Text(sum.avgScore == null ? 'No graded days yet' : 'Monthly grade · average ${sum.avgScore}%')),
          ]),
          const SizedBox(height: Sp.md),
          MonthGrid(
            month: month,
            cellBuilder: (ctx, d) {
              final future = d.isAfter(s.today);
              final grade = future ? null : s.statsFor(d).grade;
              final c = gradeColor(grade);
              return InkWell(
                borderRadius: BorderRadius.circular(8),
                onTap: () => Navigator.push(ctx, MaterialPageRoute(builder: (_) => DayScreen(date: d))),
                child: Container(
                  decoration: BoxDecoration(
                    color: grade == null ? null : c.withOpacity(0.18),
                    borderRadius: BorderRadius.circular(8),
                    border: sameDay(d, s.today) ? Border.all(color: AppColors.tomato, width: 2) : null,
                  ),
                  alignment: Alignment.center,
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                    Text('${d.day}', style: const TextStyle(fontSize: 11)),
                    if (grade != null) Text(grade, style: displayStyle(ctx, size: 13, color: c)),
                  ]),
                ),
              );
            },
          ),
        ]),
      ),
      StatWrap(tiles: [
        StatTile(emoji: '✔️', label: 'Habits done', value: '${sum.habitsDone}/${sum.habitsScheduled}', color: AppColors.leaf),
        StatTile(emoji: '✅', label: 'Tasks done', value: '${sum.tasksDone}', color: AppColors.sky),
        StatTile(emoji: '🙂', label: 'Avg mood', value: sum.avgMood == null ? '–' : sum.avgMood!.toStringAsFixed(1), color: AppColors.pink),
        StatTile(emoji: '🔥', label: 'Day streak', value: '${streak.current}', color: AppColors.tomato),
        StatTile(emoji: '💎', label: 'Earned', value: '+${sum.diamonds}', color: AppColors.teal),
        StatTile(emoji: '🏅', label: 'Achievements', value: '$unlocked', color: AppColors.mustard),
        StatTile(emoji: '🌳', label: 'Garden objects', value: '${s.placements.length}', color: AppColors.leaf),
      ]),
      if (deal != null)
        PaperCard(
          margin: const EdgeInsets.only(top: Sp.md),
          child: Row(children: [
            Text(gardenItemsById[deal.itemId]!.emoji.isEmpty ? '🧱' : gardenItemsById[deal.itemId]!.emoji, style: const TextStyle(fontSize: 30)),
            const SizedBox(width: Sp.md),
            Expanded(
              child: Text(
                'Shop highlight: ${gardenItemsById[deal.itemId]!.name} is 💎 ${deal.price} today '
                '(${priceDeltaPercent(gardenItemsById[deal.itemId]!.basePrice, deal.price)}%).',
              ),
            ),
          ]),
        ),
    ]);
  }
}
