import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'app/app.dart';
import 'app/app_state.dart';
import 'database/app_database.dart';
import 'database/db_init.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  initDatabaseFactory();
  final db = await AppDatabase.open();
  final state = AppState(db);
  await state.load();
  runApp(ChangeNotifierProvider.value(value: state, child: const RxAgendaApp()));
}
