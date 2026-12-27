import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../config/themes/theme_helper.dart';
import '../../../../core/utils/app_colors.dart';
import '../../data/model/inspection.dart';
import 'project_overview_sections.dart';

class ProjectTechnicalBreakdown extends StatelessWidget {
  const ProjectTechnicalBreakdown({
    required this.summary,
    required this.details,
    super.key,
  });

  final TechnicalNotesSummary? summary;
  final TechnicalNotesDetails? details;

  @override
  Widget build(BuildContext context) {
    final showRectification =
        summary?.hasRectificationStats == true ||
        (details?.summaryOfConfirmationVisit.isNotEmpty == true);
    final specializations = details?.summaryOfSpecialization ?? const [];
    final floors = details?.summaryOfFloor ?? const [];

    if (!showRectification && specializations.isEmpty && floors.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (showRectification) ...[
          const ProjectSectionTitle(
            'rectification_summary',
            Icons.verified_outlined,
          ),
          _RectificationCard(
            summary: summary,
            confirmationBreakdown:
                details?.summaryOfConfirmationVisit ?? const [],
          ),
        ],
        if (specializations.isNotEmpty) ...[
          const ProjectSectionTitle(
            'by_specialization',
            Icons.category_outlined,
          ),
          _SpecializationCard(items: specializations),
        ],
        if (floors.isNotEmpty) ...[
          const ProjectSectionTitle(
            'by_floor_and_spaces',
            Icons.meeting_room_outlined,
          ),
          _FloorsCard(items: floors),
        ],
      ],
    );
  }
}

class _RectificationCard extends StatelessWidget {
  const _RectificationCard({
    required this.summary,
    required this.confirmationBreakdown,
  });

  final TechnicalNotesSummary? summary;
  final List<LabeledTicketCount> confirmationBreakdown;

  @override
  Widget build(BuildContext context) {
    final colors = ThemeHelper.colorsOf(context);
    final rectified = summary?.rectifiedRatio.intValue ?? 0;
    final partial = summary?.partiallyRectifiedRatio.intValue ?? 0;
    final notRectified = summary?.notRectifiedRatio.intValue ?? 0;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colors.borderColor.withValues(alpha: .65)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          if (summary?.hasRectificationStats == true) ...[
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: SizedBox(
                height: 8,
                child: Row(
                  children: [
                    if (rectified > 0)
                      Expanded(
                        flex: rectified,
                        child: ColoredBox(
                          color:
                              summary?.rectifiedRatio.color ??
                              const Color(0xFF16A34A),
                        ),
                      ),
                    if (partial > 0)
                      Expanded(
                        flex: partial,
                        child: ColoredBox(
                          color:
                              summary?.partiallyRectifiedRatio.color ??
                              AppColors.warning09,
                        ),
                      ),
                    if (notRectified > 0)
                      Expanded(
                        flex: notRectified,
                        child: ColoredBox(
                          color:
                              summary?.notRectifiedRatio.color ?? AppColors.red,
                        ),
                      ),
                  ],
                ),
              ),
            ),
            Row(
              spacing: 8,
              children: [
                _RatioBadge(
                  label: 'rectified_label'.tr(),
                  value: '$rectified%',
                  color:
                      summary?.rectifiedRatio.color ?? const Color(0xFF16A34A),
                ),
                _RatioBadge(
                  label: 'partially_rectified_label'.tr(),
                  value: '$partial%',
                  color:
                      summary?.partiallyRectifiedRatio.color ??
                      AppColors.warning09,
                ),
                _RatioBadge(
                  label: 'not_rectified_label'.tr(),
                  value: '$notRectified%',
                  color: summary?.notRectifiedRatio.color ?? AppColors.red,
                ),
              ],
            ),
          ],
          if (confirmationBreakdown.isNotEmpty)
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                for (final item in confirmationBreakdown)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: colors.background,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: colors.borderColor),
                    ),
                    child: Text(
                      '${item.label}: ${item.totalTickets}',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: colors.textPrimary,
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

class _RatioBadge extends StatelessWidget {
  const _RatioBadge({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final colors = ThemeHelper.colorsOf(context);
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          spacing: 2,
          children: [
            Text(
              value,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
            Text(
              label,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 10.5, color: colors.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
}

class _SpecializationCard extends StatelessWidget {
  const _SpecializationCard({required this.items});

  final List<SpecializationNoteSummary> items;

  @override
  Widget build(BuildContext context) {
    final colors = ThemeHelper.colorsOf(context);
    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colors.borderColor.withValues(alpha: .65)),
      ),
      child: Column(
        children: [
          for (final (index, item) in items.indexed) ...[
            if (index != 0)
              Divider(
                height: 1,
                color: colors.borderColor.withValues(alpha: .55),
              ),
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 8,
                children: [
                  Row(
                    spacing: 8,
                    children: [
                      Expanded(
                        child: Text(
                          item.specializationName,
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                            color: colors.textPrimary,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.brandLight,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          '${item.totalTickets}',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: AppColors.primary49,
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (item.degrees.isNotEmpty ||
                      item.confirmationDegrees.isNotEmpty)
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        for (final degree in item.degrees)
                          _DegreeChip(
                            label:
                                '${degree.degreeName}: ${degree.totalTickets} (${degree.percentage}%)',
                            color: degree.color ?? AppColors.primary,
                          ),
                        for (final confirm in item.confirmationDegrees)
                          _DegreeChip(
                            label:
                                '${confirm.degreeName}: ${confirm.totalTickets}',
                            color: confirm.color ?? AppColors.secondPrimary,
                          ),
                      ],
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

class _DegreeChip extends StatelessWidget {
  const _DegreeChip({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.25)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 5,
        children: [
          Icon(Icons.circle, size: 7, color: color),
          Text(
            label,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class _FloorsCard extends StatelessWidget {
  const _FloorsCard({required this.items});

  final List<FloorNoteSummary> items;

  @override
  Widget build(BuildContext context) {
    final colors = ThemeHelper.colorsOf(context);
    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colors.borderColor.withValues(alpha: .65)),
      ),
      child: Column(
        children: [
          for (final (index, floor) in items.indexed) ...[
            if (index != 0)
              Divider(
                height: 1,
                color: colors.borderColor.withValues(alpha: .55),
              ),
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 8,
                children: [
                  Row(
                    spacing: 8,
                    children: [
                      Expanded(
                        child: Text(
                          floor.displayTitle,
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                            color: colors.textPrimary,
                          ),
                        ),
                      ),
                      Text(
                        '${floor.totalObservations}',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: floor.totalObservations > 0
                              ? AppColors.primary
                              : colors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                  if (floor.spaces.isNotEmpty)
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        for (final space in floor.spaces)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: colors.background,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: colors.borderColor),
                            ),
                            child: Text(
                              '${space.spaceName} (${space.totalTickets})',
                              style: TextStyle(
                                fontSize: 11.5,
                                color: space.totalTickets > 0
                                    ? colors.textPrimary
                                    : colors.textSecondary,
                                fontWeight: space.totalTickets > 0
                                    ? FontWeight.w600
                                    : FontWeight.w400,
                              ),
                            ),
                          ),
                      ],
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
