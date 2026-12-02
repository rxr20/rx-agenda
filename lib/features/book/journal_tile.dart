import 'package:flutter/material.dart';
import '../../core/date_utils.dart';
import '../../core/theme.dart';
import '../../models/journal_entry.dart';
import '../../widgets/paper.dart';
import '../../widgets/small_widgets.dart';
import 'journal_editor.dart';

String _snippet(String md) {
  final plain = md.replaceAll(RegExp(r'[#*_`>\-\[\]]'), '').replaceAll('\n', ' ').trim();
  return plain;
}

class JournalTile extends StatelessWidget {
  const JournalTile({super.key, required this.entry, this.showDate = true});
  final JournalEntry entry;
  final bool showDate;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final title = entry.title.isEmpty ? '(untitled)' : entry.title;
    return PaperCard(
      margin: const EdgeInsets.only(bottom: Sp.sm),
      onTap: () => openJournalEditor(context, entry.kind, entry: entry),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(entry.mood != null ? moodEmojis[entry.mood!.clamp(0, 10)] : entry.kind.emoji, style: const TextStyle(fontSize: 26)),
        const SizedBox(width: Sp.md),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: displayStyle(context, size: 18)),
            if (showDate) Text(fmtFull(parseKey(entry.date)), style: TextStyle(fontSize: 12, color: cs.onSurface.withOpacity(0.6))),
            if (entry.markdown.trim().isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(_snippet(entry.markdown), maxLines: 2, overflow: TextOverflow.ellipsis),
              ),
            if (entry.tags.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Wrap(spacing: 6, runSpacing: 4, children: [
                  for (var i = 0; i < entry.tags.length; i++)
                    TagChip('#${entry.tags[i]}',
                        color: [AppColors.teal, AppColors.pink, AppColors.sky, AppColors.plum, AppColors.mustard][i % 5]),
                ]),
              ),
          ]),
        ),
      ]),
    );
  }
}
