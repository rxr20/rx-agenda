import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../app/app_state.dart';
import '../../app/shop_actions.dart';
import '../../core/theme.dart';
import '../../data/garden_items.dart';
import '../../logic/shop.dart';
import '../../models/garden.dart';
import '../../widgets/paper.dart';
import '../../widgets/small_widgets.dart';

class ShopTab extends StatefulWidget {
  const ShopTab({super.key});

  @override
  State<ShopTab> createState() => _ShopTabState();
}

class _ShopTabState extends State<ShopTab> {
  GardenCategory? _cat;

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    final entries = s.todaysShop.where((e) => _cat == null || gardenItemsById[e.itemId]!.category == _cat).toList()
      ..sort((a, b) {
        final da = gardenItemsById[a.itemId]!, db = gardenItemsById[b.itemId]!;
        return da.size != db.size ? da.size.compareTo(db.size) : da.basePrice.compareTo(db.basePrice);
      });

    return CustomScrollView(slivers: [
      SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(Sp.lg, Sp.sm, Sp.lg, Sp.sm),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Today\'s market 🛒', style: displayStyle(context, size: 20)),
            const Text('Prices and stock change every day.', style: TextStyle(fontSize: 12)),
            const SizedBox(height: Sp.sm),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(children: [
                Padding(padding: const EdgeInsets.only(right: 6), child: ChoiceChip(label: const Text('All'), selected: _cat == null, onSelected: (_) => setState(() => _cat = null))),
                for (final c in GardenCategory.values)
                  Padding(padding: const EdgeInsets.only(right: 6), child: ChoiceChip(label: Text(c.label), selected: _cat == c, onSelected: (v) => setState(() => _cat = v ? c : null))),
              ]),
            ),
          ]),
        ),
      ),
      SliverPadding(
        padding: const EdgeInsets.fromLTRB(Sp.lg, 0, Sp.lg, Sp.xxl),
        sliver: SliverGrid(
          gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(maxCrossAxisExtent: 230, mainAxisExtent: 250, mainAxisSpacing: Sp.md, crossAxisSpacing: Sp.md),
          delegate: SliverChildBuilderDelegate((ctx, i) => _ShopCard(entry: entries[i]), childCount: entries.length),
        ),
      ),
    ]);
  }
}

class _ShopCard extends StatelessWidget {
  const _ShopCard({required this.entry});
  final ShopEntry entry;

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    final def = gardenItemsById[entry.itemId]!;
    final delta = priceDeltaPercent(def.basePrice, entry.price);
    final out = entry.remaining <= 0;
    final afford = s.diamonds >= entry.price;
    final cs = Theme.of(context).colorScheme;
    final deltaColor = delta < 0 ? AppColors.success : (delta > 0 ? AppColors.danger : cs.onSurface);

    return Opacity(
      opacity: out ? 0.55 : 1,
      child: PaperCard(
        margin: EdgeInsets.zero,
        padding: const EdgeInsets.all(Sp.md),
        borderColor: def.rarity.color.withOpacity(0.6),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Container(
              width: 40,
              height: 40,
              alignment: Alignment.center,
              decoration: BoxDecoration(color: def.tint ?? Colors.transparent, borderRadius: BorderRadius.circular(8)),
              child: Text(def.emoji, style: const TextStyle(fontSize: 28)),
            ),
            const Spacer(),
            TagChip('${def.size}×${def.size}'),
          ]),
          const SizedBox(height: 6),
          Text(def.name, style: const TextStyle(fontWeight: FontWeight.w700), maxLines: 1, overflow: TextOverflow.ellipsis),
          Row(children: [TagChip(def.rarity.label, color: def.rarity.color), const SizedBox(width: 4), Flexible(child: Text(def.category.label, style: const TextStyle(fontSize: 11), overflow: TextOverflow.ellipsis))]),
          const Spacer(),
          Text('Base  💎 ${def.basePrice}', style: TextStyle(fontSize: 12, color: cs.onSurface.withOpacity(0.6))),
          Row(children: [
            Text('Today 💎 ${entry.price}', style: const TextStyle(fontWeight: FontWeight.w800)),
            const SizedBox(width: 6),
            if (delta != 0) Text('${delta < 0 ? '↓' : '↑'}${delta.abs()}%', style: TextStyle(color: deltaColor, fontWeight: FontWeight.w700, fontSize: 12)),
          ]),
          Text('Stock ${entry.remaining} / ${entry.stock}', style: const TextStyle(fontSize: 12)),
          const SizedBox(height: 6),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: out || !afford
                  ? null
                  : () {
                      final err = s.buyItem(entry.itemId);
                      showSnack(context, err ?? 'Bought ${def.name} 🎉');
                    },
              child: Text(out ? 'SOLD OUT' : (afford ? 'BUY' : 'Need 💎')),
            ),
          ),
        ]),
      ),
    );
  }
}
