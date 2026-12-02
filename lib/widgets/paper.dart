import 'package:flutter/material.dart';
import '../core/theme.dart';

/// Warm paper surface with faint ruled lines.
class PaperBackground extends StatelessWidget {
  const PaperBackground({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final line = Theme.of(context).colorScheme.outlineVariant.withOpacity(0.35);
    return ColoredBox(
      color: Theme.of(context).scaffoldBackgroundColor,
      child: CustomPaint(painter: _RulePainter(line), child: child),
    );
  }
}

class _RulePainter extends CustomPainter {
  _RulePainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = color
      ..strokeWidth = 1;
    for (double y = 30; y < size.height; y += 30) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), p);
    }
  }

  @override
  bool shouldRepaint(_RulePainter old) => old.color != color;
}

/// Rounded paper-like card.
class PaperCard extends StatelessWidget {
  const PaperCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(Sp.lg),
    this.margin = const EdgeInsets.only(bottom: Sp.md),
    this.onTap,
    this.onLongPress,
    this.color,
    this.borderColor,
    this.tilt = 0,
  });

  final Widget child;
  final EdgeInsets padding;
  final EdgeInsets margin;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final Color? color;
  final Color? borderColor;
  final double tilt;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final radius = BorderRadius.circular(Rad.md);
    final card = Container(
      margin: margin,
      decoration: BoxDecoration(
        color: color ?? cs.surface,
        borderRadius: radius,
        border: Border.all(color: borderColor ?? cs.outlineVariant),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 8, offset: const Offset(0, 3))],
      ),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: radius,
          onTap: onTap,
          onLongPress: onLongPress,
          child: Padding(padding: padding, child: child),
        ),
      ),
    );
    return tilt == 0 ? card : Transform.rotate(angle: tilt, child: card);
  }
}

class SectionTitle extends StatelessWidget {
  const SectionTitle(this.text, {super.key, this.trailing});
  final String text;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: Sp.md, bottom: Sp.sm),
        child: Row(children: [
          Expanded(child: Text(text, style: displayStyle(context, size: 20))),
          if (trailing != null) trailing!,
        ]),
      );
}

class EmptyState extends StatelessWidget {
  const EmptyState({super.key, required this.emoji, required this.title, this.message, this.action});
  final String emoji;
  final String title;
  final String? message;
  final Widget? action;

  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(Sp.xl),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Text(emoji, style: const TextStyle(fontSize: 48)),
            const SizedBox(height: Sp.sm),
            Text(title, style: displayStyle(context, size: 20), textAlign: TextAlign.center),
            if (message != null) ...[
              const SizedBox(height: Sp.xs),
              Text(message!,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.65))),
            ],
            if (action != null) ...[const SizedBox(height: Sp.md), action!],
          ]),
        ),
      );
}
