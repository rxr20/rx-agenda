import '../core/date_utils.dart';

enum ScheduleType { daily, weekly, monthly }

class Habit {
  const Habit({
    required this.id,
    required this.name,
    required this.emoji,
    required this.routineId,
    required this.stars,
    required this.scheduleType,
    required this.days,
    required this.startDate,
    required this.createdAt,
  });

  final String id;
  final String name;
  final String emoji;
  final String routineId;
  final int stars; // 1-5, scoring weight
  final ScheduleType scheduleType;

  /// weekly: weekdays 1 (Mon) - 7 (Sun). monthly: days of month 1-31. daily: empty.
  final List<int> days;
  final String startDate; // yyyy-MM-dd
  final DateTime createdAt;

  Habit copyWith({
    String? name,
    String? emoji,
    String? routineId,
    int? stars,
    ScheduleType? scheduleType,
    List<int>? days,
    String? startDate,
  }) =>
      Habit(
        id: id,
        name: name ?? this.name,
        emoji: emoji ?? this.emoji,
        routineId: routineId ?? this.routineId,
        stars: stars ?? this.stars,
        scheduleType: scheduleType ?? this.scheduleType,
        days: days ?? this.days,
        startDate: startDate ?? this.startDate,
        createdAt: createdAt,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'emoji': emoji,
        'routineId': routineId,
        'stars': stars,
        'scheduleType': scheduleType.name,
        'days': days,
        'startDate': startDate,
        'createdAt': createdAt.toIso8601String(),
      };

  factory Habit.fromJson(Map<String, dynamic> j) => Habit(
        id: j['id'] as String,
        name: j['name'] as String,
        emoji: j['emoji'] as String,
        routineId: j['routineId'] as String,
        stars: j['stars'] as int,
        scheduleType: ScheduleType.values.byName(j['scheduleType'] as String),
        days: (j['days'] as List).map((e) => e as int).toList(),
        startDate: j['startDate'] as String,
        createdAt: DateTime.parse(j['createdAt'] as String),
      );

  DateTime get start => parseKey(startDate);
}
