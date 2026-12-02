import 'package:flutter/material.dart';

class Sp {
  static const xs = 4.0, sm = 8.0, md = 12.0, lg = 16.0, xl = 24.0, xxl = 32.0;
}

class Rad {
  static const sm = 10.0, md = 16.0, lg = 24.0;
}

class AppColors {
  static const paper = Color(0xFFFBF5E6);
  static const paperDark = Color(0xFF1F1C18);
  static const card = Color(0xFFFFFCF4);
  static const cardDark = Color(0xFF2B2722);
  static const ink = Color(0xFF2F2A24);
  static const inkDark = Color(0xFFF2EBDD);
  static const line = Color(0xFFE6DCC3);
  static const lineDark = Color(0xFF3E382F);

  static const tomato = Color(0xFFE76F51);
  static const teal = Color(0xFF2A9D8F);
  static const mustard = Color(0xFFE9B949);
  static const plum = Color(0xFF8E6BBF);
  static const sky = Color(0xFF4F9DDE);
  static const pink = Color(0xFFE5668D);
  static const leaf = Color(0xFF58A55C);

  // semantic
  static const success = leaf;
  static const warning = mustard;
  static const danger = Color(0xFFD65A5A);
}

TextStyle displayStyle(BuildContext context, {double size = 28, Color? color}) => TextStyle(
      fontFamily: 'Segoe Print',
      fontFamilyFallback: const ['Bradley Hand', 'Marker Felt', 'Comic Sans MS', 'cursive'],
      fontSize: size,
      fontWeight: FontWeight.w700,
      color: color ?? Theme.of(context).colorScheme.onSurface,
    );

class AppTheme {
  static ThemeData build(Brightness b) {
    final dark = b == Brightness.dark;
    final base = ColorScheme.fromSeed(seedColor: AppColors.tomato, brightness: b);
    final cs = base.copyWith(
      primary: AppColors.tomato,
      secondary: AppColors.teal,
      tertiary: AppColors.mustard,
      surface: dark ? AppColors.cardDark : AppColors.card,
      onSurface: dark ? AppColors.inkDark : AppColors.ink,
      outlineVariant: dark ? AppColors.lineDark : AppColors.line,
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: cs,
      scaffoldBackgroundColor: dark ? AppColors.paperDark : AppColors.paper,
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        foregroundColor: cs.onSurface,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: cs.surface,
        indicatorColor: cs.primary.withOpacity(0.18),
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: cs.surface,
        indicatorColor: cs.primary.withOpacity(0.18),
      ),
      chipTheme: ChipThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        side: BorderSide(color: cs.outlineVariant),
      ),
      inputDecorationTheme: InputDecorationTheme(
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(Rad.sm)),
        filled: true,
        fillColor: cs.surface,
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: AppColors.tomato,
        foregroundColor: Colors.white,
      ),
    );
  }
}
