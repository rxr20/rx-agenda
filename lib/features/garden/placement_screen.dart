import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../app/app_state.dart';
import '../../app/shop_actions.dart';
import '../../core/theme.dart';
import '../../data/garden_items.dart';
import '../../logic/economy.dart';
import '../../widgets/small_widgets.dart';
import 'garden_map.dart';
import 'garden_painter.dart';

/// Tap the map to position the ghost, nudge with arrows, then confirm. No overlap allowed.
class PlacementScreen extends StatefulWidget {
  const PlacementScreen({super.key, required this.itemId});
  final String itemId;

  @override
  State<PlacementScreen> createState() => _PlacementScreenState();
}

class _PlacementScreenState extends State<PlacementScreen> {
  int _x = 48;
  int _y = 48;
  final _tc = TransformationController();

  GardenItemDef get _def => gardenItemsById[widget.itemId]!;

  @override
  void dispose() {
    _tc.dispose();
    super.dispose();
  }

  void _set(int x, int y) => setState(() {
        _x = x.clamp(0, gardenSize - _def.size);
        _y = y.clamp(0, gardenSize - _def.size);
      });

  Future<void> _place(AppState s) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Place ${_def.name}?'),
        content: const Text('One item will be used from your inventory. It cannot be moved afterwards — only sold.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Place')),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    final err = s.placeItem(widget.itemId, _x, _y);
    if (err != null) {
      showSnack(context, err);
    } else {
      showSnack(context, '${_def.name} placed 🌱');
      if ((s.inventory[widget.itemId] ?? 0) <= 0) Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    final owned = s.inventory[widget.itemId] ?? 0;
    final valid = owned > 0 && canPlaceAt(s.placements, _def.size, _x, _y);
    return Scaffold(
      appBar: AppBar(title: Text('Place ${_def.emoji} ${_def.name}'), actions: [Padding(padding: const EdgeInsets.only(right: 12), child: Text('x$owned'))]),
      body: Column(children: [
        Expanded(
          child: GardenMap(
            placements: s.placements,
            showGrid: true,
            controller: _tc,
            ghost: GhostPlacement(_def, _x, _y, valid),
            onCellTap: (x, y) => _set(x - (_def.size - 1) ~/ 2, y - (_def.size - 1) ~/ 2),
          ),
        ),
        Material(
          color: Theme.of(context).colorScheme.surface,
          child: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.all(Sp.md),
              child: Row(children: [
                IconButton(onPressed: () => _set(_x - 1, _y), icon: const Icon(Icons.arrow_left)),
                Column(children: [
                  IconButton(onPressed: () => _set(_x, _y - 1), icon: const Icon(Icons.arrow_drop_up)),
                  IconButton(onPressed: () => _set(_x, _y + 1), icon: const Icon(Icons.arrow_drop_down)),
                ]),
                IconButton(onPressed: () => _set(_x + 1, _y), icon: const Icon(Icons.arrow_right)),
                const Spacer(),
                Text(valid ? 'Free spot' : 'Blocked', style: TextStyle(color: valid ? AppColors.success : AppColors.danger, fontWeight: FontWeight.w700)),
                const SizedBox(width: Sp.md),
                TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
                FilledButton(onPressed: valid ? () => _place(s) : null, child: const Text('Place')),
              ]),
            ),
          ),
        ),
      ]),
    );
  }
}
