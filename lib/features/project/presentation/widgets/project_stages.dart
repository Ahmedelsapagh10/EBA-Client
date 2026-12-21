import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../config/themes/theme_helper.dart';
import '../../../../core/utils/app_colors.dart';
import '../../../main_screen/data/model/inspection_project.dart';

class ProjectStages extends StatelessWidget {
  const ProjectStages({required this.project, super.key});

  final InspectionProject project;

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
    final progress = project.status.progress;
    final hasConfirmation =
        project.confirmationReport != null ||
        project.status == InspectionStatus.confirmationScheduled ||
        project.status == InspectionStatus.confirmationApproved;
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
                  selected: index == progress,
                  child: Opacity(
                    opacity: !hasConfirmation && (index == 3 || index == 4)
                        ? .35
                        : 1,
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
                                        ? (index < progress
                                              ? colors.secondary
                                              : colors.borderColor)
                                        : null,
                                  ),
                                ),
                                Expanded(
                                  child: Container(
                                    height: 2,
                                    color: index < _labels.length - 1
                                        ? (index + 1 < progress
                                              ? colors.secondary
                                              : colors.borderColor)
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
                                  _ when index < progress => colors.secondary,
                                  _ when index == progress =>
                                    Theme.of(context).brightness ==
                                            Brightness.dark
                                        ? colors.fixedPrimary
                                        : AppColors.primary49,
                                  _ => Color.alphaBlend(
                                    colors.textSecondary.withValues(alpha: .12),
                                    colors.surface,
                                  ),
                                },
                                boxShadow: index == progress
                                    ? const [
                                        BoxShadow(
                                          color: Color(0x2631538e),
                                          spreadRadius: 5,
                                        ),
                                      ]
                                    : null,
                              ),
                              child: index < progress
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
                                        color: index == progress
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
                            color: index == progress
                                ? colors.textPrimary
                                : colors.textSecondary,
                            fontWeight: index == progress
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
