import 'package:flutter/material.dart';

Color levelColor(int level) => const [
      Color(0xFF9A9186), // locked
      Color(0xFFB87333), // bronze
      Color(0xFF9FA7B0), // silver
      Color(0xFFE9B949), // gold
      Color(0xFF3FC1D9), // diamond
    ][level.clamp(0, 4)];

/// Collectible coin: colourful emoji inside a Bronze/Silver/Gold/Diamond ring.
class CoinBadge extends StatelessWidget {
  const CoinBadge({super.key, required this.emoji, required this.level, this.size = 72});
  final String emoji;
  final int level;
  final double size;

  @override
  Widget build(BuildContext context) {
    final c = levelColor(level);
    final locked = level == 0;
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(colors: [c.withOpacity(locked ? 0.08 : 0.28), c.withOpacity(locked ? 0.15 : 0.1)]),
        border: Border.all(color: c, width: size * 0.07),
        boxShadow: locked ? null : [BoxShadow(color: c.withOpacity(0.4), blurRadius: 10)],
      ),
      child: Opacity(opacity: locked ? 0.35 : 1, child: Text(emoji, style: TextStyle(fontSize: size * 0.46))),
    );
  }
}
