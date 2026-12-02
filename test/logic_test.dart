import 'package:flutter_test/flutter_test.dart';
import 'package:rxagenda/data/garden_items.dart';
import 'package:rxagenda/data/grades.dart';
import 'package:rxagenda/logic/day_close.dart';
import 'package:rxagenda/logic/day_stats.dart';
import 'package:rxagenda/logic/economy.dart';
import 'package:rxagenda/logic/schedule.dart';
import 'package:rxagenda/logic/shop.dart';
import 'package:rxagenda/logic/streaks.dart';
import 'package:rxagenda/models/garden.dart';
import 'package:rxagenda/models/habit.dart';

Habit habit(String id, int stars, ScheduleType t, List<int> days, {String start = '2026-01-01'}) => Habit(
      id: id, name: id, emoji: '💧', routineId: 'health', stars: stars,
      scheduleType: t, days: days, startDate: start, createdAt: DateTime(2026),
    );

void main() {
  test('monthly day 30 falls on Feb 28', () {
    final h = habit('a', 1, ScheduleType.monthly, [30]);
    expect(isScheduledOn(h, DateTime(2026, 2, 28)), isTrue);
    expect(isScheduledOn(h, DateTime(2026, 2, 27)), isFalse);
    expect(isScheduledOn(h, DateTime(2026, 4, 30)), isTrue);
  });

  test('start date prevents earlier scheduling', () {
    final h = habit('a', 1, ScheduleType.daily, [], start: '2026-03-01');
    expect(isScheduledOn(h, DateTime(2026, 2, 28)), isFalse);
    expect(isScheduledOn(h, DateTime(2026, 3, 1)), isTrue);
  });

  test('score is star-weighted and grades map correctly', () {
    final hs = [habit('a', 5, ScheduleType.daily, []), habit('b', 1, ScheduleType.daily, [])];
    final d = DateTime(2026, 10, 6);
    final st = computeDayStats(d, hs, {completionKey('a', d)});
    expect(st.score, 83); // 5/6
    expect(st.grade, 'A');
    expect(gradeRuleFor(90).grade, 'A+');
    expect(gradeRuleFor(19).grade, 'F');
  });

  test('day close awards diamonds incl. perfect bonus', () {
    final hs = [habit('a', 3, ScheduleType.daily, [])];
    final d = DateTime(2026, 10, 5);
    final st = computeDayStats(d, hs, {completionKey('a', d)});
    final r = buildDayRecord(date: d, stats: st, tasksDone: 2, streak: 7, now: DateTime(2026, 10, 6, 8));
    expect(r.grade, 'A+');
    expect(r.diamonds, 120 + perfectDayBonus + 50);
  });

  test('close eligibility depends on 03:00', () {
    final first = DateTime(2026, 10, 1);
    final after = pendingCloseDatesFor(now: DateTime(2026, 10, 6, 9), firstUse: first, closedKeys: {});
    expect(after.last, DateTime(2026, 10, 5));
    final before = pendingCloseDatesFor(now: DateTime(2026, 10, 6, 2), firstUse: first, closedKeys: {});
    expect(before.last, DateTime(2026, 10, 4));
  });

  test('streak ignores neutral days and pending today', () {
    final s = computeStreak([true, true, null, true, false, true, true, null]);
    expect(s.best, 3);
    expect(s.current, 2);
  });

  test('shop is deterministic and stock never negative', () {
    final a = generateShop(DateTime(2026, 10, 6));
    final b = generateShop(DateTime(2026, 10, 6));
    expect(a.map((e) => e.price).toList(), b.map((e) => e.price).toList());
    expect(a.every((e) => e.remaining >= 0 && e.price >= 1), isTrue);
  });

  test('economy: sell value 90%, no overlap', () {
    expect(sellValue(218), 196);
    final oak = gardenItemsById['oak']!;
    final placed = [const Placement(id: '1', itemId: 'oak', x: 10, y: 10)];
    expect(canPlaceAt(placed, 1, 12, 12), isFalse);
    expect(canPlaceAt(placed, 1, 13, 10), isTrue);
    expect(canPlaceAt(placed, oak.size, 98, 98), isFalse);
  });
}
