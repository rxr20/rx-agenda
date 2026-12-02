import 'dart:io';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// Android uses the native sqflite plugin; Windows/Linux/macOS use FFI.
void initDatabaseFactory() {
  if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  }
}

bool get isDesktop => Platform.isWindows || Platform.isLinux || Platform.isMacOS;
