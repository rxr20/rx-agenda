import '../core/date_utils.dart';
import '../core/ids.dart';
import '../data/garden_items.dart';
import '../logic/economy.dart';
import '../logic/shop.dart';
import '../models/garden.dart';
import 'app_state.dart';

extension ShopActions on AppState {
  /// Makes sure today's market exists (generated once, persisted, older days dropped).
  void ensureShop() {
    final key = dateKey(today);
    if (shop.any((e) => e.date == key)) return;
    final old = shop.map((e) => e.id).toList();
    if (old.isNotEmpty) removeDocs('shop', old);
    shop = generateShop(today);
    for (final e in shop) {
      saveDoc('shop', e.id, e.toJson());
    }
  }

  List<ShopEntry> get todaysShop {
    final key = dateKey(today);
    return shop.where((e) => e.date == key).toList();
  }

  ShopEntry? shopEntry(String itemId) {
    final key = dateKey(today);
    for (final e in shop) {
      if (e.date == key && e.itemId == itemId) return e;
    }
    return null;
  }

  int priceToday(String itemId) => shopEntry(itemId)?.price ?? gardenItemsById[itemId]?.basePrice ?? 0;

  int sellValueOf(String itemId) => sellValue(priceToday(itemId));

  /// Returns an error message, or null on success.
  String? buyItem(String itemId) {
    if (!gardenItemsById.containsKey(itemId)) return 'Unknown item';
    final i = shop.indexWhere((e) => e.date == dateKey(today) && e.itemId == itemId);
    if (i < 0) return 'Not in the shop today';
    final e = shop[i];
    if (e.remaining <= 0) return 'Out of stock';
    if (settings.diamonds < e.price) return 'Not enough Diamonds';
    final updated = e.withRemaining(e.remaining - 1);
    shop = [...shop]..[i] = updated;
    final qty = (inventory[itemId] ?? 0) + 1;
    inventory = {...inventory, itemId: qty};
    saveSettings(settings.copyWith(diamonds: settings.diamonds - e.price, purchases: settings.purchases + 1));
    saveDoc('shop', updated.id, updated.toJson());
    saveDoc('inventory', itemId, {'id': itemId, 'qty': qty});
    changed();
    return null;
  }

  void _setQty(String itemId, int qty) {
    final next = {...inventory};
    if (qty <= 0) {
      next.remove(itemId);
      removeDoc('inventory', itemId);
    } else {
      next[itemId] = qty;
      saveDoc('inventory', itemId, {'id': itemId, 'qty': qty});
    }
    inventory = next;
  }

  /// Sells one unplaced item for 90% of today's price. Returns Diamonds received, or null.
  int? sellInventoryItem(String itemId) {
    final qty = inventory[itemId] ?? 0;
    if (qty <= 0) return null;
    final value = sellValueOf(itemId);
    _setQty(itemId, qty - 1);
    saveSettings(settings.copyWith(diamonds: settings.diamonds + value));
    changed();
    return value;
  }

  /// Places one inventory item. Returns an error message or null.
  String? placeItem(String itemId, int x, int y) {
    final def = gardenItemsById[itemId];
    if (def == null) return 'Unknown item';
    if ((inventory[itemId] ?? 0) <= 0) return 'You do not own this item';
    if (!canPlaceAt(placements, def.size, x, y)) return 'That spot is not free';
    final p = Placement(id: newId(), itemId: itemId, x: x, y: y);
    placements = [...placements, p];
    saveDoc('placements', p.id, p.toJson());
    _setQty(itemId, (inventory[itemId] ?? 0) - 1);
    changed();
    return null;
  }

  /// Sells a placed object (removes it from the map). Returns Diamonds received, or null.
  int? sellPlaced(String placementId) {
    final i = placements.indexWhere((p) => p.id == placementId);
    if (i < 0) return null;
    final p = placements[i];
    final value = sellValueOf(p.itemId);
    placements = [...placements]..removeAt(i);
    removeDoc('placements', p.id);
    saveSettings(settings.copyWith(diamonds: settings.diamonds + value));
    changed();
    return value;
  }
}
