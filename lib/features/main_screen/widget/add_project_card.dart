import 'package:dotted_border/dotted_border.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../config/themes/theme_helper.dart';
import '../../../core/utils/app_colors.dart';

class AddProjectCard extends StatelessWidget {
  const AddProjectCard({
    required this.projectCount,
    required this.onTap,
    super.key,
  });

  final int projectCount;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = ThemeHelper.colorsOf(context);
    final dark = Theme.of(context).brightness == Brightness.dark;
    final titleColor = dark ? colors.textPrimary : AppColors.primary49;
    const radius = BorderRadius.all(Radius.circular(20));

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 8,
          children: [
            Text(
              'inspection_projects'.tr(),
              style: TextStyle(
                color: titleColor,
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
            Text(
              "$projectCount ${'projects'.tr()}",
              style: TextStyle(
                color: colors.textSecondary,
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Material(
          color: colors.surface,
          borderRadius: radius,
          child: InkWell(
            onTap: onTap,
            borderRadius: radius,
            child: DottedBorder(
              options: RoundedRectDottedBorderOptions(
                radius: const Radius.circular(19),
                strokeWidth: 2,
                dashPattern: const [6, 4],
                color: dark ? AppColors.primary : const Color(0xffbfd0ea),
                borderPadding: const EdgeInsets.all(1),
                padding: const EdgeInsets.all(18),
              ),
              child: Row(
                spacing: 12,
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(14),
                      gradient: const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [AppColors.primary, AppColors.primary49],
                      ),
                    ),
                    child: const Icon(
                      Icons.add_rounded,
                      color: Colors.white,
                      size: 29,
                    ),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'new_request'.tr(),
                          style: TextStyle(
                            color: titleColor,
                            fontSize: 15.5,
                            fontWeight: FontWeight.w700,
                            height: 23 / 15.5,
                          ),
                        ),
                        ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 212),
                          child: Text(
                            'add_hint'.tr(),
                            style: TextStyle(
                              color: colors.textSecondary,
                              fontSize: 12,
                              height: 20 / 12,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    Icons.chevron_right_rounded,
                    size: 18,
                    color: colors.textSecondary,
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
