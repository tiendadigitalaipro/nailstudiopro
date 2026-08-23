import 'package:flutter/material.dart';

/// Identidad "glam salon": fucsia sobre casi-negro, con lila como acento
/// secundario — hereda el color de marca ya usado en la web/videos de
/// Nail Studio Pro, y es distinto de BarberFlow (dorado), ZYNC (cian) y
/// Mercado Logic Pro (terracota).
class AppColors {
  static const fuchsia = Color(0xFFD63384);
  static const fuchsiaDim = Color(0xFFA0206A);
  static const lila = Color(0xFFB388FF);
  static const background = Color(0xFF0D0A0F);
  static const surface = Color(0xFF130E17);
  static const surfaceLight = Color(0xFF1A1220);
}

class AppTheme {
  static ThemeData get dark {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: AppColors.background,
      colorScheme: const ColorScheme.dark(
        primary: AppColors.fuchsia,
        secondary: AppColors.lila,
        surface: AppColors.surface,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.surface,
        foregroundColor: AppColors.fuchsia,
        elevation: 0,
        centerTitle: false,
      ),
      drawerTheme: const DrawerThemeData(
        backgroundColor: AppColors.surface,
      ),
      cardTheme: CardThemeData(
        color: AppColors.surfaceLight,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: AppColors.fuchsia,
        foregroundColor: Colors.white,
      ),
      fontFamily: 'Roboto',
    );
  }
}
