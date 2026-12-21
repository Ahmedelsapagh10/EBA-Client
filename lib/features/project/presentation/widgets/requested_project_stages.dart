import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../config/themes/theme_helper.dart';
import '../../../../core/utils/app_colors.dart';

class RequestedProjectStages extends StatelessWidget {
  const RequestedProjectStages({super.key});

  static const _labels = [
    'step_request',
    'scheduled_visit',
    'step_inspection',
    'step_confirmation',
    'step_final',
    'step_closed',
  ];

  @override
  Widget build(BuildContext context) {
    final colors = ThemeHelper.colorsOf(context);
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colors.borderColor.withValues(alpha: .65)),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final (index, label) in _labels.indexed)
              SizedBox(
                width: 70,
                child: Semantics(
                  selected: index == 1,
                  child: Opacity(
                    opacity: index == 3 || index == 4 ? .45 : 1,
                    child: Column(
                      spacing: 6,
                      children: [
                        Stack(
                          alignment: Alignment.center,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Container(
                                    height: 2,
                                    color: index > 0
                                        ? colors.borderColor
                                        : null,
                                  ),
                                ),
                                Expanded(
                                  child: Container(
                                    height: 2,
                                    color: index < _labels.length - 1
                                        ? colors.borderColor
                                        : null,
                                  ),
                                ),
                              ],
                            ),
                            Container(
                              width: 28,
                              height: 28,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: switch (index) {
                                  0 => colors.secondary,
                                  1 =>
                                    Theme.of(context).brightness ==
                                            Brightness.dark
                                        ? colors.fixedPrimary
                                        : AppColors.primary49,
                                  _ => Color.alphaBlend(
                                    colors.textSecondary.withValues(alpha: .12),
                                    colors.surface,
                                  ),
                                },
                                boxShadow: index == 1
                                    ? const [
                                        BoxShadow(
                                          color: Color(0x2631538e),
                                          spreadRadius: 5,
                                        ),
                                      ]
                                    : null,
                              ),
                              child: index == 0
                                  ? const Icon(
                                      Icons.check,
                                      size: 14,
                                      color: Colors.white,
                                    )
                                  : Text(
                                      '${index + 1}',
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                        color: index == 1
                                            ? Colors.white
                                            : colors.textSecondary,
                                      ),
                                    ),
                            ),
                          ],
                        ),
                        Text(
                          label.tr(),
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 10.5,
                            color: index == 1
                                ? colors.textPrimary
                                : colors.textSecondary,
                            fontWeight: index == 1
                                ? FontWeight.w600
                                : FontWeight.w400,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
