import '../data/model/inspection.dart';

enum NotesView { tree, list, matrix }

enum Grouping { building, floor, room, specialty }

enum NoteSort { severity, code, specialty, outcome }

enum Display { photo, description, recommendation, compact }

abstract class NotesState {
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
  }) => NotesUpdated(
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
    bool matchesSpecialty(Observation n) {
      final selected = filters['specialty'];
      if (selected == null) return true;
      return selected.contains(n.specialtyKey) ||
          selected.contains(n.specialty.name);
    }

    final result = source
        .where(
          (n) =>
              matches('building', n.room.building) &&
              matches('floor', n.room.floorId) &&
              matches('room', n.room.id) &&
              matchesSpecialty(n) &&
              matches('severity', n.severity.name) &&
              matches('outcome', n.outcome.name) &&
              (term.isEmpty ||
                  '${n.code} ${n.title} ${n.description} ${n.room.path} ${n.specialtyLabel ?? ''} ${label(n.specialty.name)}'
                      .toLowerCase()
                      .contains(term)),
        )
        .toList();
    result.sort((a, b) {
      final cmp = switch (sort) {
        NoteSort.severity => a.severity.index.compareTo(b.severity.index),
        NoteSort.code => 0,
        NoteSort.specialty =>
          (a.specialtyId != null && b.specialtyId != null)
              ? a.specialtyId!.compareTo(b.specialtyId!)
              : a.specialty.index.compareTo(b.specialty.index),
        NoteSort.outcome => a.outcome.index.compareTo(b.outcome.index),
      };
      return cmp != 0 ? cmp : a.code.compareTo(b.code);
    });
    return result;
  }
}

class NotesInitial extends NotesState {
  const NotesInitial();
}

class NotesUpdated extends NotesState {
  const NotesUpdated({
    super.view,
    super.query,
    super.filters,
    super.sort,
    super.levels,
    super.display,
    super.selected,
  });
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
      Grouping.specialty => n.specialtyKey,
    };
    (groups[key] ??= []).add(n);
  }
  return groups;
}
