import 'package:flutter/material.dart';
import '../../shared/group_scaffold.dart';
import 'inventory_tab.dart';
import 'map_tab.dart';
import 'shop_tab.dart';

class GardenPage extends StatelessWidget {
  const GardenPage({super.key});

  @override
  Widget build(BuildContext context) => GroupScaffold(
        title: 'Garden 🌳',
        swipe: false, // horizontal drags belong to the map
        tabs: [
          GroupTab('Map', (_) => const MapTab(), fullWidth: true),
          GroupTab('Shop', (_) => const ShopTab()),
          GroupTab('Inventory', (_) => const InventoryTab()),
        ],
      );
}
