import 'dart:math';
import '../core/date_utils.dart';
import '../core/ids.dart';
import '../data/garden_items.dart';
import '../models/garden.dart';

/// Deterministic daily market for [date]. Same date -> same offers.
/// Prices move within roughly -22%..+22% of base to stay fair.
List<ShopEntry> generateShop(DateTime date) {
  final key = dateKey(date);
  final seed = date.year * 10000 + date.month * 100 + date.day;
  return [
    for (final def in gardenItems) _entryFor(def, key, seed),
  ];
}

ShopEntry _entryFor(GardenItemDef def, String key, int seed) {
  final r = Random(seed * 31 + stableHash(def.id));
  final factor = 0.78 + r.nextDouble() * 0.44;
  final price = max(1, (def.basePrice * factor).round());
  final sizeMax = const {1: 20, 2: 10, 3: 5}[def.size]!;
  final maxStock = min(sizeMax, def.rarity.maxStock);
  final outChance = def.rarity.index >= Rarity.rare.index ? 0.2 : 0.1;
  final out = r.nextDouble() < outChance;
  final stock = out ? 0 : 1 + r.nextInt(maxStock);
  return ShopEntry(date: key, itemId: def.id, price: price, stock: stock, remaining: stock);
}

/// Percent change of today's price vs base (negative = cheaper).
int priceDeltaPercent(int base, int price) => base == 0 ? 0 : ((price - base) * 100 / base).round();
