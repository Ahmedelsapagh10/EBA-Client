import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../config/themes/theme_helper.dart';
import '../../../../core/utils/app_colors.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/model/inspection.dart';
import '../../cubit/project_cubit.dart';

class ProjectSectionTitle extends StatelessWidget {
  const ProjectSectionTitle(this.label, this.icon, {super.key});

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

class ProjectStatusCard extends StatelessWidget {
  const ProjectStatusCard({
    required this.icon,
    required this.title,
    required this.description,
    this.highlighted = false,
    this.action,
    super.key,
  });

  final IconData icon;
  final String title, description;
  final bool highlighted;
  final Widget? action;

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
                  title,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: highlighted && !dark
                        ? AppColors.primary49
                        : colors.textSecondary,
                  ),
                ),
                Text(
                  description,
                  style: TextStyle(
                    fontSize: 12,
                    height: 1.5,
                    color: colors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          ?action,
        ],
      ),
    );
  }
}

class ObservationSummary extends StatelessWidget {
  const ObservationSummary({
    required this.data,
    required this.confirmed,
    super.key,
  });
  final Inspection data;
  final bool confirmed;

  @override
  Widget build(BuildContext context) {
    final colors = ThemeHelper.colorsOf(context);
    final summary = data.summary;
    final highColor = summary?.high.color ?? AppColors.red;
    final midColor = summary?.medium.color ?? AppColors.warning09;
    final lowColor = summary?.low.color ?? AppColors.success59;
    return IntrinsicHeight(
      child: Row(
        spacing: 8,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (value, label, color) in [
            (
              '${data.totalNotesCount}',
              'project_notes_total',
              colors.textPrimary,
            ),
            (
              '${data.severityCount(Severity.high)}',
              'project_notes_high',
              highColor,
            ),
            ('${data.severityCount(Severity.mid)}', 'mid', midColor),
            if (confirmed)
              ('${data.repairRate}%', 'repair_rate', colors.secondary)
            else
              ('${data.severityCount(Severity.low)}', 'low', lowColor),
          ])
            Expanded(
              child: Material(
                color: colors.surface,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                  side: BorderSide(color: colors.borderColor),
                ),
                child: InkWell(
                  borderRadius: BorderRadius.circular(14),
                  onTap: data.notes.isEmpty
                      ? null
                      : () =>
                            context.read<ProjectCubit>().tab(ProjectTab.notes),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 4,
                      vertical: 12,
                    ),
                    child: Column(
                      spacing: 6,
                      children: [
                        Text(
                          value,
                          style: TextStyle(
                            color: color,
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        ConstrainedBox(
                          constraints: const BoxConstraints(minHeight: 34),
                          child: Text(
                            label.tr(),
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: colors.textSecondary,
                              fontSize: 11,
                            ),
                          ),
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
