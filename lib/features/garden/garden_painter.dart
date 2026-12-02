import 'package:flutter/material.dart';
import '../../data/garden_items.dart';
import '../../logic/economy.dart';
import '../../models/garden.dart';

const double cellPx = 28;
const double gardenPx = cellPx * gardenSize;

class GhostPlacement {
  const GhostPlacement(this.item, this.x, this.y, this.valid);
  final GardenItemDef item;
  final int x;
  final int y;
  final bool valid;
}

class GardenPainter extends CustomPainter {
  GardenPainter({required this.placements, required this.showGrid, this.ghost});
  final List<Placement> placements;
  final bool showGrid;
  final GhostPlacement? ghost;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = const Color(0xFF8DC572));
    // gentle checker so the grass feels textured even without grid lines
    final alt = Paint()..color = const Color(0xFF84BC69);
    for (var y = 0; y < gardenSize; y++) {
      for (var x = (y % 2); x < gardenSize; x += 2) {
        canvas.drawRect(Rect.fromLTWH(x * cellPx, y * cellPx, cellPx, cellPx), alt);
      }
    }
    if (showGrid) {
      final g = Paint()
        ..color = Colors.white.withOpacity(0.28)
        ..strokeWidth = 1;
      for (var i = 0; i <= gardenSize; i++) {
        canvas.drawLine(Offset(i * cellPx, 0), Offset(i * cellPx, gardenPx), g);
        canvas.drawLine(Offset(0, i * cellPx), Offset(gardenPx, i * cellPx), g);
      }
    }
    for (final p in placements) {
      final def = gardenItemsById[p.itemId];
      if (def != null) _drawItem(canvas, def, p.x, p.y, 1);
    }
    final gh = ghost;
    if (gh != null) {
      _drawItem(canvas, gh.item, gh.x, gh.y, 0.8);
      final r = Rect.fromLTWH(gh.x * cellPx, gh.y * cellPx, gh.item.size * cellPx, gh.item.size * cellPx);
      canvas.drawRect(r, Paint()..color = (gh.valid ? Colors.green : Colors.red).withOpacity(0.3));
      canvas.drawRect(
          r,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 3
            ..color = gh.valid ? Colors.green : Colors.red);
    }
  }

  void _drawItem(Canvas canvas, GardenItemDef def, int x, int y, double opacity) {
    final rect = Rect.fromLTWH(x * cellPx, y * cellPx, def.size * cellPx, def.size * cellPx);
    if (def.tint != null) {
      canvas.drawRRect(
          RRect.fromRectAndRadius(rect.deflate(1), const Radius.circular(4)), Paint()..color = def.tint!.withOpacity(opacity));
    }
    if (def.emoji.isNotEmpty) {
      final tp = TextPainter(
        text: TextSpan(text: def.emoji, style: TextStyle(fontSize: def.size * cellPx * 0.78, color: Colors.black.withOpacity(opacity))),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, rect.center - Offset(tp.width / 2, tp.height / 2));
    }
  }

  @override
  bool shouldRepaint(GardenPainter old) => true;
}
