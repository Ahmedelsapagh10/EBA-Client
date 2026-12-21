import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../config/themes/theme_helper.dart';
import '../../../../core/utils/app_colors.dart';
import '../../cubit/notes_cubit.dart';
import '../../data/model/inspection.dart';
import 'note_options.dart';

class NotesToolbar extends StatelessWidget {
  const NotesToolbar({
    required this.search,
    required this.data,
    required this.state,
    required this.results,
    super.key,
  });

  final TextEditingController search;
  final Inspection data;
  final NotesState state;
  final List<Observation> results;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<NotesCubit>();
    final colors = ThemeHelper.colorsOf(context);
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: colors.borderColor),
    );
    final button = IconButton.styleFrom(
      backgroundColor: colors.surface,
      minimumSize: const Size.square(40),
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      side: BorderSide(color: colors.borderColor),
    );
    final selected =
        results.isNotEmpty &&
        results.every((n) => state.selected.contains(n.code));
    return Column(
      spacing: 8,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          spacing: 8,
          children: [
            Expanded(
              child: TextField(
                controller: search,
                onChanged: cubit.search,
                style: const TextStyle(fontSize: 13),
                decoration: InputDecoration(
                  isDense: true,
                  contentPadding: const EdgeInsets.symmetric(vertical: 10),
                  prefixIconConstraints: const BoxConstraints(
                    minWidth: 40,
                    minHeight: 40,
                  ),
                  filled: true,
                  fillColor: colors.surface,
                  border: border,
                  enabledBorder: border,
                  prefixIcon: const Icon(Icons.search, size: 18),
                  hintText: 'project_notes_search'.tr(),
                  suffixIcon: state.query.isEmpty
                      ? null
                      : IconButton(
                          tooltip: 'clear_search'.tr(),
                          icon: const Icon(Icons.clear, size: 16),
                          onPressed: () => cubit.search(''),
                        ),
                ),
              ),
            ),
            IconButton.outlined(
              tooltip: 'filters'.tr(),
              style: button,
              icon: Badge(
                isLabelVisible: state.filters.isNotEmpty,
                label: Text('${state.filters.length}'),
                child: const Icon(Icons.filter_alt_outlined, size: 18),
              ),
              onPressed: () => showOptions(context, data, false),
            ),
            IconButton.outlined(
              tooltip: 'customize'.tr(),
              style: button,
              icon: const Icon(Icons.tune, size: 18),
              onPressed: () => showOptions(context, data, true),
            ),
          ],
        ),
        DecoratedBox(
          decoration: BoxDecoration(
            color: Color.alphaBlend(
              colors.textSecondary.withValues(alpha: .08),
              colors.surface,
            ),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Padding(
            padding: const EdgeInsets.all(3),
            child: Row(
              children: [
                for (final (mode, icon) in [
                  (NotesView.tree, Icons.account_tree_outlined),
                  (NotesView.list, Icons.format_list_bulleted),
                  (NotesView.matrix, Icons.grid_view_outlined),
                ])
                  Expanded(
                    child: Semantics(
                      selected: mode == state.view,
                      child: TextButton.icon(
                        style: TextButton.styleFrom(
                          backgroundColor: mode == state.view
                              ? colors.surface
                              : Colors.transparent,
                          foregroundColor: mode == state.view
                              ? colors.textPrimary
                              : colors.textSecondary,
                          padding: const EdgeInsets.symmetric(horizontal: 3),
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          minimumSize: const Size(0, 32),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        onPressed: () => cubit.view(mode),
                        icon: Icon(icon, size: 16),
                        label: Text(
                          mode.name.tr(),
                          style: const TextStyle(fontSize: 12),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
        if (state.view == NotesView.tree)
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              spacing: 6,
              children: [
                Text(
                  'notes_grouping'.tr(),
                  style: TextStyle(fontSize: 11, color: colors.textSecondary),
                ),
                for (final level in Grouping.values)
                  FilterChip(
                    showCheckmark: false,
                    visualDensity: VisualDensity.compact,
                    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    shape: const StadiumBorder(),
                    selectedColor: AppColors.primary49,
                    selected: state.levels.contains(level),
                    onSelected: (_) => cubit.toggleGroup(level),
                    label: Text(
                      state.levels.contains(level)
                          ? '${state.levels.indexOf(level) + 1}  ${level.name.tr()}'
                          : level.name.tr(),
                      style: TextStyle(
                        fontSize: 11,
                        color: state.levels.contains(level)
                            ? Colors.white
                            : colors.textSecondary,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        if (state.filters.isNotEmpty)
          ActiveNoteFilters(data: data, state: state),
        Wrap(
          spacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              'notes_result_count'.tr(
                args: ['${results.length}', '${data.notes.length}'],
              ),
              style: TextStyle(fontSize: 11, color: colors.textSecondary),
            ),
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(0, 32),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                foregroundColor: colors.textPrimary,
                backgroundColor: colors.surface,
                side: BorderSide(color: colors.borderColor),
              ),
              onPressed: results.isEmpty ? null : () => cubit.select(results),
              icon: Icon(selected ? Icons.remove_done : Icons.check, size: 16),
              label: Text((selected ? 'clear' : 'select_all').tr()),
            ),
          ],
        ),
      ],
    );
  }
}
