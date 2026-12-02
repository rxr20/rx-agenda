import '../core/date_utils.dart';
import '../logic/day_close.dart';
import '../models/day_record.dart';
import 'app_state.dart';
import 'insights.dart';

extension DayCloseActions on AppState {
  List<DateTime> pendingCloseDates() => pendingCloseDatesFor(
        now: clock(),
        firstUse: parseKey(settings.firstUseDate),
        closedKeys: dayRecords.keys.toSet(),
      );

  bool canClose(DateTime d) => pendingCloseDates().any((p) => sameDay(p, d));

  /// Closes one day: stores the final snapshot and awards Diamonds (immutable afterwards).
  DayRecord? closeDay(DateTime date) {
    final d = dateOnly(date);
    if (!canClose(d)) return null;
    final record = buildDayRecord(
      date: d,
      stats: statsFor(d),
      tasksDone: this.tasksDoneOn(d),
      streak: this.dayStreak(d).current,
      now: clock(),
    );
    dayRecords = {...dayRecords, record.date: record};
    saveDoc('dayRecords', record.date, record.toJson());
    saveSettings(settings.copyWith(diamonds: settings.diamonds + record.diamonds));
    changed();
    return record;
  }
}
