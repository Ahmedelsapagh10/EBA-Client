import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../config/themes/theme_helper.dart';
import '../../../../core/utils/app_colors.dart';
import '../../cubit/notes_cubit.dart';
import '../../data/model/inspection.dart';
import 'location_pin.dart';
import 'note_card.dart';

class _GroupCheck extends StatelessWidget {
  const _GroupCheck({
    required this.notes,
    required this.selected,
    required this.onDark,
  });
  final List<Observation> notes;
  final Set<String> selected;
  final bool onDark;
  @override
  Widget build(BuildContext context) {
    final count = notes.where((n) => selected.contains(n.code)).length;
    return Checkbox(
      tristate: true,
      visualDensity: VisualDensity.compact,
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
      side: BorderSide(
        color: onDark ? Colors.white60 : const Color(0xffc2cde0),
        width: 1.5,
      ),
      value: count == 0
          ? false
          : count == notes.length
          ? true
          : null,
      onChanged: (_) => context.read<NotesCubit>().select(notes),
    );
  }
}

class NoteTreeGroup extends StatefulWidget {
  const NoteTreeGroup({
    required this.notes,
    required this.state,
    required this.path,
    this.depth = 0,
    super.key,
  });
  final List<Observation> notes;
  final NotesState state;
  final List<String> path;
  final int depth;
  @override
  State<NoteTreeGroup> createState() => _GroupState();
}

class _GroupState extends State<NoteTreeGroup> {
  late final _expansion = ExpansibleController();

  @override
  void initState() {
    super.initState();
    if (widget.depth < 2) _expansion.expand();
  }

  @override
  void dispose() {
    _expansion.dispose();
    super.dispose();
  }

  Color _headerColor(BuildContext context, int depth) {
    final colors = ThemeHelper.colorsOf(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return switch (depth) {
      0 => AppColors.primary49,
      1 =>
        isDark
            ? Color.alphaBlend(
                AppColors.brandLight.withValues(alpha: .16),
                colors.surface,
              )
            : const Color(0xFFE7EEF9),
      2 =>
        isDark
            ? Color.alphaBlend(
                AppColors.brandLight.withValues(alpha: .08),
                colors.surface,
              )
            : const Color(0xFFF3F6FB),
      _ => colors.surface,
    };
  }

  Color _severityColorFor(List<Observation> notes, Severity severity) {
    for (final note in notes) {
      if (note.severity == severity && note.serverSeverityColor != null) {
        return note.serverSeverityColor!;
      }
    }
    return severity.color;
  }

  @override
  Widget build(BuildContext context) {
    final notes = widget.notes;
    final state = widget.state;
    final depth = widget.depth;
    final colors = ThemeHelper.colorsOf(context);
    final level = state.levels[depth];
    final primary = depth == 0;
    final foreground = primary ? Colors.white : colors.textPrimary;
    final isRtl = Directionality.of(context) == ui.TextDirection.rtl;
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(12),
      side: depth >= 3
          ? BorderSide(color: colors.borderColor)
          : BorderSide.none,
    );
    final first = notes.first;
    final label = switch (level) {
      Grouping.building => first.room.building,
      Grouping.floor => first.room.floor,
      Grouping.room => first.room.name,
      Grouping.specialty => first.specialtyLabel ?? first.specialty.name.tr(),
    };
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Expansible(
        key: PageStorageKey((state.levels.join(), widget.path.join('/'))),
        controller: _expansion,
        maintainState: false,
        headerBuilder: (context, animation) => Material(
          shape: shape,
          color: _headerColor(context, depth),
          child: InkWell(
            customBorder: shape,
            onTap: () => _expansion.isExpanded
                ? _expansion.collapse()
                : _expansion.expand(),
            child: Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(4, 6, 10, 6),
              child: Row(
                spacing: 6,
                children: [
                  _GroupCheck(
                    notes: notes,
                    selected: state.selected,
                    onDark: primary,
                  ),
                  AnimatedBuilder(
                    animation: animation,
                    builder: (_, child) => Transform.rotate(
                      angle:
                          (isRtl ? -math.pi / 2 : math.pi / 2) *
                          animation.value,
                      child: child,
                    ),
                    child: Icon(
                      Icons.arrow_forward_ios,
                      size: 12,
                      color: foreground.withValues(alpha: .85),
                    ),
                  ),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: foreground.withValues(alpha: primary ? .16 : .08),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      child: Text(
                        level.name.tr(),
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: foreground.withValues(
                            alpha: primary ? .92 : .75,
                          ),
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      label,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: foreground,
                      ),
                    ),
                  ),
                  for (final severity in Severity.values)
                    if (notes.any((note) => note.severity == severity))
                      _GroupCount(
                        count: notes
                            .where((note) => note.severity == severity)
                            .length,
                        color: _severityColorFor(notes, severity),
                        foreground: Colors.white,
                      ),
                  _GroupCount(
                    count: notes.length,
                    color: foreground.withValues(alpha: primary ? .18 : .1),
                    foreground: foreground,
                  ),
                ],
              ),
            ),
          ),
        ),
        bodyBuilder: (context, animation) => Padding(
          padding: const EdgeInsetsDirectional.only(start: 8, top: 6),
          child: DecoratedBox(
            decoration: BoxDecoration(
              border: BorderDirectional(
                start: BorderSide(color: colors.borderColor, width: 1.5),
              ),
            ),
            child: Padding(
              padding: const EdgeInsetsDirectional.only(start: 8),
              child: Column(
                children: depth + 1 == state.levels.length
                    ? [
                        for (final n in notes)
                          NoteCard(note: n, display: state.display),
                      ]
                    : [
                        for (final group in groupNotes(
                          notes,
                          state.levels[depth + 1],
                        ).entries)
                          NoteTreeGroup(
                            key: ValueKey(group.key),
                            notes: group.value,
                            state: state,
                            depth: depth + 1,
                            path: [...widget.path, group.key],
                          ),
                      ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _GroupCount extends StatelessWidget {
  const _GroupCount({
    required this.count,
    required this.color,
    required this.foreground,
  });
  final int count;
  final Color color, foreground;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(6),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
      child: Text(
        '$count',
        style: TextStyle(
          color: foreground,
          fontSize: 10.5,
          fontWeight: FontWeight.w700,
        ),
      ),
    ),
  );
}
