import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../config/themes/theme_helper.dart';
import '../../../main_screen/data/model/inspection_project.dart';
import '../../../main_screen/widget/project_stage_filter.dart';

class ProjectStages extends StatelessWidget {
  const ProjectStages({required this.project, super.key});

  final InspectionProject project;

  static const _labels = [
    'step_request',
    'scheduled_visit',
    'step_inspection',
    'step_confirmation',
    'step_final',
    'step_closed',
  ];

  @override
  Widget build(BuildContext context) {
    final colors = ThemeHelper.colorsOf(context);
    final dynamicSteps = project.steps;
    if (dynamicSteps.isNotEmpty) {
      return _buildTrack(
        context,
        colors,
        count: dynamicSteps.length,
        builder: (index) {
          final step = dynamicSteps[index];
          return _StageItem(
            order: step.order > 0 ? step.order : index + 1,
            label: step.title,
            statusLabel: step.statusLabel.isNotEmpty
                ? step.statusLabel
                : step.stepStatus?.translationKey.tr() ?? '',
            completed: step.isCompleted,
            active: step.isInProgress,
            dimmed: false,
            prevCompleted: index > 0 && dynamicSteps[index - 1].isCompleted,
            nextCompleted: index < dynamicSteps.length - 1 && step.isCompleted,
            showPrev: index > 0,
            showNext: index < dynamicSteps.length - 1,
          );
        },
      );
    }

    final progress = project.status.progress;
    final hasConfirmation =
        project.confirmationReport != null ||
        project.status == InspectionStatus.confirmationScheduled ||
        project.status == InspectionStatus.confirmationApproved;

    return _buildTrack(
      context,
      colors,
      count: _labels.length,
      builder: (index) => _StageItem(
        order: index + 1,
        label: _labels[index].tr(),
        completed: index < progress,
        active: index == progress,
        dimmed: !hasConfirmation && (index == 3 || index == 4),
        prevCompleted: index > 0 && index < progress,
        nextCompleted: index < _labels.length - 1 && index + 1 < progress,
        showPrev: index > 0,
        showNext: index < _labels.length - 1,
      ),
    );
  }

  Widget _buildTrack(
    BuildContext context,
    dynamic colors, {
    required int count,
    required Widget Function(int index) builder,
  }) {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colors.borderColor.withValues(alpha: .65)),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (int index = 0; index < count; index++) builder(index),
          ],
        ),
      ),
    );
  }
}

class _StageItem extends StatelessWidget {
  const _StageItem({
    required this.order,
    required this.label,
    this.statusLabel,
    required this.completed,
    required this.active,
    required this.dimmed,
    required this.prevCompleted,
    required this.nextCompleted,
    required this.showPrev,
    required this.showNext,
  });

  final int order;
  final String label;
  final String? statusLabel;
  final bool completed;
  final bool active;
  final bool dimmed;
  final bool prevCompleted;
  final bool nextCompleted;
  final bool showPrev;
  final bool showNext;

  @override
  Widget build(BuildContext context) {
    final colors = ThemeHelper.colorsOf(context);
    final completedColor = projectStepStatusColor(ProjectStepStatus.completed);
    final activeColor = projectStepStatusColor(ProjectStepStatus.inProgress);
    final stage = SizedBox(
      width: 70,
      child: Semantics(
        selected: active,
        child: Opacity(
          opacity: dimmed ? .35 : 1,
          child: Column(
            spacing: 6,
            children: [
              Stack(
                alignment: Alignment.center,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Container(
                          height: 2,
                          color: showPrev
                              ? (prevCompleted
                                    ? completedColor
                                    : colors.borderColor)
                              : null,
                        ),
                      ),
                      Expanded(
                        child: Container(
                          height: 2,
                          color: showNext
                              ? (nextCompleted
                                    ? completedColor
                                    : colors.borderColor)
                              : null,
                        ),
                      ),
                    ],
                  ),
                  Container(
                    width: 28,
                    height: 28,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: completed
                          ? completedColor
                          : active
                          ? activeColor
                          : Color.alphaBlend(
                              colors.textSecondary.withValues(alpha: .12),
                              colors.surface,
                            ),
                      boxShadow: active
                          ? [
                              BoxShadow(
                                color: activeColor.withValues(alpha: .28),
                                spreadRadius: 4,
                              ),
                            ]
                          : null,
                    ),
                    child: completed
                        ? const Icon(Icons.check, size: 14, color: Colors.white)
                        : Text(
                            '$order',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: active
                                  ? Colors.white
                                  : colors.textSecondary,
                            ),
                          ),
                  ),
                ],
              ),
              Text(
                label,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 10.5,
                  color: active ? colors.textPrimary : colors.textSecondary,
                  fontWeight: active ? FontWeight.w600 : FontWeight.w400,
                ),
              ),
            ],
          ),
        ),
      ),
    );
    final fallbackStatus = completed
        ? ProjectStepStatus.completed
        : active
        ? ProjectStepStatus.inProgress
        : ProjectStepStatus.pending;
    final message = [
      label,
      statusLabel ?? fallbackStatus.translationKey.tr(),
    ].where((part) => part.isNotEmpty).join(' ');
    return Tooltip(
      message: message,
      triggerMode: TooltipTriggerMode.longPress,
      child: stage,
    );
  }
}
