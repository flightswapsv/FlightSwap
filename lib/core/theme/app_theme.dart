import 'package:flutter/material.dart';

class AppColors {
  static const Color primary = Color(0xFF3B78E7);
  static const Color primaryDark = Color(0xFF2B6DD3);
  static const Color primaryTab = Color(0xFF2F6FD8);
  static const Color swapAccent = Color(0xFFFF8A1F);
  static const Color matchAccent = Color(0xFF00C4FF);
  static const Color success = Color(0xFF34C759);
  static const Color fieldFill = Color(0xFF1E283E);
  static const Color darkBackground = Color(0xFF000000);
  static const Color starryTop = Color(0xFF02040A);
  static const Color starryMid = Color(0xFF080F25);
  static const Color starryBottom = Color(0xFF0C1635);
  static const Color lightBackground = Color(0xFFF3F4F6);
  static const Color darkText = Colors.white;
  static const Color lightText = Color(0xFF1F2937);
  static const Color darkFieldBorder = Color(0xFFE5E7EB);
  static const Color lightFieldBorder = Color(0xFF3B78E7);
  static const Color hintDark = Color(0xFF9CA3AF);
  static const Color hintLight = Color(0xFF6B7280);
  static const Color error = Colors.red;
  static const Color navInactive = Color(0x99FFFFFF);
  static const Color cardBorder = Color(0xFF558ADC);
  static const Color dividerDark = Color(0xFF353535);
}

class AppTheme {
  static ThemeData get light => ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    scaffoldBackgroundColor: Colors.transparent,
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
    scaffoldBackgroundColor: Colors.transparent,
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
