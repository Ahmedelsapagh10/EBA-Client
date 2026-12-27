import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../config/themes/theme_helper.dart';
import '../../../main_screen/data/model/inspection_project.dart';
import '../../data/model/inspection.dart';

class ProjectDetails extends StatelessWidget {
  const ProjectDetails({required this.project, required this.data, super.key});

  final InspectionProject project;
  final Inspection data;

  @override
  Widget build(BuildContext context) {
    final colors = ThemeHelper.colorsOf(context);
    final date = project.inspectionDate;
    final visitDate = date != null
        ? DateFormat.yMMMd('en').format(date)
        : project.inspectionDateLabel;
    final buildingsText = project.buildings?.isNotEmpty == true
        ? project.buildings!
        : data.rooms.map((room) => room.building).toSet().join('، ');
    final floorsText = project.totalFloors != null
        ? '${project.totalFloors}'
        : data.floors.isNotEmpty
        ? '${data.floors.length}'
        : null;
    final fields = [
      ('requested_project_id', project.id),
      if (project.clientName != null)
        ('requested_client_name', project.clientName),
      ('requested_property_type', project.propertyType),
      ('area', project.area),
      if (project.land != null) ('land', project.land),
      ('age', project.age),
      if (project.deed != null) ('deed', project.deed),
      ('requested_inspection_date', visitDate),
      (
        'requested_inspector',
        project.inspector ?? 'requested_inspector_unassigned'.tr(),
      ),
      ('confirmation_inspector', project.confirmationInspector),
      ('requested_buildings', buildingsText),
      ('requested_floors', floorsText),
      if (project.totalSpaces != null)
        (
          'requested_spaces',
          project.totalSpaces! > 0 ? '${project.totalSpaces}' : null,
        ),
    ];

    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colors.borderColor.withValues(alpha: .65)),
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
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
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
    );
  }
}
