class AchievementProgress {
  const AchievementProgress({required this.id, required this.progress, required this.level, this.unlockedAt});
  final String id;
  final int progress;
  final int level; // 0 = locked, 1 bronze, 2 silver, 3 gold, 4 diamond
  final String? unlockedAt;

  Map<String, dynamic> toJson() => {'id': id, 'progress': progress, 'level': level, 'unlockedAt': unlockedAt};

  factory AchievementProgress.fromJson(Map<String, dynamic> j) => AchievementProgress(
        id: j['id'] as String,
        progress: j['progress'] as int,
        level: j['level'] as int,
        unlockedAt: j['unlockedAt'] as String?,
      );
}

class UnlockEvent {
  const UnlockEvent(this.achievementId, this.level);
  final String achievementId;
  final int level;
}
