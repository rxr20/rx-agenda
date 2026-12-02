import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/responsive.dart';
import '../features/achievements/unlock_dialog.dart';
import '../features/agenda/agenda_page.dart';
import '../features/book/book_page.dart';
import '../features/garden/garden_page.dart';
import '../features/today/day_close_flow.dart';
import '../features/today/today_page.dart';
import '../widgets/paper.dart';
import 'app_state.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> with WidgetsBindingObserver {
  int _index = 0;
  bool _checking = false;
  bool _showingUnlocks = false;

  static const _pages = <Widget>[TodayPage(), AgendaPage(), BookPage(), GardenPage()];
  static const _items = [
    ('Today', Icons.wb_sunny_outlined, Icons.wb_sunny),
    ('Agenda', Icons.calendar_month_outlined, Icons.calendar_month),
    ('Book', Icons.menu_book_outlined, Icons.menu_book),
    ('Garden', Icons.park_outlined, Icons.park),
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) => _onForeground());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _onForeground();
  }

  Future<void> _onForeground() async {
    if (_checking || !mounted) return;
    _checking = true;
    context.read<AppState>().refreshForNewDay();
    await promptDayClose(context);
    _checking = false;
  }

  void _drainUnlocks(AppState s) {
    if (s.pendingUnlocks.isEmpty || _showingUnlocks) return;
    _showingUnlocks = true;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final events = s.takeUnlocks();
      for (final e in events) {
        if (!mounted) break;
        await showUnlockDialog(context, e);
      }
      _showingUnlocks = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    _drainUnlocks(context.watch<AppState>());
    final body = IndexedStack(index: _index, children: _pages);

    if (isWideLayout(context)) {
      return Scaffold(
        body: PaperBackground(
          child: Row(children: [
            NavigationRail(
              selectedIndex: _index,
              labelType: NavigationRailLabelType.all,
              onDestinationSelected: (i) => setState(() => _index = i),
              destinations: [
                for (final it in _items)
                  NavigationRailDestination(icon: Icon(it.$2), selectedIcon: Icon(it.$3), label: Text(it.$1)),
              ],
            ),
            const VerticalDivider(width: 1),
            Expanded(child: body),
          ]),
        ),
      );
    }
    return Scaffold(
      body: PaperBackground(child: body),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: [
          for (final it in _items)
            NavigationDestination(icon: Icon(it.$2), selectedIcon: Icon(it.$3), label: it.$1),
        ],
      ),
    );
  }
}
