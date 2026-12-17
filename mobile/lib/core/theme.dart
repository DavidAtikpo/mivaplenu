import 'package:flutter/material.dart';

/// Couleurs relevées sur le logo : marine, vert de l'auvent, or.
class AppColors {
  static const navy = Color(0xFF03285D);
  static const navyDark = Color(0xFF002454);
  static const green = Color(0xFF018F21);
  static const greenDeep = Color(0xFF006018);
  static const gold = Color(0xFFFCB400);
  static const goldBright = Color(0xFFFEC803);
  static const canvas = Color(0xFFFFFFFF);
  static const card = Color(0xFFFFF8E8);
  static const ink = navy;
  static const line = Color(0xFFF3D98A);
}

ThemeData buildTheme() {
  const scheme = ColorScheme(
    brightness: Brightness.light,
    primary: AppColors.navy,
    onPrimary: Colors.white,
    secondary: AppColors.green,
    onSecondary: Colors.white,
    tertiary: AppColors.gold,
    onTertiary: AppColors.navy,
    error: AppColors.navyDark,
    onError: Colors.white,
    surface: AppColors.canvas,
    onSurface: AppColors.navy,
  );
  final base = ThemeData(
    useMaterial3: true,
    scaffoldBackgroundColor: AppColors.canvas,
    colorScheme: scheme,
  );
  return base.copyWith(
    textTheme: base.textTheme.apply(
      bodyColor: AppColors.ink,
      displayColor: AppColors.ink,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.canvas,
      foregroundColor: AppColors.navy,
      elevation: 0,
      scrolledUnderElevation: 0,
    ),
    progressIndicatorTheme: const ProgressIndicatorThemeData(color: AppColors.green),
    inputDecorationTheme: const InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      labelStyle: TextStyle(color: AppColors.navy),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(12)),
        borderSide: BorderSide(color: AppColors.line),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(12)),
        borderSide: BorderSide(color: AppColors.line),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(12)),
        borderSide: BorderSide(color: AppColors.green, width: 2),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.green,
        foregroundColor: Colors.white,
        minimumSize: const Size.fromHeight(52),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.navy,
        side: const BorderSide(color: AppColors.navy, width: 1.4),
        minimumSize: const Size.fromHeight(52),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(foregroundColor: AppColors.greenDeep),
    ),
    chipTheme: base.chipTheme.copyWith(
      selectedColor: AppColors.gold,
      checkmarkColor: AppColors.navy,
      side: const BorderSide(color: AppColors.line),
      labelStyle: const TextStyle(color: AppColors.navy),
    ),
  );
}
