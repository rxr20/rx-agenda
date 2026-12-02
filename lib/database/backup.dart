import 'dart:convert';
import 'app_database.dart';
import 'snapshot.dart';

const backupSchemaVersion = 1;

String buildBackupJson(RawData data) => const JsonEncoder.withIndent('  ').convert({
      'schemaVersion': backupSchemaVersion,
      'exportedAt': DateTime.now().toIso8601String(),
      'data': data,
    });

/// Parses and fully validates backup text. Throws FormatException with a short message.
RawData parseBackup(String text, {required DateTime today}) {
  dynamic decoded;
  try {
    decoded = jsonDecode(text);
  } catch (_) {
    throw const FormatException('This file is not valid JSON.');
  }
  if (decoded is! Map<String, dynamic>) throw const FormatException('Not an RxAgenda backup.');
  final version = decoded['schemaVersion'];
  if (version is! int) throw const FormatException('Missing schema version.');
  if (version > backupSchemaVersion) {
    throw const FormatException('Backup comes from a newer RxAgenda version.');
  }
  final data = decoded['data'];
  if (data is! Map<String, dynamic>) throw const FormatException('Backup has no data section.');

  final raw = <String, List<Map<String, dynamic>>>{for (final c in collections) c: []};
  for (final c in collections) {
    final list = data[c];
    if (list == null) continue;
    if (list is! List) throw FormatException('Section "$c" is malformed.');
    for (final item in list) {
      if (item is! Map<String, dynamic> || item['id'] is! String) {
        throw FormatException('Section "$c" has a bad record.');
      }
      raw[c]!.add(item);
    }
  }
  DataSnapshot.fromRaw(raw, today: today); // throws if invalid
  return raw;
}
