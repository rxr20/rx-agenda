import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../app/app_state.dart';
import '../core/date_utils.dart';
import '../core/theme.dart';

class TagChip extends StatelessWidget {
  const TagChip(this.label, {super.key, this.color, this.emoji});
  final String label;
  final Color? color;
  final String? emoji;

  @override
  Widget build(BuildContext context) {
    final c = color ?? Theme.of(context).colorScheme.secondary;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(color: c.withOpacity(0.15), borderRadius: BorderRadius.circular(20)),
      child: Text('${emoji != null ? '$emoji ' : ''}$label',
          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: c)),
    );
  }
}

class StarsRow extends StatelessWidget {
  const StarsRow(this.stars, {super.key, this.size = 13});
  final int stars;
  final double size;

  @override
  Widget build(BuildContext context) => Row(mainAxisSize: MainAxisSize.min, children: [
        for (var i = 1; i <= 5; i++)
          Icon(i <= stars ? Icons.star_rounded : Icons.star_outline_rounded,
              size: size, color: i <= stars ? AppColors.mustard : Theme.of(context).colorScheme.outlineVariant),
      ]);
}

class DiamondChip extends StatelessWidget {
  const DiamondChip({super.key});

  @override
  Widget build(BuildContext context) {
    final d = context.select<AppState, int>((s) => s.diamonds);
    return Chip(
      visualDensity: VisualDensity.compact,
      label: AnimatedSwitcher(
        duration: const Duration(milliseconds: 250),
        child: Text('💎 $d', key: ValueKey(d), style: const TextStyle(fontWeight: FontWeight.w700)),
      ),
    );
  }
}

Future<bool> confirmDialog(
  BuildContext context, {
  required String title,
  required String message,
  String confirmLabel = 'Delete',
  bool destructive = true,
}) async {
  final r = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
        FilledButton(
          style: destructive ? FilledButton.styleFrom(backgroundColor: AppColors.danger) : null,
          onPressed: () => Navigator.pop(ctx, true),
          child: Text(confirmLabel),
        ),
      ],
    ),
  );
  return r == true;
}

void showSnack(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message), behavior: SnackBarBehavior.floating, duration: const Duration(seconds: 2)));
}

class MonthNav extends StatelessWidget {
  const MonthNav({super.key, required this.month, required this.onChanged});
  final DateTime month;
  final ValueChanged<DateTime> onChanged;

  @override
  Widget build(BuildContext context) => Row(children: [
        IconButton(
            onPressed: () => onChanged(DateTime(month.year, month.month - 1, 1)),
            icon: const Icon(Icons.chevron_left)),
        Expanded(child: Text(fmtMonthYear(month), textAlign: TextAlign.center, style: displayStyle(context, size: 20))),
        IconButton(
            onPressed: () => onChanged(DateTime(month.year, month.month + 1, 1)),
            icon: const Icon(Icons.chevron_right)),
      ]);
}

/// Generic month calendar; the caller draws each day cell.
class MonthGrid extends StatelessWidget {
  const MonthGrid({super.key, required this.month, required this.cellBuilder, this.aspect = 1});
  final DateTime month;
  final Widget Function(BuildContext, DateTime) cellBuilder;
  final double aspect;

  @override
  Widget build(BuildContext context) {
    final lead = DateTime(month.year, month.month, 1).weekday - 1;
    final dim = daysInMonth(month.year, month.month);
    final rows = ((lead + dim) / 7).ceil();
    return Column(children: [
      Row(children: [
        for (final w in weekdayInitial)
          Expanded(
              child: Center(
                  child: Text(w,
                      style: TextStyle(
                          fontSize: 12, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.55))))),
      ]),
      const SizedBox(height: 4),
      for (var r = 0; r < rows; r++)
        Row(children: [
          for (var c = 0; c < 7; c++)
            Expanded(
              child: AspectRatio(
                aspectRatio: aspect,
                child: () {
                  final day = r * 7 + c - lead + 1;
                  if (day < 1 || day > dim) return const SizedBox.shrink();
                  return Padding(
                    padding: const EdgeInsets.all(2),
                    child: cellBuilder(context, DateTime(month.year, month.month, day)),
                  );
                }(),
              ),
            ),
        ]),
    ]);
  }
}

/// Simple bar chart. Values 0..max; null = no data.
class MiniBars extends StatelessWidget {
  const MiniBars({super.key, required this.values, this.labels, this.colors, this.color, this.height = 70, this.max = 100});
  final List<double?> values;
  final List<String>? labels;
  final List<Color>? colors;
  final Color? color;
  final double height;
  final double max;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
      for (var i = 0; i < values.length; i++)
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              SizedBox(
                height: height,
                child: Align(
                  alignment: Alignment.bottomCenter,
                  child: FractionallySizedBox(
                    heightFactor: ((values[i] ?? 0) / max).clamp(0.04, 1.0),
                    widthFactor: 1,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: values[i] == null
                            ? cs.outlineVariant
                            : (colors != null ? colors![i] : (color ?? cs.primary)),
                        borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
                      ),
                    ),
                  ),
                ),
              ),
              if (labels != null)
                Padding(
                  padding: const EdgeInsets.only(top: 3),
                  child: Text(labels![i],
                      maxLines: 1,
                      overflow: TextOverflow.clip,
                      style: TextStyle(fontSize: 10, color: cs.onSurface.withOpacity(0.6))),
                ),
            ]),
          ),
        ),
    ]);
  }
}

/// Row of tiny squares (recent habit history, heatmaps).
class CellStrip extends StatelessWidget {
  const CellStrip({super.key, required this.colors, this.size = 11, this.spacing = 3});
  final List<Color> colors;
  final double size;
  final double spacing;

  @override
  Widget build(BuildContext context) => Wrap(spacing: spacing, runSpacing: spacing, children: [
        for (final c in colors)
          Container(
              width: size,
              height: size,
              decoration: BoxDecoration(color: c, borderRadius: BorderRadius.circular(3))),
      ]);
}
