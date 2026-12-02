import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../app/app_state.dart';
import '../../app/shop_actions.dart';
import '../../core/theme.dart';
import '../../data/garden_items.dart';
import '../../logic/economy.dart';
import '../../widgets/paper.dart';
import '../../widgets/small_widgets.dart';
import 'garden_map.dart';
import 'inventory_picker.dart';

class MapTab extends StatefulWidget {
  const MapTab({super.key});

  @override
  State<MapTab> createState() => _MapTabState();
}

class _MapTabState extends State<MapTab> {
  final _tc = TransformationController();

  @override
  void dispose() {
    _tc.dispose();
    super.dispose();
  }

  Future<void> _tap(AppState s, int x, int y) async {
    final p = placementAt(s.placements, x, y);
    if (p == null) return;
    final def = gardenItemsById[p.itemId]!;
    final value = s.sellValueOf(p.itemId);
    final ok = await confirmDialog(context,
        title: 'Sell ${def.name}?',
        message: 'Today: 💎 ${s.priceToday(p.itemId)}\nYou receive: 💎 $value\n\nIt will be removed from the map. Objects cannot be moved, only sold and replaced.',
        confirmLabel: 'Sell',
        destructive: true);
    if (ok && mounted) {
      s.sellPlaced(p.id);
      showSnack(context, 'Sold ${def.name} for 💎 $value');
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    return Stack(children: [
      Positioned.fill(child: GardenMap(placements: s.placements, showGrid: s.settings.showGrid, controller: _tc, onCellTap: (x, y) => _tap(s, x, y))),
      Positioned(
        left: Sp.md,
        top: Sp.md,
        child: Column(children: [
          _MapButton(icon: Icons.add, onTap: () => zoomBy(_tc, 1.25)),
          _MapButton(icon: Icons.remove, onTap: () => zoomBy(_tc, 0.8)),
          _MapButton(
              icon: s.settings.showGrid ? Icons.grid_on : Icons.grid_off,
              onTap: () {
                s.saveSettings(s.settings.copyWith(showGrid: !s.settings.showGrid));
                s.changedLight();
              }),
        ]),
      ),
      Positioned(
        right: Sp.md,
        bottom: Sp.md,
        child: FloatingActionButton.extended(
          heroTag: 'fab_garden',
          onPressed: () => pickAndPlace(context),
          icon: const Icon(Icons.add_location_alt_outlined),
          label: Text('Place (${s.inventory.values.fold(0, (a, b) => a + b)})'),
        ),
      ),
      Positioned(
        left: Sp.md,
        bottom: Sp.md,
        child: Chip(label: Text('${s.placements.length} objects')),
      ),
    ]);
  }
}

class _MapButton extends StatelessWidget {
  const _MapButton({required this.icon, required this.onTap});
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Material(
          color: Theme.of(context).colorScheme.surface,
          shape: const CircleBorder(),
          elevation: 2,
          child: IconButton(onPressed: onTap, icon: Icon(icon)),
        ),
      );
}
