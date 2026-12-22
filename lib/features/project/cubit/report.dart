import '../../main_screen/data/model/inspection_project.dart';
import '../data/model/inspection.dart';
import 'notes_cubit.dart';

enum ReportType {
  inspection('inspection_report'),
  confirmation('inspection_confirmation_report'),
  selected('selected_report');

  const ReportType(this.label);
  final String label;
}

class Report {
  Report(this.project, Inspection data, this.type, NotesState options)
    : version = switch (type) {
        ReportType.inspection => project.inspectionReport,
        ReportType.confirmation => project.confirmationReport,
        ReportType.selected => null,
      },
      display = type == ReportType.selected
          ? options.display
          : const NotesInitial().display,
      levels = type == ReportType.selected ? options.levels : Grouping.values,
      rooms = data.rooms,
      notes = switch (type) {
        ReportType.inspection => data.inspectionArchive ?? const [],
        ReportType.confirmation => data.confirmationArchive ?? const [],
        ReportType.selected =>
          options
              .copy(filters: {}, query: '')
              .apply(
                data.notes
                    .where((n) => options.selected.contains(n.code))
                    .toList(),
                (s) => s,
              ),
      };
  final InspectionProject project;
  final ReportType type;
  final ReportVersion? version;
  final List<Observation> notes;
  final List<Room> rooms;
  final Set<Display> display;
  final List<Grouping> levels;
  late final date = version?.date ?? DateTime.now();
  late final floors = groupNotes(notes, Grouping.floor);
  late final specialties = groupNotes(notes, Grouping.specialty);
  late final totals = {
    for (final s in Severity.values)
      s.name: notes.where((n) => n.severity == s).length,
  };
  bool get showOutcome => type != ReportType.inspection;
  List<Room> floorRooms(String floorId) =>
      rooms.where((r) => r.floorId == floorId).toList();
  late final sections = _sections(notes, 0).toList();
  Iterable<({List<Observation> notes, int depth, Grouping? level})> _sections(
    List<Observation> list,
    int depth,
  ) sync* {
    if (depth == levels.length) {
      for (final n in list) {
        yield (notes: [n], depth: depth, level: null);
      }
      return;
    }
    final level = levels[depth];
    for (final group in groupNotes(list, level).values) {
      yield (notes: group, depth: depth, level: level);
      yield* _sections(group, depth + 1);
    }
  }
}
