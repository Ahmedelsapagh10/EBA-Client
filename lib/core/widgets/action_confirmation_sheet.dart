import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';

import '../../config/themes/theme_helper.dart';
import '../utils/app_colors.dart';
import 'custom_button.dart';

Future<bool> showActionConfirmationSheet(
  BuildContext context, {
  required IconData icon,
  required String title,
  required String message,
  required String confirmLabel,
  Color actionColor = AppColors.primary49,
}) async {
  final colors = ThemeHelper.colorsOf(context);
  final dark = Theme.of(context).brightness == Brightness.dark;
  final heading = dark ? colors.textPrimary : AppColors.primary49;
  final result = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: false,
    backgroundColor: colors.surface,
    barrierColor: AppColors.primary49.withValues(alpha: .55),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (sheetContext) {
      void finish(bool confirmed) {
        if (ModalRoute.isCurrentOf(sheetContext) == true) {
          Navigator.pop(sheetContext, confirmed);
        }
      }

      return SafeArea(
        top: false,
        minimum: const EdgeInsets.only(bottom: 16),
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.only(top: 10, bottom: 20),
                  decoration: BoxDecoration(
                    color: colors.textSecondary.withValues(alpha: .4),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
              Row(
                spacing: 14,
                children: [
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      color: actionColor.withValues(alpha: .11),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Icon(
                      icon,
                      size: 28,
                      color: dark ? colors.textPrimary : actionColor,
                      textDirection: TextDirection.ltr,
                    ),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 4,
                      children: [
                        Text(
                          title,
                          style: TextStyle(
                            color: heading,
                            fontWeight: FontWeight.w700,
                            fontSize: 19,
                          ),
                        ),
                        Text(
                          message,
                          style: TextStyle(
                            color: colors.textSecondary,
                            fontSize: 14,
                            height: 1.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              CustomButton(
                title: confirmLabel,
                backgroundColor: actionColor,
                borderRadius: 14,
                onTap: () => finish(true),
              ),
              const SizedBox(height: 10),
              CustomButton(
                title: 'cancel'.tr(),
                backgroundColor: colors.borderColor,
                foregroundColor: heading,
                borderRadius: 14,
                onTap: () => finish(false),
              ),
            ],
          ),
        ),
      );
    },
  );
  return result ?? false;
}
