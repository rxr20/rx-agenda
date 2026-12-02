import 'package:flutter/material.dart';
import '../core/responsive.dart';
import '../core/theme.dart';
import '../widgets/small_widgets.dart';
import 'app_drawer.dart';

class GroupTab {
  const GroupTab(this.label, this.builder, {this.fullWidth = false});
  final String label;
  final WidgetBuilder builder;
  final bool fullWidth; // skip the reading-width constraint (e.g. the garden map)
}

/// Page for one primary navigation group: title, drawer, subtabs.
class GroupScaffold extends StatelessWidget {
  const GroupScaffold({super.key, required this.title, required this.tabs, this.swipe = true});
  final String title;
  final List<GroupTab> tabs;
  final bool swipe;

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: tabs.length,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        drawer: const AppDrawer(),
        appBar: AppBar(
          title: Text(title, style: displayStyle(context, size: 26)),
          actions: const [DiamondChip(), SizedBox(width: Sp.sm)],
          bottom: TabBar(tabs: [for (final t in tabs) Tab(text: t.label)]),
        ),
        body: TabBarView(
          physics: swipe ? null : const NeverScrollableScrollPhysics(),
          children: [
            for (final t in tabs)
              Builder(builder: (ctx) => t.fullWidth ? t.builder(ctx) : ContentWidth(child: t.builder(ctx))),
          ],
        ),
      ),
    );
  }
}
