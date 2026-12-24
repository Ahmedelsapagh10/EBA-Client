import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../config/themes/theme_helper.dart';
import '../../../core/utils/app_colors.dart';
import '../cubit/main_cubit.dart';
import '../data/model/inspection_project.dart';

Color projectStepStatusColor(ProjectStepStatus? status) => switch (status) {
  ProjectStepStatus.completed => const Color(0xFF16A34A),
  ProjectStepStatus.inProgress => const Color(0xFFEA7A1F),
  ProjectStepStatus.pending || null => AppColors.muted,
};

class ProjectStageFilter extends StatelessWidget {
  const ProjectStageFilter({required this.state, super.key});

  final MainState state;

  @override
  Widget build(BuildContext context) {
    final portfolio = state.portfolio!;
    final cubit = context.read<MainCubit>();
    final projects = portfolio.projects;

    int countForStage(ProjectStageKey? stage) => projects.where((project) {
      if (stage != null && project.currentStageKey != stage) return false;
      if (state.stepStatus != null &&
          project.currentStepStatus != state.stepStatus) {
        return false;
      }
      return true;
    }).length;

    int countForStepStatus(ProjectStepStatus status) => projects.where((
      project,
    ) {
      if (state.stageKey != null && project.currentStageKey != state.stageKey) {
        return false;
      }
      return project.currentStepStatus == status;
    }).length;

    return Padding(
      padding: const EdgeInsets.only(top: 10, bottom: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 8,
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              spacing: 6,
              children: [
                _StageChip(
                  label: 'all'.tr(),
                  count: countForStage(null),
                  selected: state.stageKey == null,
                  onTap: () => cubit.selectStage(null),
                ),
                for (final stage in ProjectStageKey.values)
                  _StageChip(
                    label: stage.translationKey.tr(),
                    count: countForStage(stage),
                    selected: state.stageKey == stage,
                    onTap: () => cubit.selectStage(
                      state.stageKey == stage ? null : stage,
                    ),
                  ),
              ],
            ),
          ),
          Row(
            spacing: 6,
            children: [
              for (final stepStatus in ProjectStepStatus.values)
                Expanded(
                  child: _StepStatusPill(
                    status: stepStatus,
                    count: countForStepStatus(stepStatus),
                    selected: state.stepStatus == stepStatus,
                    onTap: () => cubit.selectStepStatus(
                      state.stepStatus == stepStatus ? null : stepStatus,
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StageChip extends StatelessWidget {
  const _StageChip({
    required this.label,
    required this.count,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final int count;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = ThemeHelper.colorsOf(context);
    final background = selected ? AppColors.primary49 : colors.surface;
    final foreground = selected ? Colors.white : colors.textPrimary;
    final badgeBackground = selected
        ? Colors.white.withValues(alpha: 0.18)
        : colors.borderColor.withValues(alpha: 0.7);

    return Material(
      color: background,
      shape: StadiumBorder(
        side: BorderSide(
          color: selected ? AppColors.primary49 : colors.borderColor,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 6,
            children: [
              Text(
                label,
                style: TextStyle(
                  color: foreground,
                  fontSize: 12.5,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
              if (count > 0)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 1,
                  ),
                  decoration: BoxDecoration(
                    color: badgeBackground,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    '$count',
                    style: TextStyle(
                      color: selected ? Colors.white : colors.textSecondary,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StepStatusPill extends StatelessWidget {
  const _StepStatusPill({
    required this.status,
    required this.count,
    required this.selected,
    required this.onTap,
  });

  final ProjectStepStatus status;
  final int count;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = ThemeHelper.colorsOf(context);
    final tone = projectStepStatusColor(status);
    final background = selected ? tone.withValues(alpha: 0.14) : colors.surface;
    final border = selected ? tone : colors.borderColor;

    return Material(
      color: background,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: border, width: selected ? 1.4 : 1),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 5,
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: tone,
                    shape: BoxShape.circle,
                  ),
                ),
                Text(
                  status.translationKey.tr(),
                  style: TextStyle(
                    color: selected ? tone : colors.textPrimary,
                    fontSize: 12,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
                if (count > 0)
                  Text(
                    '($count)',
                    style: TextStyle(
                      color: selected ? tone : colors.textSecondary,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
