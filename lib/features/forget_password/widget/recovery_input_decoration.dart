import 'package:flutter/material.dart';

import '../../../config/themes/theme_helper.dart';
import '../../../core/utils/app_colors.dart';

InputDecoration recoveryInputDecoration(
  BuildContext context, {
  required String hint,
  IconData? icon,
  Widget? suffix,
}) {
  final colors = ThemeHelper.colorsOf(context);
  final fieldBg = colors.background;
  final fieldBorder = colors.borderColor;
  return InputDecoration(
    hintText: hint,
    hintStyle: const TextStyle(fontSize: 13, color: AppColors.greya8),
    prefixIcon: icon == null
        ? null
        : Icon(icon, size: 20, color: AppColors.greya8),
    suffixIcon: suffix,
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    filled: true,
    fillColor: fieldBg,
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: BorderSide(color: fieldBorder, width: 1),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
    ),
    errorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: const BorderSide(color: AppColors.red, width: 1),
    ),
    focusedErrorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: const BorderSide(color: AppColors.red, width: 1.5),
    ),
  );
}
