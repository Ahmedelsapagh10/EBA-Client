import 'package:flutter_bloc/flutter_bloc.dart';
import '../data/model/inspection.dart';
import 'notes_state.dart';

export 'notes_state.dart';

class NotesCubit extends Cubit<NotesState> {
  NotesCubit() : super(const NotesInitial());

  void search(String text) => emit(state.copy(query: text));

  void view(NotesView view) => emit(state.copy(view: view));

  void sort(NoteSort sort) => emit(state.copy(sort: sort));

  void resetFilters() => emit(state.copy(filters: {}));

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

  void drillDown(Room room, Specialty specialty) =>
      drillDownSpecialty(room, specialty.name);

  void drillDownSpecialty(Room room, String specialtyKey) {
    emit(
      state.copy(
        view: NotesView.list,
        filters: {
          ...state.filters,
          'building': {room.building},
          'floor': {room.floorId},
          'room': {room.id},
          'specialty': {specialtyKey},
        },
      ),
    );
  }
}
