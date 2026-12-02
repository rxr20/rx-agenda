import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:file_picker/file_picker.dart';
import '../../app/app_state.dart';
import '../../core/date_utils.dart';
import '../../database/app_database.dart';
import '../../database/backup.dart';

/// File-system side of backup/import. Parsing/validation lives in database/backup.dart.
class BackupService {
  /// Returns true if a file was saved.
  static Future<bool> export(AppState s) async {
    final text = buildBackupJson(await s.exportRaw());
    final name = 'rxagenda_backup_${dateKey(DateTime.now())}.json';
    final mobile = Platform.isAndroid || Platform.isIOS;
    final path = await FilePicker.platform.saveFile(
      dialogTitle: 'Save RxAgenda backup',
      fileName: name,
      type: FileType.custom,
      allowedExtensions: ['json'],
      bytes: mobile ? Uint8List.fromList(utf8.encode(text)) : null,
    );
    if (path == null) return false;
    if (!mobile) await File(path).writeAsString(text);
    return true;
  }

  /// Lets the user pick a file and returns its validated data, or null if cancelled.
  /// Throws FormatException (short message) when the backup is invalid.
  static Future<RawData?> pickAndValidate(DateTime today) async {
    final res = await FilePicker.platform.pickFiles(type: FileType.custom, allowedExtensions: ['json'], withData: true);
    if (res == null || res.files.isEmpty) return null;
    final f = res.files.single;
    final bytes = f.bytes ?? (f.path != null ? await File(f.path!).readAsBytes() : null);
    if (bytes == null) throw const FormatException('Could not read the file.');
    return parseBackup(utf8.decode(bytes, allowMalformed: false), today: today);
  }
}
