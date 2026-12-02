import 'dart:ui' show Color;

enum Rarity { common, uncommon, rare, epic, legendary }

extension RarityX on Rarity {
  String get label => name[0].toUpperCase() + name.substring(1);
  Color get color => const {
        Rarity.common: Color(0xFF8D8D8D),
        Rarity.uncommon: Color(0xFF58A55C),
        Rarity.rare: Color(0xFF4F9DDE),
        Rarity.epic: Color(0xFF8E6BBF),
        Rarity.legendary: Color(0xFFE9A12E),
      }[this]!;

  /// Upper bound on daily stock so rare things stay rare.
  int get maxStock => const {
        Rarity.common: 20,
        Rarity.uncommon: 14,
        Rarity.rare: 8,
        Rarity.epic: 4,
        Rarity.legendary: 2,
      }[this]!;
}

enum GardenCategory { nature, trees, flowers, rocks, furniture, buildings, decorations, structures, blocks, lighting, paths, bridges }

extension GardenCategoryX on GardenCategory {
  String get label => name[0].toUpperCase() + name.substring(1);
}

class GardenItemDef {
  const GardenItemDef(this.id, this.name, this.emoji, this.category, this.size, this.rarity, this.basePrice, {this.tint});
  final String id;
  final String name;
  final String emoji; // may be empty for pure shapes
  final GardenCategory category;
  final int size; // 1, 2 or 3 (square footprint)
  final Rarity rarity;
  final int basePrice; // integer Diamonds
  final Color? tint; // filled tile colour (paths, blocks)
}

const _n = GardenCategory.nature;
const _t = GardenCategory.trees;
const _f = GardenCategory.flowers;
const _r = GardenCategory.rocks;
const _fu = GardenCategory.furniture;
const _b = GardenCategory.buildings;
const _d = GardenCategory.decorations;
const _s = GardenCategory.structures;
const _bl = GardenCategory.blocks;
const _l = GardenCategory.lighting;
const _p = GardenCategory.paths;
const _br = GardenCategory.bridges;
const _c = Rarity.common;
const _u = Rarity.uncommon;
const _ra = Rarity.rare;
const _e = Rarity.epic;
const _lg = Rarity.legendary;

