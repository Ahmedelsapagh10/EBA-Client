import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import '../../../core/widgets/loading_shimmer.dart';
import '../data/model/inspection_project.dart';
import 'project_stage_filter.dart';

class InspectionProjectCard extends StatelessWidget {
  const InspectionProjectCard({
    required this.project,
    required this.onOpen,
    super.key,
  });
  final InspectionProject project;
  final VoidCallback onOpen;
  Color get _statusColor => projectStepStatusColor(project.currentStepStatus);

  String _statusText() {
    final step = project.currentStep;
    if (step != null) {
      final joined = [
        step.title,
        step.statusLabel,
      ].where((part) => part.trim().isNotEmpty).join(' · ');
      if (joined.isNotEmpty) return joined;
    }
    return project.status.translationKey.tr();
  }

  String _reportLabel(
    String key,
    ReportVersion version,
    DateFormat fmt, {
    required bool includeDate,
  }) {
    final base = key.tr(args: [version.version]);
    if (!includeDate) return base;
    final date = version.formattedDate(fmt);
    return date.isEmpty ? base : '$base · $date';
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final fmt = DateFormat.yMMMd(context.locale.languageCode);
    final subtitle = [
      project.location,
      project.propertyType,
    ].where((part) => part.trim().isNotEmpty).join(' · ');
    final statusText = _statusText();
    final labels = [
      if (project.package.trim().isNotEmpty)
        'inspection_package'.tr(args: [project.package]),
      if (project.inspectionDate case final date?)
        'inspection_date'.tr(args: [fmt.format(date)]),
      if (project.observationCount > 0)
        'inspection_observations'.tr(args: ['${project.observationCount}']),
      if (project.inspectionReport case final r?)
        _reportLabel('inspection_report', r, fmt, includeDate: false),
      if (project.confirmationReport case final r?)
        _reportLabel(
          'inspection_confirmation_report',
          r,
          fmt,
          includeDate: false,
        ),
    ];
    void preview() => showModalBottomSheet<void>(
      context: context,
      useSafeArea: true,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheet) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(project.name, style: t.textTheme.titleLarge),
              Text(
                [
                  project.id,
                  project.location,
                ].where((part) => part.trim().isNotEmpty).join(' · '),
              ),
              Text(statusText),
              const SizedBox(height: 12),
              if (project.propertyType.trim().isNotEmpty)
                Text(project.propertyType),
              if (project.package.trim().isNotEmpty)
                Text('inspection_package'.tr(args: [project.package])),
              if (project.inspectionDate case final date?)
                Text('inspection_date'.tr(args: [fmt.format(date)])),
              if (project.observationCount > 0)
                Text(
                  'inspection_observations'.tr(
                    args: ['${project.observationCount}'],
                  ),
                ),
              if (project.inspectionReport case final r?)
                Text(
                  _reportLabel('inspection_report', r, fmt, includeDate: true),
                ),
              if (project.confirmationReport case final r?)
                Text(
                  _reportLabel(
                    'inspection_confirmation_report',
                    r,
                    fmt,
                    includeDate: true,
                  ),
                ),
              if (project.steps.isNotEmpty) ...[
                const SizedBox(height: 12),
                for (final step in project.steps)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 3),
                    child: Row(
                      spacing: 8,
                      children: [
                        Icon(
                          Icons.circle,
                          size: 8,
                          color: projectStepStatusColor(step.stepStatus),
                        ),
                        Expanded(
                          child: Text(
                            [step.title, step.statusLabel]
                                .where((part) => part.trim().isNotEmpty)
                                .join(' · '),
                            style: t.textTheme.bodySmall,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
              const SizedBox(height: 12),
              FilledButton(
                onPressed: () {
                  Navigator.pop(sheet);
                  onOpen();
                },
                child: Text('open_project'.tr()),
              ),
            ],
          ),
        ),
      ),
    );

    return Card(
      clipBehavior: Clip.antiAlias,
      margin: EdgeInsets.zero,
      child: InkWell(
        onTap: onOpen,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Stack(
              children: [
                ProjectCover(project: project),
                PositionedDirectional(
                  end: 10,
                  top: 8,
                  child: IconButton.filledTonal(
                    tooltip: 'quick_view'.tr(),
                    onPressed: preview,
                    icon: const Icon(Icons.info_outline),
                  ),
                ),
                PositionedDirectional(
                  start: 12,
                  top: 12,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: t.colorScheme.surface,
                      borderRadius: BorderRadius.circular(9),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      child: Text(project.id),
                    ),
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          project.name,
                          style: t.textTheme.titleLarge,
                        ),
                      ),
                      const Icon(Icons.arrow_forward_ios, size: 16),
                    ],
                  ),
                  if (subtitle.isNotEmpty)
                    Text(subtitle, style: t.textTheme.bodySmall),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: _statusColor.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: _statusColor.withValues(alpha: 0.28),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      spacing: 6,
                      children: [
                        Icon(Icons.circle, size: 8, color: _statusColor),
                        Flexible(
                          child: Text(
                            statusText,
                            style: t.textTheme.labelMedium?.copyWith(
                              color: _statusColor,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (labels.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 10,
                      runSpacing: 6,
                      children: [
                        for (final label in labels)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              vertical: 4,
                              horizontal: 7,
                            ),
                            decoration: BoxDecoration(
                              color: t.colorScheme.surfaceContainerHighest,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(label, style: t.textTheme.labelMedium),
                          ),
                      ],
                    ),
                  ],
                  const SizedBox(height: 16),
                  _ProgressBars(project: project),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProgressBars extends StatelessWidget {
  const _ProgressBars({required this.project});

  final InspectionProject project;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final steps = project.steps;
    if (steps.isNotEmpty) {
      return Row(
        children: [
          for (final step in steps)
            Expanded(
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 2),
                height: 5,
                decoration: BoxDecoration(
                  color: step.isPending
                      ? t.colorScheme.outlineVariant
                      : projectStepStatusColor(step.stepStatus),
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
        ],
      );
    }

    return Row(
      children: [
        for (int i = 0; i < 6; i++)
          Expanded(
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 2),
              height: 5,
              decoration: BoxDecoration(
                color: i < project.status.progress
                    ? projectStepStatusColor(ProjectStepStatus.completed)
                    : t.colorScheme.outlineVariant,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ),
      ],
    );
  }
}

class ProjectCover extends StatelessWidget {
  const ProjectCover({
    required this.project,
    this.height = 160,
    this.fit = BoxFit.cover,
    super.key,
  });
  final double height;
  final BoxFit fit;
  final InspectionProject project;
  @override
  Widget build(BuildContext context) {
    final path = project.image;
    final fallback = ColoredBox(
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      child: const Center(child: Icon(Icons.domain_outlined, size: 58)),
    );
    return SizedBox(
      height: height,
      width: double.infinity,
      child: path == null
          ? fallback
          : path.startsWith('https://')
          ? Image.network(
              path,
              fit: fit,
              frameBuilder: LoadingShimmer.imageFrame,
              errorBuilder: (_, _, _) => fallback,
            )
          : Image.asset(path, fit: fit, errorBuilder: (_, _, _) => fallback),
    );
  }
}
