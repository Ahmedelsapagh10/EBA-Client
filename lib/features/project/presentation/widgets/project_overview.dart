import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:easy_localization/easy_localization.dart';
import '../../../../core/utils/app_colors.dart';
import '../../cubit/project_cubit.dart';
import '../../data/model/inspection.dart';
import '../../../main_screen/data/model/inspection_project.dart';
import '../../../main_screen/widget/inspection_project_card.dart';
import '../screens/report_screen.dart';

class ProjectOverview extends StatelessWidget {
  const ProjectOverview({required this.project, required this.data, super.key});
  final InspectionProject project;
  final Inspection data;
  static const _steps = [
    'step_request',
    'scheduled_visit',
    'step_inspection',
    'step_confirmation',
    'step_final',
    'step_closed',
  ];

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final fmt = DateFormat.yMMMd(context.locale.languageCode);
    final date = project.inspectionDate;
    final progress = project.status.progress;
    final fields = {
      'area': project.area,
      'land': project.land,
      'age': project.age,
      'deed': project.deed,
      'inspector': project.inspector,
      'confirmation_inspector': project.confirmationInspector,
      'address': project.address,
      'coordinates': project.coordinates,
    };
    return ListView(
      padding: const EdgeInsets.all(16),
      key: const PageStorageKey('overview'),
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: ProjectCover(project: project),
        ),
        const SizedBox(height: 12),
        Text('${project.id} · ${project.location}', style: t.titleMedium),
        Text(
          '${project.propertyType} · ${'inspection_package'.tr(args: [project.package])}',
        ),
        Card(
          child: ListTile(
            leading: const Icon(Icons.calendar_today_outlined),
            title: Text(project.status.translationKey.tr()),
            subtitle: date != null
                ? Text('inspection_date'.tr(args: [fmt.format(date)]))
                : project.status == InspectionStatus.requested
                ? Text('pending_visit'.tr())
                : null,
          ),
        ),
        ExpansionTile(
          key: const PageStorageKey('stages'),
          initiallyExpanded: data.notes.isEmpty,
          title: Text('stages'.tr()),
          subtitle: LinearProgressIndicator(
            value: progress / _steps.length,
            color: AppColors.secondPrimary,
          ),
          children: [
            for (final (i, key) in _steps.indexed)
              ListTile(
                dense: true,
                leading: Icon(
                  i < progress
                      ? Icons.check_circle
                      : Icons.radio_button_unchecked,
                  color: i < progress ? AppColors.secondPrimary : null,
                ),
                title: Text(key.tr()),
              ),
          ],
        ),
        if (data.notes.isEmpty)
          Center(child: Text('no_notes'.tr()))
        else ...[
          const SizedBox(height: 12),
          Text('summary'.tr(), style: t.titleMedium),
          Card(
            child: InkWell(
              onTap: () => context.read<ProjectCubit>().tab(ProjectTab.notes),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  children: [
                    Row(
                      children: [
                        for (final pair in [
                          ('notes', data.notes.length),
                          for (final entry in data.bySeverity.entries)
                            (entry.key.name, entry.value),
                        ])
                          Expanded(
                            child: Column(
                              children: [
                                Text('${pair.$2}', style: t.headlineSmall),
                                Text(pair.$1.tr(), textAlign: TextAlign.center),
                              ],
                            ),
                          ),
                      ],
                    ),
                    if (project.confirmationReport != null) ...[
                      const SizedBox(height: 12),
                      Text('${'repair_rate'.tr()} · ${data.repairRate}%'),
                      LinearProgressIndicator(
                        value: data.repairRate / 100,
                        color: AppColors.secondPrimary,
                      ),
                      Wrap(
                        spacing: 10,
                        children: [
                          for (final o in Outcome.values)
                            if (data.notes.any((n) => n.outcome == o))
                              Text(
                                '${o.name.tr()} · ${data.notes.where((n) => n.outcome == o).length}',
                              ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ],
        if (project.reportCount > 0) ...[
          Text('reports'.tr(), style: t.titleMedium),
          for (final (type, version) in [
            (ReportType.inspection, project.inspectionReport),
            (ReportType.confirmation, project.confirmationReport),
          ])
            if (version != null)
              Card(
                child: ListTile(
                  leading: const Icon(Icons.description_outlined),
                  title: Text(type.label.tr(args: [version.version])),
                  subtitle: Text(
                    '${fmt.format(version.date)} · ${'pages_count'.tr(args: ['${version.pages}'])}',
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () async {
                    final cubit = context.read<ProjectCubit>();
                    if (cubit.loadingArchive) return;
                    final archive = await cubit.loadArchive(
                      type,
                      context.locale.languageCode,
                    );
                    if (!context.mounted ||
                        ModalRoute.of(context)?.isCurrent != true) {
                      return;
                    }
                    if (archive == null) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('service_unavailable'.tr())),
                      );
                      return;
                    }
                    openReport(context, archive, type);
                  },
                ),
              ),
        ],
        Text('project_details'.tr(), style: t.titleMedium),
        for (final entry in fields.entries)
          if (entry.value != null)
            ListTile(
              dense: true,
              title: Text(entry.key.tr()),
              subtitle: SelectableText(
                entry.value!,
                key: PageStorageKey(entry.key),
              ),
            ),
      ],
    );
  }
}
