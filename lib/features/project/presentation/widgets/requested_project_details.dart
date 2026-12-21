import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../config/themes/theme_helper.dart';
import '../../../main_screen/data/model/inspection_project.dart';
import '../../data/model/inspection.dart';

class RequestedProjectDetails extends StatelessWidget {
  const RequestedProjectDetails({
    required this.project,
    required this.data,
    super.key,
  });

  final InspectionProject project;
  final Inspection data;

  @override
  Widget build(BuildContext context) {
    final colors = ThemeHelper.colorsOf(context);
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
