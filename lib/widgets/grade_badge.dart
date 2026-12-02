import 'package:flutter/material.dart';
import '../core/theme.dart';

Color gradeColor(String? grade) {
  switch (grade) {
    case 'A+':
      return const Color(0xFFE9A12E);
    case 'A':
      return AppColors.leaf;
    case 'B':
      return AppColors.teal;
    case 'C':
      return AppColors.sky;
    case 'D':
      return const Color(0xFFF4A259);
    case 'E':
      return AppColors.pink;
    case 'F':
      return AppColors.plum; // soft, never red: encourage, don't shame
    default:
      return const Color(0xFF9A9186);
  }
}

/// The hero visual: a big handwritten grade in a stamp-like circle.
class GradeBadge extends StatelessWidget {
  const GradeBadge({super.key, required this.grade, this.size = 80, this.animate = true});
  final String? grade;
  final double size;
  final bool animate;

  @override
  Widget build(BuildContext context) {
    final color = gradeColor(grade);
    final badge = Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color.withOpacity(0.14),
        border: Border.all(color: color, width: (size * 0.05).clamp(1.5, 5.0)),
      ),
      child: Text(grade ?? '–', style: displayStyle(context, size: size * 0.46, color: color)),
    );
    if (!animate) return badge;
    return TweenAnimationBuilder<double>(
      key: ValueKey(grade),
      tween: Tween(begin: 0.6, end: 1),
      duration: const Duration(milliseconds: 450),
      curve: Curves.elasticOut,
      builder: (context, v, child) => Transform.scale(scale: v, child: child),
      child: badge,
    );
  }
}
