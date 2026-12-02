/// Immutable snapshot written when a day is closed. Diamonds never change afterwards.
class DayRecord {
  const DayRecord({
    required this.date,
    required this.score,
    required this.grade,
    required this.diamonds,
    required this.bonus,
    required this.closedAt,
    required this.habitsDone,
    required this.habitsScheduled,
    required this.tasksDone,
    required this.streak,
  });

  final String date;
  final int score; // 0-100
  final String grade; // A+, A, ... or '-' when nothing was scheduled
  final int diamonds; // total awarded (base + bonus)
  final int bonus;
  final DateTime closedAt;
  final int habitsDone;
  final int habitsScheduled;
  final int tasksDone;
  final int streak;

  Map<String, dynamic> toJson() => {
        'id': date,
        'date': date,
        'score': score,
        'grade': grade,
        'diamonds': diamonds,
        'bonus': bonus,
        'closedAt': closedAt.toIso8601String(),
        'habitsDone': habitsDone,
        'habitsScheduled': habitsScheduled,
        'tasksDone': tasksDone,
        'streak': streak,
      };

  factory DayRecord.fromJson(Map<String, dynamic> j) => DayRecord(
        date: j['date'] as String,
        score: j['score'] as int,
        grade: j['grade'] as String,
        diamonds: j['diamonds'] as int,
        bonus: (j['bonus'] as int?) ?? 0,
        closedAt: DateTime.parse(j['closedAt'] as String),
        habitsDone: j['habitsDone'] as int,
        habitsScheduled: j['habitsScheduled'] as int,
        tasksDone: j['tasksDone'] as int,
        streak: j['streak'] as int,
      );
}
