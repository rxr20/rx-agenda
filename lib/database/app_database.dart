import 'dart:convert';
import 'dart:io';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';
import 'db_init.dart';

const collections = [
  'habits', 'completions', 'tasks', 'journal', 'dayRecords',
  'achievements', 'inventory', 'placements', 'shop', 'settings',
];

typedef RawData = Map<String, List<Map<String, dynamic>>>;

/// Tiny document store on SQLite: one table, (collection, id) -> JSON.
/// Keeps schema changes cheap and makes backup/import a plain copy.
class AppDatabase {
  AppDatabase._(this._db);
  final Database _db;

  static Future<AppDatabase> open() async {
    final String base;
    if (isDesktop) {
      base = (await getApplicationSupportDirectory()).path;
      await Directory(base).create(recursive: true);
    } else {
      base = await getDatabasesPath();
    }
    final db = await openDatabase(
      p.join(base, 'rxagenda.db'),
      version: 1,
      onCreate: (db, v) => db.execute(
        'CREATE TABLE docs (collection TEXT NOT NULL, id TEXT NOT NULL, json TEXT NOT NULL, '
        'PRIMARY KEY (collection, id))',
      ),
    );
    return AppDatabase._(db);
  }

  Future<RawData> loadAll() async {
    final rows = await _db.query('docs');
    final out = <String, List<Map<String, dynamic>>>{for (final c in collections) c: []};
    for (final r in rows) {
      final c = r['collection'] as String;
      (out[c] ??= []).add(jsonDecode(r['json'] as String) as Map<String, dynamic>);
    }
    return out;
  }

  Future<void> upsert(String collection, String id, Map<String, dynamic> json) => _db.insert(
        'docs',
        {'collection': collection, 'id': id, 'json': jsonEncode(json)},
        conflictAlgorithm: ConflictAlgorithm.replace,
      );

  Future<void> remove(String collection, String id) =>
      _db.delete('docs', where: 'collection = ? AND id = ?', whereArgs: [collection, id]);

  Future<void> removeMany(String collection, Iterable<String> ids) async {
    final batch = _db.batch();
    for (final id in ids) {
      batch.delete('docs', where: 'collection = ? AND id = ?', whereArgs: [collection, id]);
    }
    await batch.commit(noResult: true);
  }

  /// All-or-nothing replacement (single transaction).
  Future<void> replaceAll(RawData data) => _db.transaction((txn) async {
        await txn.delete('docs');
        final batch = txn.batch();
        data.forEach((collection, items) {
          for (final item in items) {
            batch.insert('docs', {
              'collection': collection,
              'id': item['id'] as String,
              'json': jsonEncode(item),
            });
          }
        });
        await batch.commit(noResult: true);
      });
}
