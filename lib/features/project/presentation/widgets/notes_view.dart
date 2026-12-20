import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:easy_localization/easy_localization.dart';
import '../../../../core/utils/app_colors.dart';

import '../../cubit/notes_cubit.dart';
import '../../data/model/inspection.dart';
import 'note_card.dart';
import 'note_options.dart';
import 'note_matrix.dart';

class NotesViewPanel extends StatefulWidget {
  const NotesViewPanel({required this.data, super.key});
  final Inspection data;
  @override
  State<NotesViewPanel> createState() => _NotesViewPanelState();
}

class _NotesViewPanelState extends State<NotesViewPanel> {
  late final _search = TextEditingController(
    text: context.read<NotesCubit>().state.query,
  );
  bool? _expanded;
  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<NotesCubit>();
    return BlocConsumer<NotesCubit, NotesState>(
      listener: (_, state) {
        if (state.query.isEmpty && _search.text.isNotEmpty) _search.clear();
      },
      builder: (context, state) {
        final notes = state.apply(widget.data.notes, (s) => s.tr());
        final tree = state.view == NotesView.tree && state.levels.isNotEmpty;
        final groups = tree
            ? groupNotes(notes, state.levels.first).values.toList()
            : [];
        return CustomScrollView(
          key: PageStorageKey(state.view),
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _search,
                            decoration: InputDecoration(
                              prefixIcon: const Icon(Icons.search),
                              hintText: 'search_notes'.tr(),
                              suffixIcon: state.query.isEmpty
                                  ? null
                                  : IconButton(
                                      icon: const Icon(Icons.clear),
                                      onPressed: () => cubit.search(''),
                                    ),
                            ),
                            onChanged: cubit.search,
                          ),
                        ),
                        IconButton(
                          tooltip: 'filters'.tr(),
                          icon: Badge(
                            isLabelVisible: state.filters.isNotEmpty,
                            label: Text('${state.filters.length}'),
                            child: const Icon(Icons.filter_list),
                          ),
                          onPressed: () =>
                              showOptions(context, widget.data, false),
                        ),
                        IconButton(
                          tooltip: 'customize'.tr(),
                          icon: const Icon(Icons.tune),
                          onPressed: () =>
                              showOptions(context, widget.data, true),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      width: double.infinity,
                      child: SegmentedButton<NotesView>(
                        showSelectedIcon: false,
                        segments: [
                          for (final v in NotesView.values)
                            ButtonSegment(value: v, label: Text(v.name.tr())),
                        ],
                        selected: {state.view},
                        onSelectionChanged: (s) => cubit.view(s.first),
                      ),
                    ),
                    if (state.filters.isNotEmpty)
                      ActiveNoteFilters(data: widget.data, state: state),
                    Row(
                      children: [
                        if (notes.isNotEmpty)
                          GroupCheck(notes: notes, selected: state.selected),
                        Expanded(
                          child: InkWell(
                            onTap: notes.isEmpty
                                ? null
                                : () => cubit.select(notes),
                            child: Text(
                              '${'select_all'.tr()} (${notes.length}/${widget.data.notes.length})',
                            ),
                          ),
                        ),
                        if (state.filters.isNotEmpty || state.query.isNotEmpty)
                          TextButton(
                            onPressed: cubit.resetFilters,
                            child: Text('clear'.tr()),
                          ),
                        if (tree)
                          IconButton(
                            tooltip:
                                (_expanded == true
                                        ? 'collapse_all'
                                        : 'expand_all')
                                    .tr(),
                            icon: Icon(
                              _expanded == true
                                  ? Icons.unfold_less
                                  : Icons.unfold_more,
                            ),
                            onPressed: () =>
                                setState(() => _expanded = _expanded != true),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            if (notes.isEmpty)
              SliverToBoxAdapter(child: Center(child: Text('empty_notes'.tr())))
            else if (state.view == NotesView.matrix)
              SliverToBoxAdapter(child: NoteMatrix(notes: notes))
            else if (tree)
              SliverList.builder(
                itemCount: groups.length,
                itemBuilder: (_, i) =>
                    _Group(notes: groups[i], state: state, expanded: _expanded),
              )
            else
              SliverList.builder(
                itemCount: notes.length,
                itemBuilder: (_, i) =>
                    NoteCard(note: notes[i], display: state.display),
              ),
            const SliverToBoxAdapter(child: SizedBox(height: 20)),
          ],
        );
      },
    );
  }
}

class GroupCheck extends StatelessWidget {
  const GroupCheck({required this.notes, required this.selected, super.key});
  final List<Observation> notes;
  final Set<String> selected;
  @override
  Widget build(BuildContext context) {
    final count = notes.where((n) => selected.contains(n.code)).length;
    return Checkbox(
      tristate: true,
      value: count == 0
          ? false
          : count == notes.length
          ? true
          : null,
      onChanged: (_) => context.read<NotesCubit>().select(notes),
    );
  }
}

class _Group extends StatelessWidget {
  const _Group({
    required this.notes,
    required this.state,
    required this.expanded,
    this.depth = 0,
  });
  final List<Observation> notes;
  final NotesState state;
  final bool? expanded;
  final int depth;
  @override
  Widget build(BuildContext context) {
    final level = state.levels[depth];
    final first = notes.first;
    final label = switch (level) {
      Grouping.building => first.room.building,
      Grouping.floor => first.room.floor,
      Grouping.room => first.room.name,
      Grouping.specialty => first.specialty.name.tr(),
    };
    return ExpansionTile(
      key: PageStorageKey((
        level,
        depth,
        first.code,
        expanded,
        state.levels.join(),
      )),
      initiallyExpanded: expanded ?? depth < 2,
      tilePadding: const EdgeInsetsDirectional.only(end: 12),
      childrenPadding: const EdgeInsetsDirectional.only(start: 6),
      collapsedBackgroundColor: AppColors.primary.withValues(alpha: 0.07),
      leading: GroupCheck(notes: notes, selected: state.selected),
      title: Text('$label  ·  ${notes.length}'),
      subtitle: Text(level.name.tr()),
      children: depth + 1 == state.levels.length
          ? [for (final n in notes) NoteCard(note: n, display: state.display)]
          : [
              for (final group in groupNotes(
                notes,
                state.levels[depth + 1],
              ).values)
                _Group(
                  notes: group,
                  state: state,
                  depth: depth + 1,
                  expanded: expanded,
                ),
            ],
    );
  }
}
