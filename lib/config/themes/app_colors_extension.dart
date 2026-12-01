import 'package:flutter/material.dart';
import 'package:eba_client/core/utils/app_colors.dart';

@immutable
class AppColorsExtension extends ThemeExtension<AppColorsExtension> {
  const AppColorsExtension({
    required this.primary,
    required this.secondary,
    required this.background,
    required this.background2,
    required this.surface,
    required this.cardColor,
    required this.borderColor,
    required this.textPrimary,
    required this.textSecondary,
    required this.error,
    required this.black,
    required this.fixedPrimary,
  });

  final Color primary;
  final Color secondary;
  final Color background;
  final Color background2;
  final Color surface;
  final Color cardColor;
  final Color borderColor;
  final Color textPrimary;
  final Color textSecondary;
  final Color error;
  final Color black;
  final Color fixedPrimary;

  static const light = AppColorsExtension(
    primary: AppColors.primary,
    secondary: AppColors.secondPrimary,
    background: AppColors.background,
    background2: AppColors.background,
    surface: Color(0xFFFFFFFF),
    cardColor: Color(0xFFFFFFFF),
    borderColor: AppColors.border,
    textPrimary: AppColors.ink,
    textSecondary: AppColors.muted,
    error: AppColors.error,
    black: AppColors.ink,
    fixedPrimary: AppColors.primary49,
  );

  static const dark = AppColorsExtension(
    primary: Color(0xFFffffff),
    secondary: AppColors.secondPrimary,
    background: AppColors.ink,
    background2: AppColors.ink,
    surface: Color(0xFF1B2639),
    cardColor: Color(0xFF1B2639),
    borderColor: Color(0xFF223048),
    textPrimary: Color(0xFFECEFF1),
    textSecondary: Color(0xFFB0BEC5),
    error: Color(0xFFE57373),
    black: Color(0xFFFFFFFF),
    fixedPrimary: AppColors.primary,
  );

  @override
  AppColorsExtension copyWith({
    Color? primary,
    Color? secondary,
    Color? background,
    Color? background2,
    Color? surface,
    Color? cardColor,
    Color? borderColor,
    Color? textPrimary,
    Color? textSecondary,
    Color? error,
    Color? black,
    Color? fixedPrimary,
  }) {
    return AppColorsExtension(
      primary: primary ?? this.primary,
      secondary: secondary ?? this.secondary,
      background: background ?? this.background,
      background2: background2 ?? this.background2,
      surface: surface ?? this.surface,
      cardColor: cardColor ?? this.cardColor,
      borderColor: borderColor ?? this.borderColor,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      error: error ?? this.error,
      black: black ?? this.black,
      fixedPrimary: fixedPrimary ?? this.fixedPrimary,
    );
  }

  @override
  AppColorsExtension lerp(ThemeExtension<AppColorsExtension>? other, double t) {
    if (other is! AppColorsExtension) return this;

    return AppColorsExtension(
      primary: Color.lerp(primary, other.primary, t)!,
      secondary: Color.lerp(secondary, other.secondary, t)!,
      background: Color.lerp(background, other.background, t)!,
      background2: Color.lerp(background2, other.background2, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      cardColor: Color.lerp(cardColor, other.cardColor, t)!,
      borderColor: Color.lerp(borderColor, other.borderColor, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      error: Color.lerp(error, other.error, t)!,
      black: Color.lerp(black, other.black, t)!,
      fixedPrimary: Color.lerp(fixedPrimary, other.fixedPrimary, t)!,
    );
  }
}
