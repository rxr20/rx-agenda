import 'package:flutter/material.dart';
import '../../models/journal_entry.dart';
import '../../shared/group_scaffold.dart';
import 'journal_list.dart';

class BookPage extends StatelessWidget {
  const BookPage({super.key});

  @override
  Widget build(BuildContext context) => GroupScaffold(
        title: 'Book 📖',
        tabs: [
          GroupTab('Notes', (_) => const JournalList(kind: JournalKind.note)),
          GroupTab('Dreams', (_) => const JournalList(kind: JournalKind.dream)),
          GroupTab('Diary', (_) => const JournalList(kind: JournalKind.diary)),
        ],
      );
}
