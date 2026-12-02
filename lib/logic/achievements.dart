import '../data/achievements_data.dart';
import '../models/achievement_progress.dart';

int levelFor(List<int> thresholds, int progress) {
  var level = 0;
  for (final t in thresholds) {
    if (progress >= t) level++;
  }
  return level;
}

/// Pure + deterministic: metrics in, progress out.
Map<String, AchievementProgress> evaluateAchievements({
  required List<AchievementDef> defs,
  required Map<String, int> metrics,
  required Map<String, AchievementProgress> previous,
  required String todayKey,
}) {
  final out = <String, AchievementProgress>{};
  for (final d in defs) {
    final progress = metrics[d.metric] ?? 0;
    final level = levelFor(d.thresholds, progress);
    final prevUnlock = previous[d.id]?.unlockedAt;
    out[d.id] = AchievementProgress(
      id: d.id,
      progress: progress,
      level: level,
      unlockedAt: level == 0 ? null : (prevUnlock ?? todayKey),
    );
  }
  return out;
}

/// 0..1 progress toward the next level (1 when maxed).
double nextLevelFraction(AchievementDef d, int progress) {
  final level = levelFor(d.thresholds, progress);
  if (level >= d.thresholds.length) return 1;
  final from = level == 0 ? 0 : d.thresholds[level - 1];
  final to = d.thresholds[level];
  return ((progress - from) / (to - from)).clamp(0.0, 1.0);
}
