import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../config/themes/theme_helper.dart';
import '../../../../core/utils/app_colors.dart';
import '../../data/model/inspection.dart';
import 'project_overview_sections.dart';

class ProjectRectificationSummary extends StatelessWidget {
  const ProjectRectificationSummary({
    required this.summary,
    required this.confirmationBreakdown,
    super.key,
  });

  final TechnicalNotesSummary? summary;
  final List<LabeledTicketCount> confirmationBreakdown;

  @override
  Widget build(BuildContext context) {
    if (summary?.hasRectificationStats != true &&
        confirmationBreakdown.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const ProjectSectionTitle(
          'rectification_summary',
          Icons.verified_outlined,
        ),
        _RectificationCard(
          summary: summary,
          confirmationBreakdown: confirmationBreakdown,
        ),
      ],
    );
  }
}

class ProjectNotesDistribution extends StatelessWidget {
  const ProjectNotesDistribution({required this.details, super.key});

  final TechnicalNotesDetails? details;

  @override
  Widget build(BuildContext context) {
    final specializations = details?.summaryOfSpecialization ?? const [];
    final floors = details?.summaryOfFloor ?? const [];
    if (specializations.isEmpty && floors.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const ProjectSectionTitle(
          'notes_distribution',
          Icons.donut_large_outlined,
        ),
        _TechnicalDistributionCard(
          specializations: specializations,
          floors: floors,
        ),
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

enum _DistributionTab { specialization, floor }

class _TechnicalDistributionCard extends StatefulWidget {
  const _TechnicalDistributionCard({
    required this.specializations,
    required this.floors,
  });

  final List<SpecializationNoteSummary> specializations;
  final List<FloorNoteSummary> floors;

  @override
  State<_TechnicalDistributionCard> createState() =>
      _TechnicalDistributionCardState();
}

class _TechnicalDistributionCardState
    extends State<_TechnicalDistributionCard> {
  late _DistributionTab _tab = widget.specializations.isNotEmpty
      ? _DistributionTab.specialization
      : _DistributionTab.floor;

  @override
  void didUpdateWidget(_TechnicalDistributionCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_tab == _DistributionTab.specialization &&
        widget.specializations.isEmpty &&
        widget.floors.isNotEmpty) {
      _tab = _DistributionTab.floor;
    } else if (_tab == _DistributionTab.floor &&
        widget.floors.isEmpty &&
        widget.specializations.isNotEmpty) {
      _tab = _DistributionTab.specialization;
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = ThemeHelper.colorsOf(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final hasBoth =
        widget.specializations.isNotEmpty && widget.floors.isNotEmpty;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? colors.borderColor : const Color(0xFFE7ECF4),
        ),
        boxShadow: isDark
            ? null
            : const [
                BoxShadow(
                  color: Color(0x0D152949),
                  blurRadius: 16,
                  offset: Offset(0, 4),
                ),
              ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          if (hasBoth)
            _DistributionSegmentBar(
              selected: _tab,
              onSelect: (next) => setState(() => _tab = next),
            ),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 180),
            child: _tab == _DistributionTab.specialization
                ? _SpecializationBreakdownList(
                    key: const ValueKey('spec'),
                    items: widget.specializations,
                  )
                : _FloorAccordionList(
                    key: const ValueKey('floor'),
                    items: widget.floors,
                  ),
          ),
        ],
      ),
    );
  }
}

class _DistributionSegmentBar extends StatelessWidget {
  const _DistributionSegmentBar({
    required this.selected,
    required this.onSelect,
  });

  final _DistributionTab selected;
  final ValueChanged<_DistributionTab> onSelect;

  @override
  Widget build(BuildContext context) {
    final colors = ThemeHelper.colorsOf(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final trackColor = isDark
        ? colors.background.withValues(alpha: .75)
        : const Color(0xFFEEF2F7);

    Widget buildTab(_DistributionTab tab, String labelKey) {
      final isSelected = selected == tab;
      return Expanded(
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => onSelect(tab),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
            decoration: BoxDecoration(
              color: isSelected ? colors.surface : Colors.transparent,
              borderRadius: BorderRadius.circular(10),
              boxShadow: isSelected && !isDark
                  ? const [
                      BoxShadow(
                        color: Color(0x12152949),
                        blurRadius: 6,
                        offset: Offset(0, 2),
                      ),
                    ]
                  : null,
            ),
            child: Text(
              labelKey.tr(),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                color: isSelected
                    ? (isDark ? colors.textPrimary : AppColors.primary49)
                    : colors.textSecondary,
              ),
            ),
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: trackColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        spacing: 4,
        children: [
          buildTab(_DistributionTab.specialization, 'by_specialization_tab'),
          buildTab(_DistributionTab.floor, 'by_floor_tab'),
        ],
      ),
    );
  }
}

