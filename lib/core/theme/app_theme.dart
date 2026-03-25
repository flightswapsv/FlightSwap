import 'package:flutter/material.dart';

class AppColors {
  static const Color primary = Color(0xFF3B78E7);
  static const Color darkBackground = Color(0xFF000000);
  static const Color lightBackground = Color(0xFFF3F4F6);
  static const Color darkText = Colors.white;
  static const Color lightText = Color(0xFF1F2937);
  static const Color darkFieldBorder = Color(0xFFE5E7EB);
  static const Color lightFieldBorder = Color(0xFF3B78E7);
  static const Color hintDark = Color(0xFF9CA3AF);
  static const Color hintLight = Color(0xFF6B7280);
  static const Color error = Colors.red;
}

class AppTheme {
  static ThemeData get light => ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    scaffoldBackgroundColor: AppColors.lightBackground,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.primary,
      brightness: Brightness.light,
    ),
    inputDecorationTheme: InputDecorationTheme(
      hintStyle: const TextStyle(color: AppColors.hintLight),
      prefixIconColor: AppColors.hintLight,
      suffixIconColor: AppColors.hintLight,
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: AppColors.lightFieldBorder),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: AppColors.primary, width: 1.4),
      ),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
    ),
  );

  static ThemeData get dark => ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    scaffoldBackgroundColor: AppColors.darkBackground,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.primary,
      brightness: Brightness.dark,
    ),
    inputDecorationTheme: InputDecorationTheme(
      hintStyle: const TextStyle(color: AppColors.hintDark),
      prefixIconColor: AppColors.hintDark,
      suffixIconColor: AppColors.hintDark,
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: AppColors.darkFieldBorder),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: AppColors.primary, width: 1.4),
      ),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
    ),
  );
}
