import 'package:flutter/material.dart';
import 'app_colors.dart';

abstract class AppTextStyles {
  static const String _fontFamily = 'Poppins';

  static const TextStyle heading1 = TextStyle(
    fontFamily: _fontFamily,
    fontSize: 32,
    fontWeight: FontWeight.bold,
  );

  static const TextStyle heading2 = TextStyle(
    fontFamily: _fontFamily,
    fontSize: 24,
    fontWeight: FontWeight.bold,
  );

  static const TextStyle heading3 = TextStyle(
    fontFamily: _fontFamily,
    fontSize: 20,
    fontWeight: FontWeight.w600,
  );

  static const TextStyle subtitle = TextStyle(
    fontFamily: _fontFamily,
    fontSize: 16,
    fontWeight: FontWeight.w500,
  );

  static const TextStyle body = TextStyle(
    fontFamily: _fontFamily,
    fontSize: 14,
    fontWeight: FontWeight.normal,
  );

  static const TextStyle caption = TextStyle(
    fontFamily: _fontFamily,
    fontSize: 12,
    fontWeight: FontWeight.normal,
  );

  static const TextStyle button = TextStyle(
    fontFamily: _fontFamily,
    fontSize: 16,
    fontWeight: FontWeight.w600,
  );

  static TextTheme get lightTextTheme => TextTheme(
        displayLarge: heading1.copyWith(color: AppColors.textPrimaryLight),
        displayMedium: heading2.copyWith(color: AppColors.textPrimaryLight),
        displaySmall: heading3.copyWith(color: AppColors.textPrimaryLight),
        titleLarge: subtitle.copyWith(color: AppColors.textPrimaryLight),
        titleMedium: body.copyWith(color: AppColors.textPrimaryLight),
        bodyLarge: body.copyWith(color: AppColors.textPrimaryLight),
        bodyMedium: body.copyWith(color: AppColors.textPrimaryLight),
        bodySmall: caption.copyWith(color: AppColors.textSecondaryLight),
        labelLarge: button.copyWith(color: Colors.white),
      );

  static TextTheme get darkTextTheme => TextTheme(
        displayLarge: heading1.copyWith(color: AppColors.textPrimaryDark),
        displayMedium: heading2.copyWith(color: AppColors.textPrimaryDark),
        displaySmall: heading3.copyWith(color: AppColors.textPrimaryDark),
        titleLarge: subtitle.copyWith(color: AppColors.textPrimaryDark),
        titleMedium: body.copyWith(color: AppColors.textPrimaryDark),
        bodyLarge: body.copyWith(color: AppColors.textPrimaryDark),
        bodyMedium: body.copyWith(color: AppColors.textPrimaryDark),
        bodySmall: caption.copyWith(color: AppColors.textSecondaryDark),
        labelLarge: button.copyWith(color: Colors.white),
      );
}
