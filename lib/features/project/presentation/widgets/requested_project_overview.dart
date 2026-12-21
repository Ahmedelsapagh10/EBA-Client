import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../config/themes/theme_helper.dart';
import '../../../../core/utils/app_colors.dart';
import '../../../main_screen/data/model/inspection_project.dart';
import '../../data/model/inspection.dart';
import 'requested_project_cover.dart';
import 'requested_project_details.dart';
import 'requested_project_location.dart';
import 'requested_project_stages.dart';

class RequestedProjectOverview extends StatelessWidget {
  const RequestedProjectOverview({
    required this.project,
    required this.data,
    super.key,
  });

  final InspectionProject project;
  final Inspection data;

  @override
  Widget build(BuildContext context) {
    return ListView(
      key: const PageStorageKey('overview'),
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 24),
      children: [
        RequestedProjectCover(project: project),
        const _SectionTitle('stages', Icons.layers_outlined),
        const RequestedProjectStages(),
        const SizedBox(height: 18),
        const _StatusCard(
          icon: Icons.calendar_today_outlined,
          title: 'requested_order_received',
          description: 'requested_coordinator_follow_up',
          highlighted: true,
        ),
        const _SectionTitle(
          'requested_latest_reports',
          Icons.description_outlined,
        ),
        const _StatusCard(
          icon: Icons.description_outlined,
          title: 'step_inspection',
          description: 'requested_inspection_report_pending',
        ),
        const SizedBox(height: 10),
        const _StatusCard(
          icon: Icons.description_outlined,
          title: 'step_final',
          description: 'requested_confirmation_report_pending',
        ),
        const _SectionTitle('project_details', Icons.apartment_outlined),
        RequestedProjectDetails(project: project, data: data),
        const _SectionTitle('location', Icons.map_outlined),
        RequestedProjectLocation(coordinates: project.coordinates),
      ],
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.label, this.icon);

  final String label;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final colors = ThemeHelper.colorsOf(context);
    return Padding(
      padding: const EdgeInsets.only(top: 16, bottom: 10),
      child: Row(
        spacing: 8,
        children: [
          Icon(icon, size: 17, color: colors.secondary),
          Expanded(
            child: Text(
              label.tr(),
              style: TextStyle(
                color: Theme.of(context).brightness == Brightness.dark
                    ? colors.textPrimary
                    : AppColors.primary49,
                fontSize: 14.5,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusCard extends StatelessWidget {
  const _StatusCard({
    required this.icon,
    required this.title,
    required this.description,
    this.highlighted = false,
  });

  final IconData icon;
  final String title, description;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final colors = ThemeHelper.colorsOf(context);
    final dark = Theme.of(context).brightness == Brightness.dark;
    final color = highlighted ? AppColors.warning09 : colors.textSecondary;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: highlighted
            ? Color.alphaBlend(color.withValues(alpha: .09), colors.surface)
            : Color.alphaBlend(
                colors.surface.withValues(alpha: .5),
                colors.background,
              ),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: highlighted
              ? color.withValues(alpha: .4)
              : colors.borderColor.withValues(alpha: .65),
        ),
      ),
      child: Row(
        spacing: 12,
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: color.withValues(alpha: .10),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, size: 18, color: color),
          ),
          Expanded(
            child: Column(
              spacing: 2,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title.tr(),
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: highlighted && !dark
                        ? AppColors.primary49
                        : colors.textSecondary,
                  ),
                ),
                Text(
                  description.tr(),
                  style: TextStyle(
                    fontSize: 12,
                    height: 1.5,
                    color: colors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
