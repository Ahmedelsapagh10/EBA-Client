import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../config/themes/theme_helper.dart';
import '../../../../core/utils/app_colors.dart';
import '../../../main_screen/data/model/inspection_project.dart';
import '../../../main_screen/widget/inspection_project_card.dart';
import '../../data/model/inspection.dart';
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
    final colors = ThemeHelper.colorsOf(context);
    final dark = Theme.of(context).brightness == Brightness.dark;
    final title = dark ? colors.textPrimary : AppColors.primary49;
    final address =
        project.address ??
        'requested_project_address'.tr(args: [project.location]);
    final date = project.inspectionDate;
    final fields = [
      ('requested_project_id', project.id),
      ('requested_property_type', project.propertyType),
      ('area', project.area),
      ('land', project.land),
      ('age', project.age),
      ('deed', project.deed),
      (
        'requested_inspection_date',
        date == null
            ? null
            : DateFormat.yMMMd(context.locale.languageCode).format(date),
      ),
      (
        'requested_inspector',
        project.inspector ?? 'requested_inspector_unassigned'.tr(),
      ),
      ('confirmation_inspector', project.confirmationInspector),
      (
        'requested_buildings',
        data.rooms.map((room) => room.building).toSet().join('، '),
      ),
      ('requested_floors', '${data.floors.length}'),
    ];

    return ListView(
      key: const PageStorageKey('overview'),
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 24),
      children: [
        Container(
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
              if (project.image != null)
                ProjectCover(project: project)
              else
                ColoredBox(
                  color: colors.background,
                  child: Image.asset(
                    'assets/images/requested_project_frame.jpg',
                    height: 180,
                    fit: BoxFit.contain,
                    excludeFromSemantics: true,
                    errorBuilder: (_, _, _) => const SizedBox(
                      height: 180,
                      child: Icon(Icons.domain_outlined, size: 58),
                    ),
                  ),
                ),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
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
        ),
        const _SectionTitle('stages', Icons.layers_outlined),
        const RequestedProjectStages(),
        const SizedBox(height: 18),
        _StatusCard(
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
        Container(
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: colors.borderColor.withValues(alpha: .65),
            ),
          ),
          child: Column(
            children: [
              for (final (index, (label, value)) in fields.indexed) ...[
                if (index != 0)
                  Divider(
                    height: 1,
                    color: colors.borderColor.withValues(alpha: .55),
                  ),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 11,
                  ),
                  child: Row(
                    spacing: 10,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          label.tr(),
                          style: TextStyle(
                            fontSize: 13,
                            color: colors.textSecondary,
                          ),
                        ),
                      ),
                      Expanded(
                        child: SelectableText(
                          value?.isNotEmpty == true ? value! : '—',
                          key: PageStorageKey(label),
                          textAlign: TextAlign.end,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: colors.textPrimary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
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