class _SpecializationBreakdownList extends StatelessWidget {
  const _SpecializationBreakdownList({required this.items, super.key});

  final List<SpecializationNoteSummary> items;

  @override
  Widget build(BuildContext context) {
    final colors = ThemeHelper.colorsOf(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final maxTickets = items.fold<int>(
      1,
      (prev, item) => math.max(prev, item.totalTickets),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (index, item) in items.indexed) ...[
          if (index != 0)
            Divider(
              height: 18,
              color: colors.borderColor.withValues(alpha: .55),
            ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 7,
            children: [
              Row(
                spacing: 8,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: Text(
                      item.specializationName,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: isDark
                            ? colors.textPrimary
                            : AppColors.primary49,
                      ),
                    ),
                  ),
                  if (item.degrees.isNotEmpty)
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      spacing: 7,
                      children: [
                        for (final degree in item.degrees)
                          if (degree.totalTickets > 0)
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              spacing: 3,
                              children: [
                                Container(
                                  width: 6.5,
                                  height: 6.5,
                                  decoration: BoxDecoration(
                                    color: degree.color ?? AppColors.primary,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                Text(
                                  '${degree.totalTickets}',
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w700,
                                    color: degree.color ?? AppColors.primary,
                                    fontFeatures: const [
                                      FontFeature.tabularFigures(),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                      ],
                    ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: isDark
                          ? colors.background
                          : const Color(0xFFE7EEF9),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      '${item.totalTickets}',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: isDark
                            ? colors.textPrimary
                            : AppColors.primary49,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                ],
              ),
              _SeverityStackedBar(
                degrees: item.degrees,
                totalTickets: item.totalTickets,
                maxTickets: maxTickets,
              ),
              if (item.confirmationDegrees.isNotEmpty)
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: [
                    for (final confirm in item.confirmationDegrees)
                      _ConfirmationMiniPill(
                        label: '${confirm.degreeName}: ${confirm.totalTickets}',
                        color: confirm.color ?? AppColors.secondPrimary,
                      ),
                  ],
                ),
            ],
          ),
        ],
      ],
    );
  }
}

class _SeverityStackedBar extends StatelessWidget {
  const _SeverityStackedBar({
    required this.degrees,
    required this.totalTickets,
    required this.maxTickets,
  });

  final List<DegreeBreakdown> degrees;
  final int totalTickets;
  final int maxTickets;

  @override
  Widget build(BuildContext context) {
    final colors = ThemeHelper.colorsOf(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final trackColor = isDark ? colors.background : const Color(0xFFEEF2F7);
    final activeDegrees = degrees.where((d) => d.totalTickets > 0).toList();

    if (activeDegrees.isNotEmpty) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(999),
        child: Container(
          height: 8,
          color: trackColor,
          child: Row(
            spacing: 2,
            children: [
              for (final degree in activeDegrees)
                Expanded(
                  flex: degree.totalTickets,
                  child: ColoredBox(
                    color: degree.color ?? AppColors.primary,
                    child: const SizedBox.expand(),
                  ),
                ),
            ],
          ),
        ),
      );
    }

    final ratio = totalTickets <= 0
        ? 0.0
        : (totalTickets / maxTickets).clamp(0.08, 1.0);
    return ClipRRect(
      borderRadius: BorderRadius.circular(999),
      child: Container(
        height: 8,
        color: trackColor,
        alignment: AlignmentDirectional.centerStart,
        child: FractionallySizedBox(
          widthFactor: ratio,
          child: const ColoredBox(
            color: AppColors.primary,
            child: SizedBox.expand(),
          ),
        ),
      ),
    );
  }
}

class _ConfirmationMiniPill extends StatelessWidget {
  const _ConfirmationMiniPill({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 10.5,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }
}

class _FloorAccordionList extends StatefulWidget {
  const _FloorAccordionList({required this.items, super.key});

  final List<FloorNoteSummary> items;

  @override
  State<_FloorAccordionList> createState() => _FloorAccordionListState();
}

class _FloorAccordionListState extends State<_FloorAccordionList> {
  late final Set<int> _expanded = {_defaultExpandedIndex()};

  int _defaultExpandedIndex() {
    final firstWithNotes = widget.items.indexWhere(
      (floor) => floor.totalObservations > 0 || floor.spaces.isNotEmpty,
    );
    return firstWithNotes >= 0 ? firstWithNotes : 0;
  }

