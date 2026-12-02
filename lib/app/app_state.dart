import 'package:flutter/foundation.dart';
import '../core/date_utils.dart';
import '../database/app_database.dart';
import '../database/snapshot.dart';
import '../logic/day_stats.dart';
import '../models/achievement_progress.dart';
import '../models/app_settings.dart';
import '../models/day_record.dart';
import '../models/garden.dart';
import '../models/habit.dart';
import '../models/journal_entry.dart';
import '../models/task.dart';
import 'achievement_engine.dart';
import 'shop_actions.dart';

/// In-memory source of truth with write-through persistence.
/// Feature actions live in small extension files (habit_actions, task_actions, ...).
class AppState extends ChangeNotifier {
  AppState(this.db, {DateTime Function()? clock}) : clock = clock ?? DateTime.now {
    settings = AppSettings.initial(this.clock());
  }

  final AppDatabase db;
  final DateTime Function() clock;
  bool loaded = false;

  List<Habit> habits = [];
  Set<String> completions = {};
  List<TaskItem> tasks = [];
  List<JournalEntry> journal = [];
  Map<String, DayRecord> dayRecords = {};
  Map<String, AchievementProgress> achievements = {};
  Map<String, int> inventory = {};
  List<Placement> placements = [];
  List<ShopEntry> shop = [];
  late AppSettings settings;
  final List<UnlockEvent> pendingUnlocks = [];

  final Map<String, DayStats> _statsCache = {};

  DateTime get today => dateOnly(clock());
  int get diamonds => settings.diamonds;

  Future<void> load() async {
    final raw = await db.loadAll();
    final snap = DataSnapshot.fromRaw(raw, today: today);
    _apply(snap);
    if (snap.settingsWereMissing) saveDoc('settings', 'app', settings.toJson());
    this.ensureShop();
    this.refreshAchievements();
    loaded = true;
    notifyListeners();
  }

  void _apply(DataSnapshot s) {
    habits = s.habits;
    completions = s.completions;
    tasks = s.tasks;
    journal = s.journal;
    dayRecords = s.dayRecords;
    achievements = s.achievements;
    inventory = s.inventory;
    placements = s.placements;
    shop = s.shop;
    settings = s.settings;
    _statsCache.clear();
  }

  /// Replaces ALL data. [raw] must already have been validated by parseBackup.
  Future<void> replaceAllData(RawData raw) async {
    final snap = DataSnapshot.fromRaw(raw, today: today); // validate again; throws before any change
    await db.replaceAll(raw);
    _apply(snap);
    if (snap.settingsWereMissing) saveDoc('settings', 'app', settings.toJson());
    loaded = false; // suppress unlock popups for imported progress
    this.ensureShop();
    this.refreshAchievements();
    pendingUnlocks.clear();
    loaded = true;
    notifyListeners();
  }

  Future<RawData> exportRaw() => db.loadAll();

  // ---- persistence helpers (fire-and-forget, errors logged) ----
  void saveDoc(String collection, String id, Map<String, dynamic> json) {
    db.upsert(collection, id, json).catchError((Object e) => debugPrint('DB save error: $e'));
  }

  void removeDoc(String collection, String id) {
    db.remove(collection, id).catchError((Object e) => debugPrint('DB remove error: $e'));
  }

  void removeDocs(String collection, Iterable<String> ids) {
    db.removeMany(collection, ids).catchError((Object e) => debugPrint('DB remove error: $e'));
  }

  void saveSettings(AppSettings s) {
    settings = s;
    saveDoc('settings', 'app', s.toJson());
  }

  // ---- derived data ----
  DayStats statsFor(DateTime d) => _statsCache.putIfAbsent(dateKey(d), () => computeDayStats(d, habits, completions));

  /// Call after any data mutation: clears caches, re-evaluates achievements, notifies UI.
  void changed() {
    _statsCache.clear();
    this.refreshAchievements();
    notifyListeners();
  }

  /// Settings-only changes (no recompute needed).
  void changedLight() => notifyListeners();

  List<UnlockEvent> takeUnlocks() {
    final out = List<UnlockEvent>.from(pendingUnlocks);
    pendingUnlocks.clear();
    return out;
  }

  /// Earliest date used for streaks/ranges.
  DateTime get trackingStart {
    var s = parseKey(settings.firstUseDate);
    for (final h in habits) {
      final d = h.start;
      if (d.isBefore(s)) s = d;
    }
    final cap = addDays(today, -1100);
    return s.isBefore(cap) ? cap : s;
  }

  /// Call when the app comes to the foreground; new day -> new shop.
  void refreshForNewDay() {
    this.ensureShop();
    notifyListeners();
  }
}
