import 'package:flutter_bloc/flutter_bloc.dart';
import '../data/model/inspection.dart';

enum NotesView { tree, list, matrix }

enum Grouping { building, floor, room, specialty }

enum NoteSort { severity, code, specialty, outcome }

enum Display { photo, description, recommendation, compact }

class NotesState {
  const NotesState({
    this.view = NotesView.tree,
    this.query = '',
    this.filters = const {},
    this.sort = NoteSort.severity,
    this.levels = Grouping.values,
    this.display = const {
      Display.photo,
      Display.description,
      Display.recommendation,
    },
    this.selected = const {},
  });
  final NotesView view;
  final String query;
  final Map<String, Set<String>> filters;
  final NoteSort sort;
  final List<Grouping> levels;
  final Set<Display> display;
  final Set<String> selected;

  NotesState copy({
    NotesView? view,
    String? query,
    Map<String, Set<String>>? filters,
    NoteSort? sort,
    List<Grouping>? levels,
    Set<Display>? display,
    Set<String>? selected,
  }) => NotesState(
    view: view ?? this.view,
    query: query ?? this.query,
    filters: filters ?? this.filters,
    sort: sort ?? this.sort,
    levels: levels ?? this.levels,
    display: display ?? this.display,
    selected: selected ?? this.selected,
  );

  List<Observation> apply(
    List<Observation> source,
    String Function(String) label,
  ) {
    final term = query.toLowerCase().trim();
    bool matches(String field, String value) =>
        filters[field]?.contains(value) ?? true;
    final result = source
        .where(
          (n) =>
              matches('building', n.room.building) &&
              matches('floor', n.room.floorId) &&
              matches('room', n.room.id) &&
              matches('specialty', n.specialty.name) &&
              matches('severity', n.severity.name) &&
              matches('outcome', n.outcome.name) &&
              (term.isEmpty ||
                  '${n.code} ${n.title} ${n.description} ${n.room.path} ${label(n.specialty.name)}'
                      .toLowerCase()
                      .contains(term)),
        )
        .toList();
    int rank(Observation n) => switch (sort) {
      NoteSort.severity => n.severity.index,
      NoteSort.code => 0,
      NoteSort.specialty => n.specialty.index,
      NoteSort.outcome => n.outcome.index,
    };
    result.sort((a, b) {
      final cmp = rank(a).compareTo(rank(b));
      return cmp != 0 ? cmp : a.code.compareTo(b.code);
    });
    return result;
  }
}

class NotesCubit extends Cubit<NotesState> {
  NotesCubit() : super(const NotesState());
  void search(String text) => emit(state.copy(query: text));
  void view(NotesView view) => emit(state.copy(view: view));
  void sort(NoteSort sort) => emit(state.copy(sort: sort));
  void resetFilters() => emit(state.copy(filters: {}, query: ''));
  void clear() => emit(state.copy(selected: {}));
  void toggleGroup(Grouping group) {
    final levels = [...state.levels];
    if (!levels.remove(group)) levels.add(group);
    emit(state.copy(levels: levels));
  }

  void toggleDisplay(Display option) {
    final set = {...state.display};
    if (!set.add(option)) set.remove(option);
    emit(state.copy(display: set));
  }

  void select(Iterable<Observation> notes) {
    final selected = {...state.selected};
    final codes = notes.map((n) => n.code).toSet();
    if (selected.containsAll(codes)) {
      selected.removeAll(codes);
    } else {
      selected.addAll(codes);
    }
    emit(state.copy(selected: selected));
  }

  void filter(String key, String value) {
    final filters = {...state.filters};
    final single = {'building', 'floor', 'room'}.contains(key);
    final options = <String>{...?filters[key]};
    if (!options.remove(value)) {
      if (single) options.clear();
      options.add(value);
    }
    if (options.isEmpty) {
      filters.remove(key);
    } else {
      filters[key] = options;
    }
    if (key == 'building') filters.remove('floor');
    if (key == 'building' || key == 'floor') filters.remove('room');
    emit(state.copy(filters: filters));
  }

  void drillDown(Room room, Specialty specialty) {
    emit(
      state.copy(
        view: NotesView.list,
        filters: {
          ...state.filters,
          'building': {room.building},
          'floor': {room.floorId},
          'room': {room.id},
          'specialty': {specialty.name},
        },
      ),
    );
  }
}

Map<String, List<Observation>> groupNotes(
  Iterable<Observation> notes,
  Grouping level,
) {
  final groups = <String, List<Observation>>{};
  for (final n in notes) {
    final key = switch (level) {
      Grouping.building => n.room.building,
      Grouping.floor => n.room.floorId,
      Grouping.room => n.room.id,
      Grouping.specialty => n.specialty.name,
    };
    (groups[key] ??= []).add(n);
  }
  return groups;
}
