import 'package:flutter/material.dart';
import 'app_colors.dart';

class AppTheme {
  AppTheme._();

  static ThemeData light() {
    const scheme = ColorScheme.light(
      primary: AppColors.slateBlueDeep,
      onPrimary: Colors.white,
      secondary: AppColors.skyPowder,
      onSecondary: AppColors.inkCharcoal,
      surface: AppColors.surfaceWarm,
      onSurface: AppColors.inkCharcoal,
      error: AppColors.alertRed,
      onError: Colors.white,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: AppColors.paperCream,
      fontFamily: 'NunitoSans',
      textTheme: const TextTheme(
        displayMedium: TextStyle(
          fontFamily: 'NunitoSans',
          fontWeight: FontWeight.w800,
          fontSize: 26,
          color: AppColors.inkCharcoal,
        ),
        headlineLarge: TextStyle(
          fontFamily: 'NunitoSans',
          fontWeight: FontWeight.w800,
          fontSize: 24,
          color: AppColors.inkCharcoal,
        ),
        headlineMedium: TextStyle(
          fontFamily: 'NunitoSans',
          fontWeight: FontWeight.w700,
          fontSize: 20,
          color: AppColors.inkCharcoal,
        ),
        titleLarge: TextStyle(
          fontFamily: 'NunitoSans',
          fontWeight: FontWeight.w700,
          fontSize: 17,
          color: AppColors.inkCharcoal,
        ),
        titleMedium: TextStyle(
          fontFamily: 'NunitoSans',
          fontWeight: FontWeight.w700,
          fontSize: 15,
          color: AppColors.inkCharcoal,
        ),
        bodyLarge: TextStyle(
          fontFamily: 'NunitoSans',
          fontWeight: FontWeight.w500,
          fontSize: 14,
          color: AppColors.inkCharcoal,
        ),
        bodyMedium: TextStyle(
          fontFamily: 'NunitoSans',
          fontWeight: FontWeight.w500,
          fontSize: 13,
          color: AppColors.inkSecondary,
        ),
        labelLarge: TextStyle(
          fontFamily: 'NunitoSans',
          fontWeight: FontWeight.w700,
          fontSize: 13,
          color: AppColors.inkCharcoal,
        ),
        labelSmall: TextStyle(
          fontFamily: 'NunitoSans',
          fontWeight: FontWeight.w700,
          fontSize: 11,
          color: AppColors.inkSecondary,
        ),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.paperCream,
        foregroundColor: AppColors.inkCharcoal,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: AppColors.paperCream,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
      ),
    );
  }
}
