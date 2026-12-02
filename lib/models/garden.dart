class Placement {
  const Placement({required this.id, required this.itemId, required this.x, required this.y});
  final String id;
  final String itemId;
  final int x;
  final int y;

  Map<String, dynamic> toJson() => {'id': id, 'itemId': itemId, 'x': x, 'y': y};
  factory Placement.fromJson(Map<String, dynamic> j) =>
      Placement(id: j['id'] as String, itemId: j['itemId'] as String, x: j['x'] as int, y: j['y'] as int);
}

/// One item's offer in the shop for one date. Generated once per day and persisted.
class ShopEntry {
  const ShopEntry({
    required this.date,
    required this.itemId,
    required this.price,
    required this.stock,
    required this.remaining,
  });
  final String date;
  final String itemId;
  final int price;
  final int stock; // initial stock for the day
  final int remaining;

  String get id => '$date|$itemId';

  ShopEntry withRemaining(int r) =>
      ShopEntry(date: date, itemId: itemId, price: price, stock: stock, remaining: r);

  Map<String, dynamic> toJson() =>
      {'id': id, 'date': date, 'itemId': itemId, 'price': price, 'stock': stock, 'remaining': remaining};

  factory ShopEntry.fromJson(Map<String, dynamic> j) => ShopEntry(
        date: j['date'] as String,
        itemId: j['itemId'] as String,
        price: j['price'] as int,
        stock: j['stock'] as int,
        remaining: j['remaining'] as int,
      );
}
