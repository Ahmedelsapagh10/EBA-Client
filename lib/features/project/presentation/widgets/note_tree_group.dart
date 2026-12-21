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
  const _GroupCheck({required this.notes, required this.selected});
  final List<Observation> notes;
  final Set<String> selected;
  @override
  Widget build(BuildContext context) {
    final count = notes.where((n) => selected.contains(n.code)).length;
    return Checkbox(
      tristate: true,
      visualDensity: VisualDensity.compact,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
      side: const BorderSide(color: Color(0xffc2cde0), width: 1.5),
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

  @override
  Widget build(BuildContext context) {
    final notes = widget.notes;
    final state = widget.state;
    final depth = widget.depth;
    final colors = ThemeHelper.colorsOf(context);
    final level = state.levels[depth];
    final primary = depth == 0;
    final foreground = primary ? Colors.white : colors.textPrimary;
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(12),
    );
    final first = notes.first;
    final label = switch (level) {
      Grouping.building => first.room.building,
      Grouping.floor => first.room.floor,
      Grouping.room => first.room.name,
      Grouping.specialty => first.specialty.name.tr(),
    };
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Expansible(
        key: PageStorageKey((state.levels.join(), widget.path.join('/'))),
        controller: _expansion,
        maintainState: false,
        headerBuilder: (context, animation) => Material(
          shape: shape,
          color: primary
              ? AppColors.primary49
              : depth == 1
              ? Color.alphaBlend(
                  AppColors.brandLight.withValues(alpha: .45),
                  colors.surface,
                )
              : colors.background,
          child: InkWell(
            customBorder: shape,
            onTap: () => _expansion.isExpanded
                ? _expansion.collapse()
                : _expansion.expand(),
            child: Padding(
              padding: const EdgeInsetsDirectional.only(end: 10),
              child: Row(
                spacing: 5,
                children: [
                  _GroupCheck(notes: notes, selected: state.selected),
                  Icon(
                    _expansion.isExpanded
                        ? Icons.expand_more
                        : Icons.chevron_right,
                    size: 16,
                    color: foreground,
                  ),
                  Flexible(
                    child: Text(
                      level.name.tr(),
                      style: TextStyle(fontSize: 10, color: foreground),
                    ),
                  ),
                  Expanded(
                    flex: 2,
                    child: Text(
                      label,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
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
                        color: severity.color,
                        foreground: Colors.white,
                      ),
                  _GroupCount(
                    count: notes.length,
                    color: foreground.withValues(alpha: .12),
                    foreground: foreground,
                  ),
                ],
              ),
            ),
          ),
        ),
        bodyBuilder: (context, animation) => Padding(
          padding: const EdgeInsetsDirectional.only(start: 12, top: 6),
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
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
      child: Text(
        '$count',
        style: TextStyle(
          color: foreground,
          fontSize: 10,
          fontWeight: FontWeight.w700,
        ),
      ),
    ),
  );
}
