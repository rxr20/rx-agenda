import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../app/app_state.dart';
import '../../core/responsive.dart';
import '../../core/theme.dart';
import '../../data/achievements_data.dart';
import '../../logic/achievements.dart';
import '../../models/achievement_progress.dart';
import '../../widgets/paper.dart';
import 'coin_badge.dart';

class AchievementsPage extends StatefulWidget {
  const AchievementsPage({super.key});

  @override
  State<AchievementsPage> createState() => _AchievementsPageState();
}

class _AchievementsPageState extends State<AchievementsPage> {
  String? _category;

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    AchievementProgress prog(AchievementDef d) => s.achievements[d.id] ?? AchievementProgress(id: d.id, progress: 0, level: 0);

    final totalLevels = achievementDefs.fold(0, (a, d) => a + d.thresholds.length);
    final gotLevels = achievementDefs.fold(0, (a, d) => a + prog(d).level);
    final unlocked = achievementDefs.where((d) => prog(d).level > 0).length;
    final near = achievementDefs.where((d) => prog(d).level < d.thresholds.length).toList()
      ..sort((a, b) => nextLevelFraction(b, prog(b).progress).compareTo(nextLevelFraction(a, prog(a).progress)));
    final shown = achievementDefs.where((d) => _category == null || d.category == _category).toList();
    final catDefs = _category == null ? achievementDefs : shown;
    final catGot = catDefs.fold(0, (a, d) => a + prog(d).level);
    final catTotal = catDefs.fold(0, (a, d) => a + d.thresholds.length);

    return Scaffold(
      appBar: AppBar(title: const Text('Achievements 🏆')),
      body: PaperBackground(
        child: ContentWidth(
          child: ListView(padding: const EdgeInsets.all(Sp.lg), children: [
            PaperCard(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('$unlocked / ${achievementDefs.length} unlocked', style: displayStyle(context, size: 22)),
                const SizedBox(height: Sp.sm),
                ClipRRect(borderRadius: BorderRadius.circular(8), child: LinearProgressIndicator(value: gotLevels / totalLevels, minHeight: 10)),
                const SizedBox(height: 4),
                Text('Overall ${(gotLevels * 100 / totalLevels).round()}% · $gotLevels / $totalLevels levels'),
              ]),
            ),
            const SectionTitle('Almost there'),
            SizedBox(
              height: 128,
              child: ListView(scrollDirection: Axis.horizontal, children: [
                for (final d in near.take(5))
                  SizedBox(
                    width: 150,
                    child: PaperCard(
                      margin: const EdgeInsets.only(right: Sp.sm),
                      padding: const EdgeInsets.all(Sp.md),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text('${d.emoji} ${d.name}', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13), maxLines: 1, overflow: TextOverflow.ellipsis),
                        const Spacer(),
                        LinearProgressIndicator(value: nextLevelFraction(d, prog(d).progress)),
                        const SizedBox(height: 4),
                        Text('${prog(d).progress} / ${d.thresholds[prog(d).level]}', style: const TextStyle(fontSize: 12)),
                      ]),
                    ),
                  ),
              ]),
            ),
            const SizedBox(height: Sp.md),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(children: [
                Padding(padding: const EdgeInsets.only(right: 6), child: ChoiceChip(label: const Text('All'), selected: _category == null, onSelected: (_) => setState(() => _category = null))),
                for (final c in achievementCategories)
                  Padding(padding: const EdgeInsets.only(right: 6), child: ChoiceChip(label: Text(c), selected: _category == c, onSelected: (v) => setState(() => _category = v ? c : null))),
              ]),
            ),
            if (_category != null) Padding(padding: const EdgeInsets.only(top: 6), child: Text('$_category: $catGot / $catTotal levels')),
            const SizedBox(height: Sp.md),
            Wrap(spacing: Sp.sm, runSpacing: Sp.sm, children: [for (final d in shown) _AchievementCard(def: d, progress: prog(d))]),
          ]),
        ),
      ),
    );
  }
}

class _AchievementCard extends StatelessWidget {
  const _AchievementCard({required this.def, required this.progress});
  final AchievementDef def;
  final AchievementProgress progress;

  @override
  Widget build(BuildContext context) {
    final maxed = progress.level >= def.thresholds.length;
    final next = maxed ? def.thresholds.last : def.thresholds[progress.level];
    return SizedBox(
      width: 160,
      child: PaperCard(
        margin: EdgeInsets.zero,
        padding: const EdgeInsets.all(Sp.md),
        borderColor: progress.level > 0 ? levelColor(progress.level) : null,
        child: Column(children: [
          CoinBadge(emoji: def.emoji, level: progress.level),
          const SizedBox(height: Sp.sm),
          Text(def.name, textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.w700)),
          Text(levelNames[progress.level], style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: levelColor(progress.level))),
          const SizedBox(height: 4),
          LinearProgressIndicator(value: nextLevelFraction(def, progress.progress), color: levelColor((progress.level + 1).clamp(1, 4))),
          const SizedBox(height: 4),
          Text(maxed ? 'Maxed! ${progress.progress}' : '${progress.progress} / $next', style: const TextStyle(fontSize: 12)),
          Text(def.description, textAlign: TextAlign.center, style: const TextStyle(fontSize: 11)),
        ]),
      ),
    );
  }
}
