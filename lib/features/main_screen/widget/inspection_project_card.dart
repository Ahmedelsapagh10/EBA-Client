import 'dart:ui' as ui;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../config/themes/theme_helper.dart';
import '../../../core/utils/app_colors.dart';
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

  @override
  Widget build(BuildContext context) {
    final colors = ThemeHelper.colorsOf(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final fmt = DateFormat.yMMMd('en');
    final subtitle = [
      project.location,
      project.propertyType,
    ].where((part) => part.trim().isNotEmpty).join(' · ');
    final statusText = _statusText();
    final titleColor = isDark ? colors.textPrimary : AppColors.primary49;
    final statusBg = isDark ? colors.surface : Colors.white;

    final metaChips = <Widget>[
      if (project.package.trim().isNotEmpty)
        _MetaChip(
          icon: Icons.verified_user_outlined,
          label: 'requested_package_badge'.tr(args: [project.package]),
        ),
      if (project.inspectionReport case final report?)
        _MetaChip(
          icon: Icons.description_outlined,
          label: 'card_inspection_label'.tr(),
          version: report.version,
        )
      else if (project.inspectionDate case final date?)
        _MetaChip(icon: Icons.calendar_today_outlined, label: fmt.format(date)),
      if (project.confirmationReport case final report?)
        _MetaChip(
          icon: Icons.description_outlined,
          label: 'card_confirmation_label'.tr(),
          version: report.version,
        ),
      if (project.observationCount > 0)
        _MetaChip(
          icon: Icons.format_list_bulleted,
          label: 'card_observations_count'.tr(
            args: ['${project.observationCount}'],
          ),
        ),
    ];

    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isDark ? colors.borderColor : const Color(0xFFEDF0F5),
        ),
        boxShadow: isDark
            ? null
            : const [
                BoxShadow(
                  color: Color(0x14152949),
                  blurRadius: 24,
                  offset: Offset(0, 6),
                ),
              ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onOpen,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Stack(
                children: [
                  ProjectCover(project: project, height: 154),
                  PositionedDirectional(
                    start: 12,
                    end: 82,
                    top: 12,
                    child: Align(
                      alignment: AlignmentDirectional.topStart,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: statusBg,
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: const [
                            BoxShadow(
                              color: Color(0x1A000000),
                              blurRadius: 8,
                              offset: Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          spacing: 6,
                          children: [
                            Container(
                              width: 7,
                              height: 7,
                              decoration: BoxDecoration(
                                color: _statusColor,
                                shape: BoxShape.circle,
                              ),
                            ),
                            Flexible(
                              child: Text(
                                statusText,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: _statusColor,
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w700,
                                  height: 1.2,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  PositionedDirectional(
                    end: 12,
                    top: 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: statusBg.withValues(alpha: 0.92),
                        borderRadius: BorderRadius.circular(8),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x14000000),
                            blurRadius: 6,
                            offset: Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Directionality(
                        textDirection: ui.TextDirection.ltr,
                        child: Text(
                          project.id,
                          style: TextStyle(
                            color: titleColor,
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      project.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: titleColor,
                        fontSize: 16.5,
                        fontWeight: FontWeight.w700,
                        height: 1.35,
                      ),
                    ),
                    if (subtitle.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: 4,
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(top: 2),
                            child: Icon(
                              Icons.location_on_outlined,
                              size: 15,
                              color: colors.textSecondary,
                            ),
                          ),
                          Expanded(
                            child: Text(
                              subtitle,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: colors.textSecondary,
                                fontSize: 12.5,
                                height: 1.4,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                    if (metaChips.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      Wrap(spacing: 8, runSpacing: 8, children: metaChips),
                    ],
                    const SizedBox(height: 14),
                    _ProgressBars(project: project),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MetaChip extends StatelessWidget {
  const _MetaChip({required this.icon, required this.label, this.version});

  final IconData icon;
  final String label;
  final String? version;

  @override
  Widget build(BuildContext context) {
    final colors = ThemeHelper.colorsOf(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final chipBg = isDark
        ? colors.background.withValues(alpha: 0.7)
        : const Color(0xFFF2F5FA);
    final textColor = isDark ? colors.textPrimary : const Color(0xFF45526A);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: chipBg,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 5,
        children: [
          Icon(icon, size: 14.5, color: textColor),
          Text(
            label,
            style: TextStyle(
              color: textColor,
              fontSize: 11.5,
              fontWeight: FontWeight.w500,
              height: 1.25,
            ),
          ),
          if (version != null && version!.trim().isNotEmpty)
            Directionality(
              textDirection: ui.TextDirection.ltr,
              child: Text(
                version!,
                style: TextStyle(
                  color: isDark ? colors.textPrimary : AppColors.primary49,
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _ProgressBars extends StatelessWidget {
  const _ProgressBars({required this.project});

  final InspectionProject project;

  @override
  Widget build(BuildContext context) {
    final colors = ThemeHelper.colorsOf(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final pendingColor = isDark ? colors.borderColor : const Color(0xFFE6EBF2);
    final steps = project.steps;

    Color colorForStep(ProjectStep step) {
      return switch (step.stepStatus) {
        ProjectStepStatus.completed => AppColors.secondPrimary,
        ProjectStepStatus.inProgress => projectStepStatusColor(
          ProjectStepStatus.inProgress,
        ),
        ProjectStepStatus.pending || null => pendingColor,
      };
    }

    if (steps.isNotEmpty) {
      return Row(
        spacing: 5,
        children: [
          for (final step in steps)
            Expanded(
              child: Container(
                height: 5,
                decoration: BoxDecoration(
                  color: colorForStep(step),
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
        ],
      );
    }

    return Row(
      spacing: 5,
      children: [
        for (int i = 0; i < 6; i++)
          Expanded(
            child: Container(
              height: 5,
              decoration: BoxDecoration(
                color: i < project.status.progress
                    ? AppColors.secondPrimary
                    : pendingColor,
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
    final fallback = const _BlueprintCoverFallback();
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

class _BlueprintCoverFallback extends StatelessWidget {
  const _BlueprintCoverFallback();

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [Color(0xFF1D355B), Color(0xFF152949), Color(0xFF10203A)],
        ),
      ),
      child: CustomPaint(painter: _BlueprintBuildingPainter()),
    );
  }
}

class _BlueprintBuildingPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final gridPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.05)
      ..strokeWidth = 1;
    const step = 22.0;
    for (double x = 0; x < size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), gridPaint);
    }
    for (double y = 0; y < size.height; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    final linePaint = Paint()
      ..color = const Color(0xFF7FA2D6).withValues(alpha: 0.34)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.25;
    final fillPaint = Paint()
      ..color = const Color(0xFF234070).withValues(alpha: 0.45)
      ..style = PaintingStyle.fill;

    final left = size.width * 0.14;
    final right = size.width * 0.86;
    final top = size.height * 0.16;
    final bottom = size.height;
    final split = size.width * 0.56;

    // Main left/front facade
    final mainPath = Path()
      ..moveTo(left, bottom)
      ..lineTo(left, top + 16)
      ..lineTo(split, top)
      ..lineTo(split, bottom)
      ..close();
    canvas.drawPath(mainPath, fillPaint);
    canvas.drawPath(mainPath, linePaint);

    // Side wing facade
    final wingPath = Path()
      ..moveTo(split, top)
      ..lineTo(right, top + 24)
      ..lineTo(right, bottom)
      ..lineTo(split, bottom)
      ..close();
    canvas.drawPath(wingPath, linePaint);

    // Vertical structural columns & window mullions
    for (int i = 1; i <= 4; i++) {
      final t = i / 5;
      final x = left + (split - left) * t;
      final yTop = (top + 16) - 16 * t;
      canvas.drawLine(Offset(x, yTop), Offset(x, bottom), linePaint);
    }
    for (int i = 1; i <= 3; i++) {
      final t = i / 4;
      final x = split + (right - split) * t;
      final yTop = top + 24 * t;
      canvas.drawLine(Offset(x, yTop), Offset(x, bottom), linePaint);
    }

    // Horizontal floor slabs
    for (int floor = 1; floor <= 3; floor++) {
      final ratio = floor / 4;
      final yLeft = (top + 16) + (bottom - (top + 16)) * ratio;
      final yMid = top + (bottom - top) * ratio;
      final yRight = (top + 24) + (bottom - (top + 24)) * ratio;
      canvas.drawLine(Offset(left, yLeft), Offset(split, yMid), linePaint);
      canvas.drawLine(Offset(split, yMid), Offset(right, yRight), linePaint);
    }

    // Subtle accent diagonal guideline
    final accentPaint = Paint()
      ..color = AppColors.secondPrimary.withValues(alpha: 0.25)
      ..strokeWidth = 1;
    canvas.drawLine(
      Offset(0, size.height * 0.84),
      Offset(size.width, size.height * 0.62),
      accentPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
