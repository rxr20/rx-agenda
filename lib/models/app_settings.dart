import '../core/date_utils.dart';

/// Single settings document. Also holds the wallet and a few historical counters.
class AppSettings {
  const AppSettings({
    required this.diamonds,
    required this.completedTasks,
    required this.tasksOnTime,
    required this.purchases,
    required this.firstUseDate,
    this.themeMode = 'system',
    this.showGrid = true,
    this.remindHabits = false,
    this.remindTasks = false,
    this.remindClose = false,
    this.habitReminderTime = '09:00',
    this.closeReminderTime = '21:00',
  });

  final int diamonds;
  final int completedTasks; // historical counter, unaffected by Purge Done
  final int tasksOnTime;
  final int purchases;
  final String firstUseDate;
  final String themeMode; // system | light | dark
  final bool showGrid;
  final bool remindHabits;
  final bool remindTasks;
  final bool remindClose;
  final String habitReminderTime;
  final String closeReminderTime;

  factory AppSettings.initial(DateTime today) => AppSettings(
        diamonds: 0,
        completedTasks: 0,
        tasksOnTime: 0,
        purchases: 0,
        firstUseDate: dateKey(today),
      );

  AppSettings copyWith({
    int? diamonds,
    int? completedTasks,
    int? tasksOnTime,
    int? purchases,
    String? themeMode,
    bool? showGrid,
    bool? remindHabits,
    bool? remindTasks,
    bool? remindClose,
    String? habitReminderTime,
    String? closeReminderTime,
  }) =>
      AppSettings(
        diamonds: diamonds ?? this.diamonds,
        completedTasks: completedTasks ?? this.completedTasks,
        tasksOnTime: tasksOnTime ?? this.tasksOnTime,
        purchases: purchases ?? this.purchases,
        firstUseDate: firstUseDate,
        themeMode: themeMode ?? this.themeMode,
        showGrid: showGrid ?? this.showGrid,
        remindHabits: remindHabits ?? this.remindHabits,
        remindTasks: remindTasks ?? this.remindTasks,
        remindClose: remindClose ?? this.remindClose,
        habitReminderTime: habitReminderTime ?? this.habitReminderTime,
        closeReminderTime: closeReminderTime ?? this.closeReminderTime,
      );

  Map<String, dynamic> toJson() => {
        'id': 'app',
        'diamonds': diamonds,
        'completedTasks': completedTasks,
        'tasksOnTime': tasksOnTime,
        'purchases': purchases,
        'firstUseDate': firstUseDate,
        'themeMode': themeMode,
        'showGrid': showGrid,
        'remindHabits': remindHabits,
        'remindTasks': remindTasks,
        'remindClose': remindClose,
        'habitReminderTime': habitReminderTime,
        'closeReminderTime': closeReminderTime,
      };

  factory AppSettings.fromJson(Map<String, dynamic> j) => AppSettings(
        diamonds: j['diamonds'] as int,
        completedTasks: j['completedTasks'] as int,
        tasksOnTime: (j['tasksOnTime'] as int?) ?? 0,
        purchases: (j['purchases'] as int?) ?? 0,
        firstUseDate: j['firstUseDate'] as String,
        themeMode: (j['themeMode'] as String?) ?? 'system',
        showGrid: (j['showGrid'] as bool?) ?? true,
        remindHabits: (j['remindHabits'] as bool?) ?? false,
        remindTasks: (j['remindTasks'] as bool?) ?? false,
        remindClose: (j['remindClose'] as bool?) ?? false,
        habitReminderTime: (j['habitReminderTime'] as String?) ?? '09:00',
        closeReminderTime: (j['closeReminderTime'] as String?) ?? '21:00',
      );
}
