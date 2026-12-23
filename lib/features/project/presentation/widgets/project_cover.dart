import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../config/themes/theme_helper.dart';
import '../../../../core/utils/app_colors.dart';
import '../../../main_screen/data/model/inspection_project.dart';
import '../../../main_screen/widget/inspection_project_card.dart';

class ProjectOverviewCover extends StatelessWidget {
  const ProjectOverviewCover({required this.project, super.key});

  final InspectionProject project;

  @override
  Widget build(BuildContext context) {
    final colors = ThemeHelper.colorsOf(context);
    final dark = Theme.of(context).brightness == Brightness.dark;
    final title = dark ? colors.textPrimary : AppColors.primary49;
    final address =
        project.address ??
        (project.status == InspectionStatus.requested
            ? 'requested_project_address'.tr(args: [project.location])
            : project.location);
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: colors.surface,
        boxShadow: const [
          BoxShadow(
            color: Color(0x14152949),
            blurRadius: 24,
            offset: Offset(0, 6),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ProjectCover(project: project, height: 180, fit: BoxFit.contain),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 4,
              children: [
                Row(
                  spacing: 8,
                  children: [
                    Expanded(
                      flex: 2,
                      child: Text(
                        project.name,
                        style: TextStyle(
                          color: title,
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    if (project.package.trim().isNotEmpty)
                      Flexible(
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: dark
                                ? colors.fixedPrimary
                                : AppColors.brandLight,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 9,
                              vertical: 3,
                            ),
                            child: Text(
                              'requested_package_badge'.tr(
                                args: [project.package],
                              ),
                              style: TextStyle(
                                color: title,
                                fontSize: 11.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                Row(
                  spacing: 4,
                  children: [
                    Icon(
                      Icons.location_on_outlined,
                      size: 16,
                      color: colors.textSecondary,
                    ),
                    Expanded(
                      child: Text(
                        address,
                        style: TextStyle(
                          fontSize: 12.5,
                          color: colors.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
