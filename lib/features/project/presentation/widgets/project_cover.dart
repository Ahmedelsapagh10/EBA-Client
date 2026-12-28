import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';

import '../../../../config/themes/theme_helper.dart';
import '../../../../core/utils/app_colors.dart';
import '../../../main_screen/data/model/inspection_project.dart';
import '../../../main_screen/widget/inspection_project_card.dart';

class ProjectOverviewCover extends StatelessWidget {
  const ProjectOverviewCover({required this.project, super.key})
    : _isReport = false;

  const ProjectOverviewCover.report({required this.project, super.key})
    : _isReport = true;

  final InspectionProject project;
  final bool _isReport;

  @override
  Widget build(BuildContext context) {
    final colors = ThemeHelper.colorsOf(context);
    final dark = Theme.of(context).brightness == Brightness.dark;
    final title = dark ? colors.textPrimary : AppColors.primary49;
    final address = _isReport
        ? project.address ??
              (project.status == InspectionStatus.requested
                  ? 'requested_project_address'.tr(args: [project.location])
                  : project.location)
        : project.districtName;
    final direction = Directionality.of(context);
    final name = Text(
      project.name,
      textDirection: _isReport
          ? null
          : Bidi.detectRtlDirectionality(project.name)
          ? TextDirection.rtl
          : TextDirection.ltr,
      textAlign: _isReport
          ? null
          : direction == TextDirection.rtl
          ? TextAlign.right
          : TextAlign.left,
      maxLines: _isReport ? null : 2,
      overflow: _isReport ? null : TextOverflow.ellipsis,
      style: TextStyle(color: title, fontSize: 18, fontWeight: FontWeight.w700),
    );
    final package = project.package.trim().isEmpty
        ? null
        : DecoratedBox(
            decoration: BoxDecoration(
              color: dark ? colors.fixedPrimary : AppColors.brandLight,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
              child: Text(
                'requested_package_badge'.tr(args: [project.package]),
                style: TextStyle(
                  color: title,
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          );
    final location = address == null || address.isEmpty
        ? null
        : Row(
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
                  style: TextStyle(fontSize: 12.5, color: colors.textSecondary),
                ),
              ),
            ],
          );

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
          ProjectCover(
            project: project,
            height: 180,
            fit: _isReport ? BoxFit.contain : BoxFit.cover,
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: _isReport ? 4 : 10,
              children: [
                if (_isReport) ...[
                  Row(
                    spacing: 8,
                    children: [
                      Expanded(flex: 2, child: name),
                      if (package != null) Flexible(child: package),
                    ],
                  ),
                  ?location,
                ] else ...[
                  name,
                  if (location != null && package != null)
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      spacing: 12,
                      children: [
                        Expanded(flex: 3, child: location),
                        Flexible(flex: 2, child: package),
                      ],
                    )
                  else if (location != null)
                    location
                  else if (package != null)
                    Align(
                      alignment: AlignmentDirectional.centerEnd,
                      child: package,
                    ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
