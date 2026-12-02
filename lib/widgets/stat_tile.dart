import 'package:flutter/material.dart';
import '../core/theme.dart';

class StatTile extends StatelessWidget {
  const StatTile({super.key, required this.emoji, required this.label, required this.value, this.color});
  final String emoji;
  final String label;
  final String value;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final c = color ?? cs.primary;
    return Container(
      width: 150,
      padding: const EdgeInsets.all(Sp.md),
      decoration: BoxDecoration(
        color: c.withOpacity(0.08),
        borderRadius: BorderRadius.circular(Rad.md),
        border: Border.all(color: c.withOpacity(0.25)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(emoji, style: const TextStyle(fontSize: 20)),
        const SizedBox(height: 4),
        Text(value, style: displayStyle(context, size: 22, color: c)),
        Text(label, style: TextStyle(fontSize: 12, color: cs.onSurface.withOpacity(0.65))),
      ]),
    );
  }
}

class StatWrap extends StatelessWidget {
  const StatWrap({super.key, required this.tiles});
  final List<StatTile> tiles;

  @override
  Widget build(BuildContext context) => Wrap(spacing: Sp.sm, runSpacing: Sp.sm, children: tiles);
}
