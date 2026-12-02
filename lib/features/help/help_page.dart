import 'package:flutter/material.dart';
import '../../core/responsive.dart';
import '../../core/theme.dart';
import '../../widgets/paper.dart';

const _help = <String, List<String>>{
  'Basics': [
    '📒 RxAgenda is your personal agenda notebook. Everything stays on this device.',
    'Today shows your day. Tomorrow, This Week and This Month are views built from the same data.',
    'Agenda has the Calendar (tap any day to open it), Habits and one global To-Do list.',
    'Book holds Notes, Dreams and Diary (with a 0-10 mood). Write in Markdown, read it as a page.',
    'Open the ☰ menu for Stats, Achievements, Settings and Help.',
    'Loop: plan → check off → close the day → earn 💎 → grow your garden.',
  ],
  'Habits': [
    'Habits are yes/no items. Each belongs to one of five fixed routines.',
    'Schedule them daily, on weekdays, or on days of the month (day 31 becomes the last day of short months).',
    'Stars 1-5 are the scoring weight: big habits move your grade more.',
    'Score = stars done ÷ stars scheduled. Grades go from A+ to F. Every day gets one; tomorrow is a fresh page.',
    'You can complete past days from a habit\'s calendar or the day\'s page. Grades and streaks recalculate.',
    'Day streak counts days graded C or better.',
    'Deleting a habit also deletes its history, after you confirm.',
  ],
  'Diamonds': [
    '💎 are earned only when a day is closed.',
    'After 03:00 the previous day can be closed. Today can never be closed early.',
    'Rewards: A+ 120, A 100, B 75, C 50, D 30, E 15, F 5. Perfect days and streak milestones add small bonuses.',
    'You can edit a day until you close it. Later edits can change grades and stats, but never Diamonds already awarded.',
  ],
  'Garden': [
    '🌳 The garden is a 100×100 grid. Buy in the Shop, then place from Inventory or the Place button.',
    'Items are 1×1, 2×2 or 3×3 and cannot overlap. Once placed, they cannot be moved — sell and re-place instead.',
    'The shop changes daily: prices move, stock resets, some items sell out.',
    'Selling returns 90% of today\'s shop price, for inventory items and placed objects.',
    'Pan with one finger or the mouse, zoom with pinch or the +/- buttons.',
  ],
  'Achievements': [
    '🏆 Achievements have four levels: Bronze, Silver, Gold and Diamond.',
    'They track habits, streaks, tasks, journal entries, the garden and the economy.',
    '"Almost there" shows what you are closest to unlocking next.',
    'Progress is recalculated from your data, so retroactive edits can move it.',
  ],
  'Backup': [
    '💾 Settings → Export data saves everything to a JSON file. Do this regularly.',
    'Import replaces ALL current data. The file is fully checked first; if it is invalid nothing changes.',
    'There is no account or cloud sync, so a backup is the only way to move data between devices.',
  ],
};

class HelpPage extends StatelessWidget {
  const HelpPage({super.key});

  @override
  Widget build(BuildContext context) => DefaultTabController(
        length: _help.length,
        child: Scaffold(
          appBar: AppBar(title: const Text('Help ❓'), bottom: TabBar(isScrollable: true, tabs: [for (final k in _help.keys) Tab(text: k)])),
          body: PaperBackground(
            child: ContentWidth(
              child: TabBarView(children: [
                for (final lines in _help.values)
                  ListView(padding: const EdgeInsets.all(Sp.lg), children: [
                    for (final l in lines) PaperCard(child: Text(l, style: const TextStyle(fontSize: 15, height: 1.4))),
                  ]),
              ]),
            ),
          ),
        ),
      );
}