/// Pricing concept: 1x1 = base, 2x2 ~ 5-8x, 3x3 ~ 15-20x. All numbers live here.
const gardenItems = <GardenItemDef>[
  // Nature
  GardenItemDef('grass_tuft', 'Grass Tuft', '🌿', _n, 1, _c, 8),
  GardenItemDef('mushroom', 'Mushroom', '🍄', _n, 1, _c, 10),
  GardenItemDef('wheat', 'Wheat', '🌾', _n, 1, _c, 8),
  GardenItemDef('cactus', 'Cactus', '🌵', _n, 1, _u, 22),
  GardenItemDef('bee', 'Busy Bee', '🐝', _n, 1, _u, 26),
  GardenItemDef('butterfly', 'Butterfly', '🦋', _n, 1, _u, 30),
  GardenItemDef('rabbit', 'Rabbit', '🐇', _n, 1, _ra, 64),
  GardenItemDef('fox', 'Fox', '🦊', _n, 1, _e, 140),
  GardenItemDef('pond', 'Little Pond', '💧', _n, 2, _u, 130),
  GardenItemDef('deer', 'Deer', '🦌', _n, 2, _ra, 420),
  GardenItemDef('waterfall', 'Waterfall', '💦', _n, 3, _e, 720),
  // Trees
  GardenItemDef('pine', 'Pine Tree', '🌲', _t, 1, _c, 12),
  GardenItemDef('palm', 'Palm Tree', '🌴', _t, 2, _u, 90),
  GardenItemDef('evergreen', 'Evergreen', '🎄', _t, 2, _u, 95),
  GardenItemDef('bamboo', 'Bamboo Grove', '🎋', _t, 2, _c, 80),
  GardenItemDef('oak', 'Oak Tree', '🌳', _t, 3, _ra, 250),
  GardenItemDef('cherry', 'Cherry Blossom', '🌸', _t, 3, _e, 520),
  GardenItemDef('elder_oak', 'Elder Oak', '🌳', _t, 3, _lg, 1100),
  // Flowers
  GardenItemDef('tulip', 'Tulip', '🌷', _f, 1, _c, 9),
  GardenItemDef('rose', 'Rose', '🌹', _f, 1, _c, 11),
  GardenItemDef('sunflower', 'Sunflower', '🌻', _f, 1, _c, 10),
  GardenItemDef('daisy', 'Daisy', '🌼', _f, 1, _c, 9),
  GardenItemDef('lavender', 'Lavender', '🪻', _f, 1, _u, 22),
  GardenItemDef('hibiscus', 'Hibiscus', '🌺', _f, 1, _u, 24),
  GardenItemDef('lotus', 'Lotus', '🪷', _f, 1, _ra, 70),
  GardenItemDef('bouquet', 'Bouquet Bed', '💐', _f, 2, _u, 140),
  GardenItemDef('meadow', 'Flower Meadow', '🌸', _f, 3, _ra, 380),
  // Rocks
  GardenItemDef('pebble', 'Pebble', '🪨', _r, 1, _c, 8),
  GardenItemDef('crystal', 'Crystal', '💠', _r, 1, _e, 130),
  GardenItemDef('boulder', 'Boulder', '🪨', _r, 2, _u, 65),
  GardenItemDef('mountain', 'Mountain', '⛰️', _r, 3, _ra, 320),
  GardenItemDef('volcano', 'Volcano', '🌋', _r, 3, _e, 640),
  GardenItemDef('snowy_peak', 'Snowy Peak', '🏔️', _r, 3, _e, 680),
  // Furniture
  GardenItemDef('chair', 'Chair', '🪑', _fu, 1, _c, 14),
  GardenItemDef('books', 'Book Stack', '📚', _fu, 1, _c, 16),
  GardenItemDef('door', 'Wooden Door', '🚪', _fu, 1, _u, 24),
  GardenItemDef('mirror', 'Mirror', '🪞', _fu, 1, _u, 30),
  GardenItemDef('bed', 'Cozy Bed', '🛏️', _fu, 2, _u, 90),
  GardenItemDef('sofa', 'Sofa', '🛋️', _fu, 2, _u, 100),
  GardenItemDef('bathtub', 'Bathtub', '🛁', _fu, 2, _u, 110),
  GardenItemDef('piano', 'Piano', '🎹', _fu, 2, _ra, 220),
  // Buildings
  GardenItemDef('hut', 'Hut', '🛖', _b, 2, _c, 85),
  GardenItemDef('barn', 'Barn', '🏚️', _b, 2, _c, 90),
  GardenItemDef('cottage', 'Cottage', '🏠', _b, 2, _u, 150),
  GardenItemDef('shop', 'Tiny Shop', '🏪', _b, 2, _u, 140),
  GardenItemDef('chapel', 'Chapel', '⛪', _b, 2, _ra, 220),
  GardenItemDef('garden_house', 'Garden House', '🏡', _b, 3, _ra, 340),
  GardenItemDef('castle', 'Castle', '🏰', _b, 3, _e, 650),
  GardenItemDef('pagoda', 'Pagoda', '🏯', _b, 3, _e, 700),
  GardenItemDef('temple', 'Grand Temple', '🏛️', _b, 3, _lg, 1200),
  // Decorations
  GardenItemDef('balloon', 'Balloon', '🎈', _d, 1, _c, 12),
  GardenItemDef('pumpkin', 'Pumpkin', '🎃', _d, 1, _c, 12),
  GardenItemDef('mailbox', 'Mailbox', '📮', _d, 1, _c, 14),
  GardenItemDef('flags', 'Bunting Flag', '🎏', _d, 1, _c, 15),
  GardenItemDef('umbrella', 'Beach Umbrella', '⛱️', _d, 1, _u, 26),
  GardenItemDef('kite', 'Kite', '🪁', _d, 1, _u, 28),
  GardenItemDef('teddy', 'Teddy Bear', '🧸', _d, 1, _u, 30),
  GardenItemDef('gift', 'Gift', '🎁', _d, 1, _u, 30),
  GardenItemDef('statue', 'Old Statue', '🗿', _d, 1, _ra, 80),
  GardenItemDef('carousel', 'Carousel', '🎠', _d, 3, _e, 800),
  GardenItemDef('ferris', 'Ferris Wheel', '🎡', _d, 3, _lg, 1500),
  // Structures
  GardenItemDef('fence', 'Fence', '🚧', _s, 1, _c, 8),
  GardenItemDef('tent', 'Camp Tent', '⛺', _s, 1, _c, 20),
  GardenItemDef('circus_tent', 'Circus Tent', '🎪', _s, 2, _u, 120),
  GardenItemDef('slide', 'Playground Slide', '🛝', _s, 2, _u, 130),
  GardenItemDef('fountain', 'Fountain', '⛲', _s, 2, _ra, 200),
  GardenItemDef('shrine_gate', 'Shrine Gate', '⛩️', _s, 2, _ra, 230),
  GardenItemDef('coaster', 'Roller Coaster', '🎢', _s, 3, _lg, 1400),
  // Building blocks
  GardenItemDef('block_brown', 'Brown Block', '', _bl, 1, _c, 5, tint: Color(0xFF8D6E4F)),
  GardenItemDef('block_green', 'Green Block', '', _bl, 1, _c, 5, tint: Color(0xFF58A55C)),
  GardenItemDef('block_blue', 'Blue Block', '', _bl, 1, _c, 5, tint: Color(0xFF4F9DDE)),
  GardenItemDef('block_yellow', 'Yellow Block', '', _bl, 1, _c, 5, tint: Color(0xFFE9B949)),
  GardenItemDef('block_red', 'Red Block', '', _bl, 1, _c, 5, tint: Color(0xFFD65A5A)),
  GardenItemDef('block_purple', 'Purple Block', '', _bl, 1, _c, 5, tint: Color(0xFF8E6BBF)),
  GardenItemDef('block_white', 'White Block', '', _bl, 1, _c, 5, tint: Color(0xFFF2EFE6)),
  GardenItemDef('block_black', 'Black Block', '', _bl, 1, _c, 5, tint: Color(0xFF3A3632)),
  // Lighting
  GardenItemDef('candle', 'Candle', '🕯️', _l, 1, _c, 12),
  GardenItemDef('lantern', 'Lantern', '🏮', _l, 1, _c, 15),
  GardenItemDef('lamp', 'Street Lamp', '💡', _l, 1, _u, 25),
  GardenItemDef('fairy_lights', 'Fairy Lights', '✨', _l, 1, _u, 28),
  GardenItemDef('campfire', 'Campfire', '🔥', _l, 1, _u, 30),
  GardenItemDef('moon_lamp', 'Moon Lamp', '🌙', _l, 1, _ra, 60),
  GardenItemDef('lighthouse', 'Lighthouse', '🗼', _l, 3, _ra, 400),
  // Paths
  GardenItemDef('path_dirt', 'Dirt Path', '', _p, 1, _c, 4, tint: Color(0xFFB08968)),
  GardenItemDef('path_sand', 'Sand Path', '', _p, 1, _c, 4, tint: Color(0xFFE6CFA0)),
  GardenItemDef('path_stone', 'Stone Path', '', _p, 1, _c, 5, tint: Color(0xFFA8A8A0)),
  GardenItemDef('path_cobble', 'Cobblestone', '', _p, 1, _u, 8, tint: Color(0xFF8A8A8A)),
  GardenItemDef('plaza', 'Plaza', '', _p, 2, _u, 40, tint: Color(0xFFCFC3B0)),
  GardenItemDef('grand_plaza', 'Grand Plaza', '', _p, 3, _ra, 120, tint: Color(0xFFBFB5A2)),
  // Bridges
  GardenItemDef('plank_bridge', 'Plank Bridge', '🪵', _br, 2, _c, 70, tint: Color(0xFF9C7A54)),
  GardenItemDef('stone_bridge', 'Stone Bridge', '🌉', _br, 2, _u, 120),
  GardenItemDef('grand_bridge', 'Grand Bridge', '🌉', _br, 3, _ra, 330),
];

final Map<String, GardenItemDef> gardenItemsById = {for (final i in gardenItems) i.id: i};

GardenItemDef? gardenItemOrNull(String id) => gardenItemsById[id];