  void _toggle(int index) {
    setState(() {
      if (!_expanded.remove(index)) {
        _expanded.add(index);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        for (final (index, floor) in widget.items.indexed)
          _FloorAccordionItem(
            floor: floor,
            expanded: _expanded.contains(index),
            isDark: isDark,
            onToggle: () => _toggle(index),
          ),
      ],
    );
  }
}

class _FloorAccordionItem extends StatelessWidget {
  const _FloorAccordionItem({
    required this.floor,
    required this.expanded,
    required this.isDark,
    required this.onToggle,
  });

  final FloorNoteSummary floor;
  final bool expanded;
  final bool isDark;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final colors = ThemeHelper.colorsOf(context);
    final isRtl = Directionality.of(context) == ui.TextDirection.rtl;
    final sortedSpaces = [...floor.spaces]
      ..sort((a, b) => b.totalTickets.compareTo(a.totalTickets));
    final maxSpaceTickets = sortedSpaces.fold<int>(
      1,
      (prev, space) => math.max(prev, space.totalTickets),
    );
    final hasNotes = floor.totalObservations > 0;
    final headerBg = expanded
        ? (isDark
              ? colors.background.withValues(alpha: .7)
              : const Color(0xFFF4F7FC))
        : colors.surface;

    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark ? colors.borderColor : const Color(0xFFE3E9F2),
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Material(
            color: headerBg,
            child: InkWell(
              onTap: sortedSpaces.isEmpty ? null : onToggle,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                child: Row(
                  spacing: 8,
                  children: [
                    if (sortedSpaces.isNotEmpty)
                      AnimatedRotation(
                        turns: expanded ? (isRtl ? -0.25 : 0.25) : 0.0,
                        duration: const Duration(milliseconds: 160),
                        child: Icon(
                          Icons.arrow_forward_ios,
                          size: 12,
                          color: expanded
                              ? AppColors.primary
                              : colors.textSecondary,
                        ),
                      ),
                    Expanded(
                      child: Text(
                        floor.displayTitle,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: isDark
                              ? colors.textPrimary
                              : AppColors.primary49,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 2.5,
                      ),
                      decoration: BoxDecoration(
                        color: hasNotes
                            ? AppColors.secondPrimary
                            : (isDark
                                  ? colors.background
                                  : const Color(0xFFE7EEF9)),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        '${floor.totalObservations}',
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: hasNotes
                              ? Colors.white
                              : (isDark
                                    ? colors.textSecondary
                                    : AppColors.primary49),
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (expanded && sortedSpaces.isNotEmpty)
            Container(
              decoration: BoxDecoration(
                border: Border(
                  top: BorderSide(
                    color: colors.borderColor.withValues(alpha: .5),
                  ),
                ),
              ),
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
              child: Column(
                spacing: 8,
                children: [
                  for (final space in sortedSpaces)
                    _SpaceCountRow(
                      space: space,
                      maxTickets: maxSpaceTickets,
                      isDark: isDark,
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _SpaceCountRow extends StatelessWidget {
  const _SpaceCountRow({
    required this.space,
    required this.maxTickets,
    required this.isDark,
  });

  final SpaceNoteSummary space;
  final int maxTickets;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final colors = ThemeHelper.colorsOf(context);
    final active = space.totalTickets > 0;
    final ratio = active
        ? (space.totalTickets / maxTickets).clamp(0.12, 1.0)
        : 0.0;

    return Row(
      spacing: 10,
      children: [
        Expanded(
          child: Text(
            space.spaceName,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: active ? FontWeight.w600 : FontWeight.w400,
              color: active
                  ? (isDark ? colors.textPrimary : AppColors.primary49)
                  : colors.textSecondary,
            ),
          ),
        ),
        if (active)
          SizedBox(
            width: 64,
            height: 6,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: Container(
                color: isDark ? colors.background : const Color(0xFFEEF2F7),
                alignment: AlignmentDirectional.centerStart,
                child: FractionallySizedBox(
                  widthFactor: ratio,
                  child: const ColoredBox(
                    color: AppColors.secondPrimary,
                    child: SizedBox.expand(),
                  ),
                ),
              ),
            ),
          ),
        SizedBox(
          width: 22,
          child: Text(
            '${space.totalTickets}',
            textAlign: TextAlign.end,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: active ? FontWeight.w700 : FontWeight.w500,
              color: active
                  ? (isDark ? colors.textPrimary : AppColors.primary49)
                  : colors.textSecondary,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
      ],
    );
  }
}
