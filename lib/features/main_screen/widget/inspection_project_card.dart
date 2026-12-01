import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';

import '../../../core/utils/app_colors.dart';
import '../data/model/inspection_project.dart';

class InspectionProjectCard extends StatelessWidget {
  const InspectionProjectCard({required this.project, super.key});

  final InspectionProject project;

  Color get _statusColor => switch (project.status) {
    InspectionStatus.scheduled => const Color(0xFF8A94A6),
    InspectionStatus.inspectionApproved => AppColors.primary,
    InspectionStatus.confirmationScheduled => AppColors.warning09,
    InspectionStatus.confirmationApproved => AppColors.secondPrimary,
  };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final prefix = project.translationPrefix;
    final title = '${prefix}_name'.tr();
    final location = '${prefix}_location'.tr();

    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Image.asset(
            project.image,
            height: 150,
            width: double.infinity,
            fit: BoxFit.cover,
            excludeFromSemantics: true,
          ),
          ListTile(
            title: Text(title, style: theme.textTheme.titleMedium),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(location),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Icon(Icons.circle, color: _statusColor, size: 8),
                    const SizedBox(width: 6),
                    Expanded(child: Text(project.status.translationKey.tr())),
                  ],
                ),
              ],
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => showModalBottomSheet<void>(
              context: context,
              useSafeArea: true,
              isScrollControlled: true,
              showDragHandle: true,
              builder: (context) => SafeArea(
                top: false,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(title, style: theme.textTheme.titleLarge),
                      Text(location),
                      const SizedBox(height: 12),
                      Text(project.status.translationKey.tr()),
                      Text(
                        project.id,
                        textDirection: TextDirection.ltr,
                        textAlign: TextAlign.end,
                      ),
                      const Divider(),
                      Text('${prefix}_type'.tr()),
                      Text(
                        'inspection_package'.tr(
                          args: ['${prefix}_package'.tr()],
                        ),
                      ),
                      Text(
                        'inspection_date'.tr(
                          args: [
                            DateFormat.yMMMd(
                              context.locale.languageCode,
                            ).format(DateTime.parse(project.inspectionDate)),
                          ],
                        ),
                      ),
                      Text(
                        'inspection_observations'.tr(
                          args: [
                            NumberFormat.decimalPattern(
                              context.locale.languageCode,
                            ).format(project.observationCount),
                          ],
                        ),
                      ),
                      if (project.inspectionReport case final version?)
                        Text('inspection_report'.tr(args: [version])),
                      if (project.confirmationReport case final version?)
                        Text(
                          'inspection_confirmation_report'.tr(args: [version]),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
