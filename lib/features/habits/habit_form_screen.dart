import 'package:characters/characters.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../app/app_state.dart';
import '../../app/habit_actions.dart';
import '../../core/date_utils.dart';
import '../../core/ids.dart';
import '../../core/responsive.dart';
import '../../core/theme.dart';
import '../../data/emoji_presets.dart';
import '../../logic/schedule.dart';
import '../../models/habit.dart';
import '../../models/routine.dart';
import '../../widgets/paper.dart';
import '../../widgets/small_widgets.dart';

class HabitFormScreen extends StatefulWidget {
  const HabitFormScreen({super.key, this.habit});
  final Habit? habit;

  @override
  State<HabitFormScreen> createState() => _HabitFormScreenState();
}

class _HabitFormScreenState extends State<HabitFormScreen> {
  late final TextEditingController _name = TextEditingController(text: widget.habit?.name ?? '');
  late String _emoji = widget.habit?.emoji ?? '💧';
  late String _routine = widget.habit?.routineId ?? routines.first.id;
  late int _stars = widget.habit?.stars ?? 3;
  late ScheduleType _type = widget.habit?.scheduleType ?? ScheduleType.daily;
  late Set<int> _days = {...?widget.habit?.days};
  late DateTime _start = widget.habit?.start ?? DateTime.now();
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _pickEmoji() async {
    final custom = TextEditingController();
    final picked = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Pick an icon'),
        content: SizedBox(
          width: 320,
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Wrap(spacing: 6, runSpacing: 6, children: [
              for (final e in habitEmojis)
                InkWell(onTap: () => Navigator.pop(ctx, e), child: Padding(padding: const EdgeInsets.all(6), child: Text(e, style: const TextStyle(fontSize: 26)))),
            ]),
            const SizedBox(height: Sp.md),
            TextField(controller: custom, decoration: const InputDecoration(labelText: 'Or type any emoji'), onSubmitted: (v) => Navigator.pop(ctx, v.trim())),
          ]),
        ),
      ),
    );
    custom.dispose();
    if (picked != null && picked.isNotEmpty) setState(() => _emoji = picked.characters.first);
  }

  Future<void> _pickStart() async {
    final d = await showDatePicker(context: context, initialDate: _start, firstDate: DateTime(2000), lastDate: DateTime(2100));
    if (d != null) setState(() => _start = d);
  }

  void _save() {
    final name = _name.text.trim();
    if (name.isEmpty) return setState(() => _error = 'Give your habit a name.');
    if (_type != ScheduleType.daily && _days.isEmpty) {
      return setState(() => _error = _type == ScheduleType.weekly ? 'Pick at least one weekday.' : 'Pick at least one day of the month.');
    }
    final days = _type == ScheduleType.daily ? <int>[] : (_days.toList()..sort());
    final s = context.read<AppState>();
    final old = widget.habit;
    s.saveHabit(Habit(
      id: old?.id ?? newId(),
      name: name,
      emoji: _emoji,
      routineId: _routine,
      stars: _stars,
      scheduleType: _type,
      days: days,
      startDate: dateKey(_start),
      createdAt: old?.createdAt ?? DateTime.now(),
    ));
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.habit == null ? 'New habit' : 'Edit habit'), actions: [
        TextButton(onPressed: _save, child: const Text('Save')),
      ]),
      body: PaperBackground(
        child: ContentWidth(
          child: ListView(padding: const EdgeInsets.all(Sp.lg), children: [
            Row(children: [
              InkWell(
                onTap: _pickEmoji,
                borderRadius: BorderRadius.circular(Rad.md),
                child: Container(
                  width: 60,
                  height: 60,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(border: Border.all(color: Theme.of(context).colorScheme.outlineVariant), borderRadius: BorderRadius.circular(Rad.md)),
                  child: Text(_emoji, style: const TextStyle(fontSize: 30)),
                ),
              ),
              const SizedBox(width: Sp.md),
              Expanded(child: TextField(controller: _name, textCapitalization: TextCapitalization.sentences, decoration: const InputDecoration(labelText: 'Habit name'))),
            ]),
            if (_error != null) Padding(padding: const EdgeInsets.only(top: 8), child: Text(_error!, style: const TextStyle(color: AppColors.danger))),
            const SectionTitle('Routine'),
            Wrap(spacing: 8, runSpacing: 4, children: [
              for (final r in routines)
                ChoiceChip(label: Text('${r.emoji} ${r.name}'), selected: _routine == r.id, selectedColor: r.color.withOpacity(0.3), onSelected: (_) => setState(() => _routine = r.id)),
            ]),
            const SectionTitle('Stars (scoring weight)'),
            Row(children: [
              for (var i = 1; i <= 5; i++)
                IconButton(
                  onPressed: () => setState(() => _stars = i),
                  icon: Icon(i <= _stars ? Icons.star_rounded : Icons.star_outline_rounded, color: AppColors.mustard, size: 34),
                ),
              Text(starLabels[_stars], style: const TextStyle(fontWeight: FontWeight.w600)),
            ]),
            const SectionTitle('Schedule'),
            SegmentedButton<ScheduleType>(
              segments: const [
                ButtonSegment(value: ScheduleType.daily, label: Text('Daily')),
                ButtonSegment(value: ScheduleType.weekly, label: Text('Weekly')),
                ButtonSegment(value: ScheduleType.monthly, label: Text('Monthly')),
              ],
              selected: {_type},
              onSelectionChanged: (v) => setState(() {
                _type = v.first;
                _days = {};
              }),
            ),
            const SizedBox(height: Sp.md),
            if (_type == ScheduleType.weekly)
              Wrap(spacing: 6, children: [
                for (var d = 1; d <= 7; d++)
                  FilterChip(label: Text(weekdayShort[d - 1]), selected: _days.contains(d), onSelected: (v) => setState(() => v ? _days.add(d) : _days.remove(d))),
              ]),
            if (_type == ScheduleType.monthly) ...[
              Wrap(spacing: 4, runSpacing: 4, children: [
                for (var d = 1; d <= 31; d++)
                  FilterChip(
                    visualDensity: VisualDensity.compact,
                    label: Text('$d'),
                    selected: _days.contains(d),
                    onSelected: (v) => setState(() => v ? _days.add(d) : _days.remove(d)),
                  ),
              ]),
              const Padding(padding: EdgeInsets.only(top: 6), child: Text('Days that don\'t exist in a month use its last day.', style: TextStyle(fontSize: 12))),
            ],
            const SectionTitle('Start date'),
            Align(alignment: Alignment.centerLeft, child: OutlinedButton.icon(onPressed: _pickStart, icon: const Icon(Icons.event), label: Text(fmtFull(_start)))),
          ]),
        ),
      ),
    );
  }
}
