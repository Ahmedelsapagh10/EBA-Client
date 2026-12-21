import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:easy_localization/easy_localization.dart';

import '../../cubit/notes_cubit.dart';
import '../../data/model/inspection.dart';
import 'note_card.dart';
import 'notes_toolbar.dart';
import 'note_tree_group.dart';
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
  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<NotesCubit, NotesState>(
      listener: (_, state) {
        if (state.query.isEmpty && _search.text.isNotEmpty) _search.clear();
      },
      builder: (context, state) {
        final notes = state.apply(widget.data.notes, (s) => s.tr());
        final tree = state.view == NotesView.tree && state.levels.isNotEmpty;
        final groups = tree
            ? groupNotes(notes, state.levels.first).entries.toList()
            : [];
        return CustomScrollView(
          key: PageStorageKey(state.view),
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: NotesToolbar(
                  search: _search,
                  data: widget.data,
                  state: state,
                  results: notes,
                ),
              ),
            ),
            if (notes.isEmpty)
              SliverToBoxAdapter(child: Center(child: Text('empty_notes'.tr())))
            else if (state.view == NotesView.matrix)
              SliverToBoxAdapter(child: NoteMatrix(notes: notes))
            else if (tree)
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                sliver: SliverList.builder(
                  itemCount: groups.length,
                  itemBuilder: (_, i) => NoteTreeGroup(
                    key: ValueKey((state.levels.join(), groups[i].key)),
                    notes: groups[i].value,
                    state: state,
                    path: [groups[i].key],
                  ),
                ),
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
