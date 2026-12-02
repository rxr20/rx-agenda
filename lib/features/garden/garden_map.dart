import 'package:flutter/material.dart';
import '../../data/garden_items.dart';
import '../../logic/economy.dart';
import '../../models/garden.dart';
import 'garden_painter.dart';

/// 100x100 map with pan + zoom. Tap reports the cell under the finger.
class GardenMap extends StatefulWidget {
  const GardenMap({super.key, required this.placements, required this.showGrid, required this.onCellTap, this.ghost, this.controller});
  final List<Placement> placements;
  final bool showGrid;
  final void Function(int x, int y) onCellTap;
  final GhostPlacement? ghost;
  final TransformationController? controller;

  @override
  State<GardenMap> createState() => _GardenMapState();
}

class _GardenMapState extends State<GardenMap> {
  late final TransformationController _tc = widget.controller ?? TransformationController();
  bool _centered = false;

  @override
  void dispose() {
    if (widget.controller == null) _tc.dispose();
    super.dispose();
  }

  void _center(Size viewport) {
    if (_centered) return;
    _centered = true;
    const scale = 0.7;
    // start near the middle of the garden
    final dx = viewport.width / 2 - gardenPx / 2 * scale;
    final dy = viewport.height / 2 - gardenPx / 2 * scale;
    _tc.value = Matrix4.identity()
      ..translate(dx, dy)
      ..scale(scale);
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, c) {
      _center(Size(c.maxWidth, c.maxHeight));
      return ClipRect(
        child: InteractiveViewer(
          transformationController: _tc,
          constrained: false,
          minScale: 0.2,
          maxScale: 3,
          boundaryMargin: EdgeInsets.all(c.maxWidth),
          child: GestureDetector(
            onTapUp: (d) {
              final x = (d.localPosition.dx / cellPx).floor();
              final y = (d.localPosition.dy / cellPx).floor();
              if (x >= 0 && y >= 0 && x < gardenSize && y < gardenSize) widget.onCellTap(x, y);
            },
            child: RepaintBoundary(
              child: CustomPaint(
                size: const Size(gardenPx, gardenPx),
                painter: GardenPainter(placements: widget.placements, showGrid: widget.showGrid, ghost: widget.ghost),
              ),
            ),
          ),
        ),
      );
    });
  }
}

void zoomBy(TransformationController c, double factor) {
  c.value = c.value.clone()..scale(factor);
}

GardenItemDef? defOf(Placement p) => gardenItemsById[p.itemId];
