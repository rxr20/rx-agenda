import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:provider/provider.dart';
import '../../app/app_state.dart';
import '../../app/journal_actions.dart';
import '../../core/date_utils.dart';
import '../../core/ids.dart';
import '../../core/responsive.dart';
import '../../core/theme.dart';
import '../../models/journal_entry.dart';
import '../../widgets/paper.dart';
import '../../widgets/small_widgets.dart';

Future<void> openJournalEditor(BuildContext context, JournalKind kind, {JournalEntry? entry, DateTime? date}) {
  return Navigator.push(
    context,
    MaterialPageRoute(builder: (_) => JournalEditorScreen(kind: kind, entry: entry, date: date)),
  );
}

/// Write / Read tabs. New entries open on Write; existing ones open on Read.
class JournalEditorScreen extends StatefulWidget {
  const JournalEditorScreen({super.key, required this.kind, this.entry, this.date});
  final JournalKind kind;
  final JournalEntry? entry;
  final DateTime? date;

  @override
  State<JournalEditorScreen> createState() => _JournalEditorScreenState();
}

class _JournalEditorScreenState extends State<JournalEditorScreen> {
  late final TextEditingController _title = TextEditingController(text: widget.entry?.title ?? '');
  late final TextEditingController _body = TextEditingController(text: widget.entry?.markdown ?? '');
  late final TextEditingController _tags = TextEditingController(text: widget.entry?.tags.join(', ') ?? '');
  late DateTime _date = widget.entry != null ? parseKey(widget.entry!.date) : (widget.date ?? DateTime.now());
  late int _mood = widget.entry?.mood ?? 5;
  bool _dirty = false;

  @override
  void initState() {
    super.initState();
    for (final c in [_title, _body, _tags]) {
      c.addListener(() => setState(() => _dirty = true));
    }
  }

  @override
  void dispose() {
    _title.dispose();
    _body.dispose();
    _tags.dispose();
    super.dispose();
  }

  List<String> get _tagList => _tags.text
      .split(RegExp(r'[,\s]+'))
      .map((t) => t.replaceAll('#', '').trim())
      .where((t) => t.isNotEmpty)
      .toSet()
      .toList();

  void _save() {
    final now = DateTime.now();
    final e = JournalEntry(
      id: widget.entry?.id ?? newId(),
      kind: widget.kind,
      date: dateKey(_date),
      title: _title.text.trim(),
      tags: _tagList,
      markdown: _body.text,
      mood: widget.kind == JournalKind.diary ? _mood : null,
      createdAt: widget.entry?.createdAt ?? now,
      updatedAt: now,
    );
    context.read<AppState>().saveEntry(e);
    setState(() => _dirty = false);
    Navigator.pop(context);
  }

  Future<void> _delete() async {
    final ok = await confirmDialog(context,
        title: 'Delete this ${widget.kind.label.toLowerCase()}?',
        message: 'This permanently removes "${_title.text.isEmpty ? 'untitled' : _title.text}". It cannot be undone.');
    if (ok && mounted) {
      context.read<AppState>().deleteEntry(widget.entry!.id);
      setState(() => _dirty = false);
      Navigator.pop(context);
    }
  }

  Future<void> _pickDate() async {
    final d = await showDatePicker(
        context: context, initialDate: _date, firstDate: DateTime(2000), lastDate: DateTime(2100));
    if (d != null) setState(() {
      _date = d;
      _dirty = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_dirty,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final discard = await confirmDialog(context,
            title: 'Discard changes?', message: 'You have unsaved changes.', confirmLabel: 'Discard');
        if (discard && context.mounted) {
          setState(() => _dirty = false);
          Navigator.pop(context);
        }
      },
      child: DefaultTabController(
        length: 2,
        initialIndex: widget.entry == null ? 0 : 1,
        child: Scaffold(
          appBar: AppBar(
            title: Text('${widget.kind.emoji} ${widget.entry == null ? 'New' : 'Edit'} ${widget.kind.label.toLowerCase()}'),
            actions: [
              if (widget.entry != null) IconButton(onPressed: _delete, icon: const Icon(Icons.delete_outline)),
              IconButton(onPressed: _save, icon: const Icon(Icons.check)),
            ],
            bottom: const TabBar(tabs: [Tab(text: 'Write'), Tab(text: 'Read')]),
          ),
          body: ContentWidth(child: TabBarView(children: [_write(context), _read(context)])),
        ),
      ),
    );
  }

