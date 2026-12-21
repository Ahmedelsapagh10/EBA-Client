import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../config/themes/theme_helper.dart';
import '../../../../core/utils/app_colors.dart';

Color requestTitleColor(BuildContext context) =>
    Theme.of(context).brightness == Brightness.dark
    ? ThemeHelper.colorsOf(context).textPrimary
    : AppColors.primary49;

class OrderLabel extends StatelessWidget {
  const OrderLabel(this.label, {this.heading = false, super.key});
  final String label;
  final bool heading;

  @override
  Widget build(BuildContext context) => Text(
    label,
    style: TextStyle(
      color: requestTitleColor(context),
      fontSize: heading ? 17 : 13,
      fontWeight: heading ? FontWeight.w700 : FontWeight.w600,
    ),
  );
}

InputDecoration orderFieldDecoration(
  BuildContext context,
  String hint,
  String? error,
) {
  final colors = ThemeHelper.colorsOf(context);
  OutlineInputBorder border(Color color) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(12),
    borderSide: BorderSide(color: color),
  );
  return InputDecoration(
    hintText: hint,
    hintStyle: Theme.of(context).textTheme.bodyMedium?.copyWith(
      color: colors.textSecondary,
      fontSize: 14.5,
    ),
    errorText: error?.tr(),
    errorMaxLines: 3,
    constraints: const BoxConstraints(minHeight: 46),
    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
    fillColor: Theme.of(context).brightness == Brightness.dark
        ? colors.background
        : const Color(0xfff7f8fa),
    enabledBorder: border(colors.borderColor),
    focusedBorder: border(AppColors.primary),
    errorBorder: border(colors.error),
    focusedErrorBorder: border(colors.error),
  );
}
