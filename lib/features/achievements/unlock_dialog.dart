import 'package:flutter/material.dart';
import '../../core/theme.dart';
import '../../data/achievements_data.dart';
import '../../models/achievement_progress.dart';
import 'coin_badge.dart';

Future<void> showUnlockDialog(BuildContext context, UnlockEvent e) {
  final def = achievementDefs.firstWhere((d) => d.id == e.achievementId);
  return showDialog<void>(
    context: context,
    builder: (ctx) => AlertDialog(
      content: Column(mainAxisSize: MainAxisSize.min, children: [
        Text('ACHIEVEMENT UNLOCKED', style: TextStyle(letterSpacing: 2, fontWeight: FontWeight.w800, fontSize: 12, color: Theme.of(ctx).colorScheme.onSurface.withOpacity(0.7))),
        const SizedBox(height: Sp.lg),
        TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: 1),
          duration: const Duration(milliseconds: 700),
          curve: Curves.elasticOut,
          builder: (_, v, child) => Transform.scale(scale: v, child: Transform.rotate(angle: (1 - v) * 1.2, child: child)),
          child: CoinBadge(emoji: def.emoji, level: e.level, size: 110),
        ),
        const SizedBox(height: Sp.lg),
        Text(def.name, style: displayStyle(ctx, size: 24)),
        Text('${levelNames[e.level]} level', style: TextStyle(fontWeight: FontWeight.w700, color: levelColor(e.level))),
        const SizedBox(height: 4),
        Text(def.description),
      ]),
      actions: [FilledButton(onPressed: () => Navigator.pop(ctx), child: const Text('Nice!'))],
    ),
  );
}
