import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../app/app_state.dart';
import '../../app/shop_actions.dart';
import '../../core/theme.dart';
import '../../data/garden_items.dart';
import '../../widgets/paper.dart';
import '../../widgets/small_widgets.dart';
import 'placement_screen.dart';

class InventoryTab extends StatelessWidget {
  const InventoryTab({super.key});

  Future<void> _sell(BuildContext context, AppState s, String id) async {
    final def = gardenItemsById[id]!;
    final ok = await confirmDialog(context,
        title: 'Sell ${def.name}',
        message: 'Today: 💎 ${s.priceToday(id)}\nYou receive: 💎 ${s.sellValueOf(id)}',
        confirmLabel: 'Sell');
    if (ok && context.mounted) {
      final v = s.sellInventoryItem(id);
      if (v != null) showSnack(context, 'Sold for 💎 $v');
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    if (s.inventory.isEmpty) {
      return const EmptyState(emoji: '🎒', title: 'Inventory is empty', message: 'Items you buy appear here until you place them in the garden.');
    }
    final ids = s.inventory.keys.toList()..sort((a, b) => gardenItemsById[a]!.name.compareTo(gardenItemsById[b]!.name));
    return ListView(padding: const EdgeInsets.all(Sp.lg), children: [
      for (final id in ids)
        PaperCard(
          margin: const EdgeInsets.only(bottom: Sp.sm),
          child: Row(children: [
            Container(
              width: 44,
              height: 44,
              alignment: Alignment.center,
              decoration: BoxDecoration(color: gardenItemsById[id]!.tint ?? Colors.transparent, borderRadius: BorderRadius.circular(8)),
              child: Text(gardenItemsById[id]!.emoji, style: const TextStyle(fontSize: 28)),
            ),
            const SizedBox(width: Sp.md),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('${gardenItemsById[id]!.name}  ×${s.inventory[id]}', style: const TextStyle(fontWeight: FontWeight.w700)),
                Wrap(spacing: 6, children: [
                  TagChip('${gardenItemsById[id]!.size}×${gardenItemsById[id]!.size}'),
                  TagChip(gardenItemsById[id]!.rarity.label, color: gardenItemsById[id]!.rarity.color),
                ]),
                Text('Shop 💎 ${s.priceToday(id)} · Sell 💎 ${s.sellValueOf(id)}', style: const TextStyle(fontSize: 12)),
              ]),
            ),
            Column(children: [
              FilledButton(onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => PlacementScreen(itemId: id))), child: const Text('Place')),
              TextButton(onPressed: () => _sell(context, s, id), child: const Text('Sell')),
            ]),
          ]),
        ),
    ]);
  }
}
