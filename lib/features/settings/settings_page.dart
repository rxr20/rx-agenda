import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../app/app_state.dart';
import '../../core/responsive.dart';
import '../../core/theme.dart';
import '../../widgets/paper.dart';
import '../../widgets/small_widgets.dart';
import '../help/help_page.dart';
import 'backup_service.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  Future<void> _export(BuildContext context, AppState s) async {
    try {
      final ok = await BackupService.export(s);
      if (context.mounted && ok) showSnack(context, 'Backup saved ✅');
    } catch (e) {
      if (context.mounted) showSnack(context, 'Export failed: $e');
    }
  }

  Future<void> _import(BuildContext context, AppState s) async {
    try {
      final data = await BackupService.pickAndValidate(s.today);
      if (data == null || !context.mounted) return;
      final ok = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('⚠️ WARNING'),
          content: const Text('Importing this backup will overwrite ALL RxAgenda data.\n\nThis cannot be undone.'),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
            FilledButton(style: FilledButton.styleFrom(backgroundColor: AppColors.danger), onPressed: () => Navigator.pop(ctx, true), child: const Text('Import & Overwrite')),
          ],
        ),
      );
      if (ok != true) return;
      await s.replaceAllData(data);
      if (context.mounted) showSnack(context, 'Backup imported ✅');
    } on FormatException catch (e) {
      if (context.mounted) showSnack(context, 'Import failed: ${e.message} Your data was not changed.');
    } catch (_) {
      if (context.mounted) showSnack(context, 'Import failed. Your data was not changed.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    final st = s.settings;
    void update(void Function() apply) {
      apply();
      s.changedLight();
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Settings ⚙️')),
      body: PaperBackground(
        child: ContentWidth(
          child: ListView(padding: const EdgeInsets.all(Sp.lg), children: [
            const SectionTitle('Appearance'),
            PaperCard(
              child: SegmentedButton<String>(
                segments: const [
                  ButtonSegment(value: 'system', label: Text('System')),
                  ButtonSegment(value: 'light', label: Text('Light')),
                  ButtonSegment(value: 'dark', label: Text('Dark')),
                ],
                selected: {st.themeMode},
                onSelectionChanged: (v) => update(() => s.saveSettings(st.copyWith(themeMode: v.first))),
              ),
            ),
            const SectionTitle('Reminders'),
            PaperCard(
              padding: EdgeInsets.zero,
              child: Column(children: [
                SwitchListTile(title: const Text('Habit reminder'), subtitle: Text('Daily at ${st.habitReminderTime}'), value: st.remindHabits, onChanged: (v) => update(() => s.saveSettings(st.copyWith(remindHabits: v)))),
                SwitchListTile(title: const Text('Task reminder'), value: st.remindTasks, onChanged: (v) => update(() => s.saveSettings(st.copyWith(remindTasks: v)))),
                SwitchListTile(title: const Text('Day review / close reminder'), subtitle: Text('Daily at ${st.closeReminderTime}'), value: st.remindClose, onChanged: (v) => update(() => s.saveSettings(st.copyWith(remindClose: v)))),
                const Padding(
                  padding: EdgeInsets.fromLTRB(16, 0, 16, 12),
                  child: Text('Preferences are saved. Delivery of system notifications is not wired up yet in this build.', style: TextStyle(fontSize: 12)),
                ),
              ]),
            ),
            const SectionTitle('Backup'),
            PaperCard(
              padding: EdgeInsets.zero,
              child: Column(children: [
                ListTile(leading: const Icon(Icons.upload_file), title: const Text('Export data'), subtitle: const Text('Save everything as a JSON file'), onTap: () => _export(context, s)),
                ListTile(leading: const Icon(Icons.download), title: const Text('Import data'), subtitle: const Text('Replace all data from a backup'), onTap: () => _import(context, s)),
              ]),
            ),
            const SectionTitle('About'),
            PaperCard(
              padding: EdgeInsets.zero,
              child: Column(children: [
                ListTile(leading: const Icon(Icons.help_outline), title: const Text('Help'), onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const HelpPage()))),
                const ListTile(leading: Icon(Icons.info_outline), title: Text('RxAgenda 1.0.0'), subtitle: Text('Local-first. No account, no cloud. Your data stays on this device.')),
              ]),
            ),
          ]),
        ),
      ),
    );
  }
}
