import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/theme.dart';
import 'app_shell.dart';
import 'app_state.dart';

class RxAgendaApp extends StatelessWidget {
  const RxAgendaApp({super.key});

  @override
  Widget build(BuildContext context) {
    final mode = context.select<AppState, String>((s) => s.settings.themeMode);
    return MaterialApp(
      title: 'RxAgenda',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.build(Brightness.light),
      darkTheme: AppTheme.build(Brightness.dark),
      themeMode: const {'light': ThemeMode.light, 'dark': ThemeMode.dark}[mode] ?? ThemeMode.system,
      home: const AppShell(),
    );
  }
}
