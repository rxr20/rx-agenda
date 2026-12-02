import 'package:flutter/material.dart';
import '../core/theme.dart';
import '../features/achievements/achievements_page.dart';
import '../features/help/help_page.dart';
import '../features/settings/settings_page.dart';
import '../features/stats/stats_page.dart';

class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key});

  void _open(BuildContext context, Widget page) {
    Navigator.pop(context);
    Navigator.push(context, MaterialPageRoute(builder: (_) => page));
  }

  @override
  Widget build(BuildContext context) => Drawer(
        child: SafeArea(
          child: ListView(children: [
            Padding(
              padding: const EdgeInsets.all(Sp.xl),
              child: Text('RxAgenda 📒', style: displayStyle(context, size: 30)),
            ),
            ListTile(leading: const Icon(Icons.insights), title: const Text('Stats'), onTap: () => _open(context, const StatsPage())),
            ListTile(
                leading: const Icon(Icons.emoji_events_outlined),
                title: const Text('Achievements'),
                onTap: () => _open(context, const AchievementsPage())),
            ListTile(leading: const Icon(Icons.settings_outlined), title: const Text('Settings'), onTap: () => _open(context, const SettingsPage())),
            ListTile(leading: const Icon(Icons.help_outline), title: const Text('Help'), onTap: () => _open(context, const HelpPage())),
          ]),
        ),
      );
}
