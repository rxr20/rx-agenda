import '../core/date_utils.dart';
import '../data/garden_items.dart';
import '../logic/economy.dart';
import '../models/achievement_progress.dart';
import '../models/app_settings.dart';
import '../models/day_record.dart';
import '../models/garden.dart';
import '../models/habit.dart';
import '../models/journal_entry.dart';
import '../models/routine.dart';
import '../models/task.dart';
import 'app_database.dart';

/// Typed, validated view of raw stored/backup data. Throws FormatException if anything is wrong,
/// so callers can validate a whole backup before touching current data.
class DataSnapshot {
  DataSnapshot({
    required this.habits,
    required this.completions,
    required this.tasks,
    required this.journal,
    required this.dayRecords,
    required this.achievements,
    required this.inventory,
    required this.placements,
    required this.shop,
    required this.settings,
  });

  final List<Habit> habits;
  final Set<String> completions;
  final List<TaskItem> tasks;
  final List<JournalEntry> journal;
  final Map<String, DayRecord> dayRecords;
  final Map<String, AchievementProgress> achievements;
  final Map<String, int> inventory;
  final List<Placement> placements;
  final List<ShopEntry> shop;
  final AppSettings settings;
  bool settingsWereMissing = false;

  factory DataSnapshot.fromRaw(RawData raw, {required DateTime today}) {
    try {
      List<Map<String, dynamic>> col(String name) => raw[name] ?? const [];

      final habits = col('habits').map(Habit.fromJson).toList();
      final habitIds = <String>{};
      for (final h in habits) {
        if (!habitIds.add(h.id)) throw const FormatException('Duplicate habit id');
        if (h.stars < 1 || h.stars > 5) throw const FormatException('Habit stars must be 1-5');
        if (!isRoutineId(h.routineId)) throw const FormatException('Unknown routine in habit');
        if (!isValidKey(h.startDate)) throw const FormatException('Bad habit start date');
      }

      final completions = <String>{};
      for (final c in col('completions')) {
        final hid = c['habitId'] as String;
        final date = c['date'] as String;
        if (!habitIds.contains(hid)) throw const FormatException('Completion for unknown habit');
        if (!isValidKey(date)) throw const FormatException('Bad completion date');
        completions.add('$hid|$date');
      }

      final tasks = col('tasks').map(TaskItem.fromJson).toList();
      for (final t in tasks) {
        if (t.dueDate != null && !isValidKey(t.dueDate!)) throw const FormatException('Bad task date');
      }

      final journal = col('journal').map(JournalEntry.fromJson).toList();
      for (final j in journal) {
        if (!isValidKey(j.date)) throw const FormatException('Bad journal date');
        if (j.mood != null && (j.mood! < 0 || j.mood! > 10)) throw const FormatException('Mood must be 0-10');
      }

      final records = {for (final r in col('dayRecords').map(DayRecord.fromJson)) r.date: r};
      for (final r in records.values) {
        if (!isValidKey(r.date) || r.diamonds < 0) throw const FormatException('Bad day record');
      }

      final achievements = {for (final a in col('achievements').map(AchievementProgress.fromJson)) a.id: a};

      final inventory = <String, int>{};
      for (final i in col('inventory')) {
        final id = i['id'] as String;
        final qty = i['qty'] as int;
        if (!gardenItemsById.containsKey(id)) throw const FormatException('Unknown inventory item');
        if (qty < 0) throw const FormatException('Negative inventory quantity');
        if (qty > 0) inventory[id] = qty;
      }

      final placements = col('placements').map(Placement.fromJson).toList();
      final placed = <Placement>[];
      for (final p in placements) {
        final def = gardenItemsById[p.itemId];
        if (def == null) throw const FormatException('Unknown garden item');
        if (!canPlaceAt(placed, def.size, p.x, p.y)) throw const FormatException('Overlapping garden objects');
        placed.add(p);
      }

      final shop = col('shop').map(ShopEntry.fromJson).toList();
      for (final s in shop) {
        if (!gardenItemsById.containsKey(s.itemId)) throw const FormatException('Unknown shop item');
        if (s.remaining < 0 || s.remaining > s.stock) throw const FormatException('Bad shop stock');
      }

      final settingsDocs = col('settings');
      if (settingsDocs.length > 1) throw const FormatException('Too many settings records');
      final missing = settingsDocs.isEmpty;
      final settings = missing ? AppSettings.initial(today) : AppSettings.fromJson(settingsDocs.first);
      if (settings.diamonds < 0) throw const FormatException('Negative Diamonds');
      if (!isValidKey(settings.firstUseDate)) throw const FormatException('Bad first-use date');

      return DataSnapshot(
        habits: habits,
        completions: completions,
        tasks: tasks,
        journal: journal,
        dayRecords: records,
        achievements: achievements,
        inventory: inventory,
        placements: placements,
        shop: shop,
        settings: settings,
      )..settingsWereMissing = missing;
    } on FormatException {
      rethrow;
    } catch (_) {
      throw const FormatException('Backup data is malformed');
    }
  }
}
