import '../data/garden_items.dart';
import '../models/garden.dart';

const gardenSize = 100;

/// Selling returns 90% of today's shop price (integer, rounded down).
int sellValue(int todayPrice) => (todayPrice * 90) ~/ 100;

bool footprintInBounds(int x, int y, int size) =>
    x >= 0 && y >= 0 && x + size <= gardenSize && y + size <= gardenSize;

bool rectsOverlap(int ax, int ay, int asz, int bx, int by, int bsz) =>
    ax < bx + bsz && bx < ax + asz && ay < by + bsz && by < ay + asz;

bool canPlaceAt(List<Placement> placements, int size, int x, int y) {
  if (!footprintInBounds(x, y, size)) return false;
  for (final p in placements) {
    final def = gardenItemsById[p.itemId];
    if (def == null) continue;
    if (rectsOverlap(x, y, size, p.x, p.y, def.size)) return false;
  }
  return true;
}

Placement? placementAt(List<Placement> placements, int cx, int cy) {
  for (final p in placements) {
    final def = gardenItemsById[p.itemId];
    if (def == null) continue;
    if (cx >= p.x && cx < p.x + def.size && cy >= p.y && cy < p.y + def.size) return p;
  }
  return null;
}
