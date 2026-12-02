enum JournalKind { note, dream, diary }

extension JournalKindX on JournalKind {
  String get label => const {JournalKind.note: 'Note', JournalKind.dream: 'Dream', JournalKind.diary: 'Diary'}[this]!;
  String get plural => const {JournalKind.note: 'Notes', JournalKind.dream: 'Dreams', JournalKind.diary: 'Diary'}[this]!;
  String get emoji => const {JournalKind.note: '📝', JournalKind.dream: '🌙', JournalKind.diary: '📔'}[this]!;
}

const moodEmojis = ['😡', '😠', '😣', '😞', '😕', '😐', '🙂', '😊', '😄', '😁', '🥳'];

/// Notes, dreams and diary entries share one model. Mood is only used by diary.
class JournalEntry {
  const JournalEntry({
    required this.id,
    required this.kind,
    required this.date,
    required this.title,
    required this.tags,
    required this.markdown,
    this.mood,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final JournalKind kind;
  final String date; // yyyy-MM-dd
  final String title;
  final List<String> tags;
  final String markdown;
  final int? mood; // 0-10 (diary)
  final DateTime createdAt;
  final DateTime updatedAt;

  Map<String, dynamic> toJson() => {
        'id': id,
        'kind': kind.name,
        'date': date,
        'title': title,
        'tags': tags,
        'markdown': markdown,
        'mood': mood,
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
      };

  factory JournalEntry.fromJson(Map<String, dynamic> j) => JournalEntry(
        id: j['id'] as String,
        kind: JournalKind.values.byName(j['kind'] as String),
        date: j['date'] as String,
        title: j['title'] as String,
        tags: (j['tags'] as List).map((e) => e as String).toList(),
        markdown: j['markdown'] as String,
        mood: j['mood'] as int?,
        createdAt: DateTime.parse(j['createdAt'] as String),
        updatedAt: DateTime.parse(j['updatedAt'] as String),
      );
}
