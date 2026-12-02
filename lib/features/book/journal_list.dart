import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../app/app_state.dart';
import '../../app/journal_actions.dart';
import '../../core/date_utils.dart';
import '../../core/theme.dart';
import '../../models/journal_entry.dart';
import '../../widgets/paper.dart';
import 'journal_editor.dart';
import 'journal_tile.dart';

/// One list for Notes, Dreams or Diary: tag filter + date browsing.
class JournalList extends StatefulWidget {
  const JournalList({super.key, required this.kind});
  final JournalKind kind;

  @override
  State<JournalList> createState() => _JournalListState();
}

class _JournalListState extends State<JournalList> {
  String? _tag;
  DateTime? _date;

  Future<void> _pickDate() async {
    final d = await showDatePicker(
        context: context, initialDate: _date ?? DateTime.now(), firstDate: DateTime(2000), lastDate: DateTime(2100));
    if (d != null) setState(() => _date = d);
  }

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    final tags = s.tagsOfKind(widget.kind);
    if (_tag != null && !tags.contains(_tag)) _tag = null;
    final entries = s.entriesOfKind(widget.kind, tag: _tag, date: _date == null ? null : dateKey(_date!));

    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: FloatingActionButton(
        heroTag: 'fab_${widget.kind.name}',
        onPressed: () => openJournalEditor(context, widget.kind, date: _date ?? DateTime.now()),
        child: const Icon(Icons.add),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(Sp.lg, Sp.sm, Sp.lg, 96),
        children: [
          Row(children: [
            ActionChip(
              avatar: const Icon(Icons.event, size: 18),
              label: Text(_date == null ? 'Any date' : fmtMonthDay(_date!)),
              onPressed: _pickDate,
            ),
            if (_date != null) IconButton(onPressed: () => setState(() => _date = null), icon: const Icon(Icons.close, size: 18)),
          ]),
          if (tags.isNotEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: Sp.sm),
              child: Wrap(spacing: 6, runSpacing: 4, children: [
                for (final t in tags)
                  FilterChip(label: Text('#$t'), selected: _tag == t, onSelected: (v) => setState(() => _tag = v ? t : null)),
              ]),
            ),
          const SizedBox(height: Sp.sm),
          if (entries.isEmpty)
            SizedBox(
              height: 320,
              child: EmptyState(
                emoji: widget.kind.emoji,
                title: s.entriesOfKind(widget.kind).isEmpty ? 'No ${widget.kind.plural.toLowerCase()} yet' : 'Nothing matches',
                message: s.entriesOfKind(widget.kind).isEmpty ? 'Tap + to write your first page.' : 'Try clearing the filters.',
              ),
            )
          else
            for (final e in entries) JournalTile(entry: e),
        ],
      ),
    );
  }
}
