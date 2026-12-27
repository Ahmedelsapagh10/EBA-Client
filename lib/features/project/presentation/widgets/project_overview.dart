import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../main_screen/data/model/inspection_project.dart';
import '../../data/model/inspection.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../cubit/project_cubit.dart';
import '../screens/report_screen.dart';
import 'project_cover.dart';
import 'project_archive_button.dart';
import 'project_details.dart';
import 'project_location.dart';
import 'project_stages.dart';
import 'project_overview_sections.dart';
import 'project_technical_breakdown.dart';

class ProjectOverview extends StatelessWidget {
  const ProjectOverview({required this.project, required this.data, super.key});

  final InspectionProject project;
  final Inspection data;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<ProjectCubit>();
    final requested = project.status == InspectionStatus.requested;
    final fmt = DateFormat.yMMMd('en');
    final visitDate = project.inspectionDate != null
        ? fmt.format(project.inspectionDate!)
        : project.inspectionDateLabel;
    final visit = [?visitDate, ?project.inspector].join(' · ');
    final dynamicStepStatus = [
      project.currentStep?.title,
      project.currentStep?.statusLabel,
    ].whereType<String>().where((s) => s.isNotEmpty).join(' · ');

    return ListView(
      key: const PageStorageKey('overview'),
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 24),
      children: [
        ProjectOverviewCover(project: project),
        const ProjectSectionTitle('stages', Icons.layers_outlined),
        ProjectStages(project: project),
        if (data.totalNotesCount == 0) ...[
          const SizedBox(height: 18),
          ProjectStatusCard(
            icon: Icons.calendar_today_outlined,
            title: dynamicStepStatus.isNotEmpty
                ? dynamicStepStatus
                : (requested
                          ? 'requested_order_received'
                          : project.status.translationKey)
                      .tr(),
            description: requested
                ? 'requested_coordinator_follow_up'.tr()
                : visit.isEmpty
                ? 'no_notes'.tr()
                : visit,
            highlighted: true,
          ),
        ] else ...[
          const ProjectSectionTitle('summary', Icons.format_list_bulleted),
          ObservationSummary(
            data: data,
            confirmed: project.confirmationReport != null,
          ),
        ],
        ProjectTechnicalBreakdown(
          summary: data.summary,
          details: data.technicalDetails,
        ),
        const ProjectSectionTitle(
          'requested_latest_reports',
          Icons.description_outlined,
        ),
        for (final (type, version, label, pending) in [
          (
            ReportType.inspection,
            project.inspectionReport,
            'step_inspection',
            'requested_inspection_report_pending',
          ),
          (
            ReportType.confirmation,
            project.confirmationReport,
            'step_final',
            'requested_confirmation_report_pending',
          ),
        ]) ...[
          ProjectStatusCard(
            icon: Icons.description_outlined,
            title: version == null
                ? label.tr()
                : type.label.tr(args: [version.version]),
            description: version == null
                ? pending.tr()
                : [
                    version.formattedDate(fmt),
                    if (version.pages != null)
                      'pages_count'.tr(args: ['${version.pages}']),
                  ].where((part) => part.isNotEmpty).join(' · '),
            action: version == null
                ? null
                : ProjectArchiveButton(
                    type: type,
                    reportUrl: version.reportUrl,
                  ),
          ),
          if (type == ReportType.inspection) const SizedBox(height: 10),
        ],
        if (data.notes.isNotEmpty) ...[
          const SizedBox(height: 16),
          Row(
            spacing: 10,
            children: [
              for (final (tab, icon) in [
                (ProjectTab.tour, Icons.language),
                (ProjectTab.plan, Icons.dashboard_outlined),
              ])
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => cubit.tab(tab),
                    icon: Icon(icon, size: 18),
                    label: Text(tab.name.tr()),
                  ),
                ),
            ],
          ),
        ],
        const ProjectSectionTitle('project_details', Icons.apartment_outlined),
        ProjectDetails(project: project, data: data),
        const ProjectSectionTitle('location', Icons.map_outlined),
        ProjectLocation(
          coordinates: project.coordinates,
          address: project.address ?? project.districtName,
        ),
      ],
    );
  }
}