  Widget _write(BuildContext context) => ListView(padding: const EdgeInsets.all(Sp.lg), children: [
        TextField(controller: _title, decoration: const InputDecoration(labelText: 'Title'), textCapitalization: TextCapitalization.sentences),
        const SizedBox(height: Sp.md),
        Row(children: [
          OutlinedButton.icon(onPressed: _pickDate, icon: const Icon(Icons.event), label: Text(fmtFull(_date))),
        ]),
        const SizedBox(height: Sp.md),
        TextField(controller: _tags, decoration: const InputDecoration(labelText: 'Tags (comma separated)', prefixText: '# ')),
        if (widget.kind == JournalKind.diary) ...[
          const SizedBox(height: Sp.lg),
          Text('Mood: ${moodEmojis[_mood]}  $_mood / 10', style: const TextStyle(fontWeight: FontWeight.w600)),
          Row(children: [
            const Text('😡'),
            Expanded(
              child: Slider(
                value: _mood.toDouble(),
                min: 0,
                max: 10,
                divisions: 10,
                label: '$_mood',
                onChanged: (v) => setState(() {
                  _mood = v.round();
                  _dirty = true;
                }),
              ),
            ),
            const Text('😊'),
          ]),
        ],
        const SizedBox(height: Sp.md),
        TextField(
          controller: _body,
          minLines: 12,
          maxLines: null,
          keyboardType: TextInputType.multiline,
          decoration: const InputDecoration(labelText: 'Write in Markdown…', alignLabelWithHint: true),
        ),
      ]);

  /// Notebook-page look: ruled paper, handwritten title.
  Widget _read(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return ListView(padding: const EdgeInsets.all(Sp.lg), children: [
      PaperCard(
        padding: const EdgeInsets.fromLTRB(Sp.xl, Sp.xl, Sp.xl, Sp.xl),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(fmtFull(_date).toUpperCase(), style: TextStyle(fontSize: 12, letterSpacing: 1.2, color: cs.onSurface.withOpacity(0.6))),
          const SizedBox(height: 6),
          Text(_title.text.isEmpty ? 'Untitled' : _title.text, style: displayStyle(context, size: 30)),
          if (widget.kind == JournalKind.diary) Padding(padding: const EdgeInsets.only(top: 6), child: Text('${moodEmojis[_mood]}  mood $_mood/10')),
          if (_tagList.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Wrap(spacing: 6, children: [for (final t in _tagList) TagChip('#$t', color: AppColors.teal)]),
            ),
          const Divider(height: Sp.xl),
          if (_body.text.trim().isEmpty)
            Text('Nothing written yet.', style: TextStyle(color: cs.onSurface.withOpacity(0.5)))
          else
            MarkdownBody(
              data: _body.text,
              styleSheet: MarkdownStyleSheet.fromTheme(Theme.of(context)).copyWith(
                p: const TextStyle(fontSize: 16, height: 1.7),
                h1: displayStyle(context, size: 26),
                h2: displayStyle(context, size: 22),
                h3: displayStyle(context, size: 19),
                blockquoteDecoration: BoxDecoration(
                  color: AppColors.mustard.withOpacity(0.12),
                  border: const Border(left: BorderSide(color: AppColors.mustard, width: 4)),
                ),
              ),
            ),
        ]),
      ),
    ]);
  }
}
