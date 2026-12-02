import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../app/app_state.dart';
import '../../core/theme.dart';
import '../../data/garden_items.dart';
import '../../widgets/paper.dart';
import 'placement_screen.dart';

/// Choose an owned item, then open the placement screen.
Future<void> pickAndPlace(BuildContext context) async {
  final s = context.read<AppState>();
  if (s.inventory.isEmpty) {
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Inventory is empty'),
        content: const Text('Buy something in the Shop first, then place it here.'),
        actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('OK'))],
      ),
    );
    return;
  }
  final id = await showModalBottomSheet<String>(
    context: context,
    showDragHandle: true,
    builder: (ctx) => ListView(padding: const EdgeInsets.all(Sp.lg), shrinkWrap: true, children: [
      Text('Place which item?', style: displayStyle(ctx, size: 20)),
      const SizedBox(height: Sp.sm),
      for (final e in s.inventory.entries)
        ListTile(
          leading: Text(gardenItemsById[e.key]!.emoji.isEmpty ? '🟫' : gardenItemsById[e.key]!.emoji, style: const TextStyle(fontSize: 28)),
          title: Text(gardenItemsById[e.key]!.name),
          subtitle: Text('${gardenItemsById[e.key]!.size}×${gardenItemsById[e.key]!.size} · x${e.value}'),
          onTap: () => Navigator.pop(ctx, e.key),
        ),
    ]),
  );
  if (id != null && context.mounted) {
    await Navigator.push(context, MaterialPageRoute(builder: (_) => PlacementScreen(itemId: id)));
  }
}
