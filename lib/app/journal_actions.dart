import '../models/journal_entry.dart';
import 'app_state.dart';

extension JournalActions on AppState {
  void saveEntry(JournalEntry e) {
    final i = journal.indexWhere((x) => x.id == e.id);
    final list = [...journal];
    if (i < 0) {
      list.add(e);
    } else {
      list[i] = e;
    }
    journal = list;
    saveDoc('journal', e.id, e.toJson());
    changed();
  }

  void deleteEntry(String id) {
    journal = journal.where((e) => e.id != id).toList();
    removeDoc('journal', id);
    changed();
  }

  List<JournalEntry> entriesOfKind(JournalKind kind, {String? tag, String? date}) {
    final list = journal
        .where((e) => e.kind == kind && (tag == null || e.tags.contains(tag)) && (date == null || e.date == date))
        .toList();
    list.sort((a, b) {
      final c = b.date.compareTo(a.date);
      return c != 0 ? c : b.updatedAt.compareTo(a.updatedAt);
    });
    return list;
  }

  List<String> tagsOfKind(JournalKind kind) {
    final set = <String>{};
    for (final e in journal.where((e) => e.kind == kind)) {
      set.addAll(e.tags);
    }
    return set.toList()..sort();
  }
}
