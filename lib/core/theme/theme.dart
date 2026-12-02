import 'package:blog_app/core/theme/app_pallete.dart';
import 'package:flutter/material.dart';

class AppTheme {
  static OutlineInputBorder _border(Color color) => OutlineInputBorder(
        borderSide: BorderSide(color: color, width: 1.5),
        borderRadius: BorderRadius.circular(14),
      );

  static final darkThemeMode = ThemeData.dark().copyWith(
    scaffoldBackgroundColor: AppPallete.backgroundColor,
    colorScheme: const ColorScheme.dark(
      primary: AppPallete.blueColor,
      secondary: AppPallete.orangeColor,
      surface: AppPallete.surfaceDark,
      error: AppPallete.errorColor,
    ),
    textTheme: ThemeData.dark().textTheme.apply(fontFamily: 'Poppins'),
    appBarTheme: const AppBarTheme(
      backgroundColor: AppPallete.backgroundColor,
      elevation: 0,
      scrolledUnderElevation: 0,
    ),
    cardTheme: CardThemeData(
      color: AppPallete.surfaceDark,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: AppPallete.borderColor),
      ),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: AppPallete.surfaceDark,
      selectedColor: AppPallete.blueColor,
      side: const BorderSide(color: AppPallete.borderColor),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppPallete.surfaceDark,
      contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      border: _border(AppPallete.borderColor),
      enabledBorder: _border(AppPallete.borderColor),
      focusedBorder: _border(AppPallete.blueColor),
      errorBorder: _border(AppPallete.errorColor),
    ),
  );

  static final lightThemeMode = ThemeData.light().copyWith(
    scaffoldBackgroundColor: AppPallete.backgroundLight,
    colorScheme: const ColorScheme.light(
      primary: AppPallete.blueColor,
      secondary: AppPallete.orangeColor,
      surface: AppPallete.surfaceLight,
      error: AppPallete.errorColor,
      onSurface: AppPallete.textPrimaryLight,
    ),
    textTheme: ThemeData.light().textTheme.apply(
          fontFamily: 'Poppins',
          bodyColor: AppPallete.textPrimaryLight,
          displayColor: AppPallete.textPrimaryLight,
        ),
    appBarTheme: const AppBarTheme(
      backgroundColor: AppPallete.backgroundLight,
      foregroundColor: AppPallete.textPrimaryLight,
      elevation: 0,
      scrolledUnderElevation: 0,
    ),
    cardTheme: CardThemeData(
      color: AppPallete.surfaceLight,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: AppPallete.borderLight),
      ),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: AppPallete.surfaceLight,
      selectedColor: AppPallete.textPrimaryLight,
      side: const BorderSide(color: AppPallete.borderLight),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppPallete.surfaceLight,
      contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      border: _border(AppPallete.borderLight),
      enabledBorder: _border(AppPallete.borderLight),
      focusedBorder: _border(AppPallete.blueColor),
      errorBorder: _border(AppPallete.errorColor),
    ),
  );
}
