import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/error/exceptions.dart';
import '../../main_screen/data/main_repo.dart';
import '../../main_screen/data/model/inspection_project.dart';
import '../data/model/inspection.dart';
import 'report.dart';

enum ProjectTab { overview, notes, tour, plan }

class ProjectState {
  const ProjectState({
    this.inspection,
    this.failed = false,
    this.tab = ProjectTab.overview,
    this.floorId,
    this.room,
    this.focus,
    this.specialty,
  });
  final Inspection? inspection;
  final bool failed;
  final ProjectTab tab;
  final String? floorId;
  final Room? room;
  final Observation? focus;
  final Specialty? specialty;
  bool get available => inspection?.notes.isNotEmpty == true;
  List<Observation> get sequence =>
      inspection?.notes
          .where((n) => specialty == null || specialty == n.specialty)
          .toList() ??
      [];
  List<Observation> get spatialNotes => sequence
      .where((n) => room != null ? n.room == room : n.room.floorId == floorId)
      .toList();
}

class ProjectCubit extends Cubit<ProjectState> {
  ProjectCubit(this._repo, this.project) : super(const ProjectState());
  final MainRepo _repo;
  final InspectionProject project;
  int _version = 0;
  Future<void> load(String language) async {
    final id = ++_version;
    emit(const ProjectState());
    try {
      final data = await _repo.getInspection(project.id, language);
      if (!isClosed && id == _version) {
        emit(
          ProjectState(
            inspection: data,
            floorId: data.rooms.firstOrNull?.floorId,
          ),
        );
      }
    } on ServerException {
      if (!isClosed && id == _version) emit(const ProjectState(failed: true));
    }
  }

  bool _sharing = false;
  bool _loadingArchive = false;
  bool get loadingArchive => _loadingArchive;
  bool get sharing => _sharing;

  Future<Uri?> shareLink() async {
    if (_sharing) return null;
    _sharing = true;
    try {
      final link = project.shareLink ?? await _repo.getShareLink(project.id);
      if (isClosed ||
          link == null ||
          link.scheme != 'https' ||
          link.host.isEmpty) {
        return null;
      }
      return link;
    } on ServerException {
      return null;
    } finally {
      _sharing = false;
    }
  }

  Future<Inspection?> loadArchive(ReportType type, String language) async {
    final data = state.inspection;
    if (_loadingArchive || data == null || type == ReportType.selected) {
      return null;
    }
    final confirmation = type == ReportType.confirmation;
    final version = confirmation
        ? project.confirmationReport
        : project.inspectionReport;
    if (version == null) return null;
    final archive = confirmation
        ? data.confirmationArchive
        : data.inspectionArchive;
    if (archive != null) return data;

    _loadingArchive = true;
    try {
      final notes = await _repo.getReportArchive(
        project.id,
        version,
        language,
        confirmation: confirmation,
      );
      if (isClosed ||
          !identical(state.inspection, data) ||
          state.tab != ProjectTab.overview) {
        return null;
      }
      return Inspection(
        rooms: data.rooms,
        notes: data.notes,
        inspectionArchive: confirmation ? data.inspectionArchive : notes,
        confirmationArchive: confirmation ? notes : data.confirmationArchive,
      );
    } on ServerException {
      return null;
    } finally {
      _loadingArchive = false;
    }
  }

  void _move(
    ProjectTab tab,
    Room? room,
    String? floorId,
    Observation? focus,
    Specialty? specialty,
  ) {
    if (!state.available && tab != ProjectTab.overview) return;
    if (tab == ProjectTab.tour && room == null) {
      room =
          state.inspection!.rooms
              .where((r) => r.floorId == floorId)
              .firstOrNull ??
          state.inspection!.rooms.firstOrNull;
      if (room == null) return;
    }
    emit(
      ProjectState(
        inspection: state.inspection,
        tab: tab,
        room: room,
        floorId: room?.floorId ?? floorId,
        focus: focus,
        specialty: specialty,
      ),
    );
  }

  void tab(ProjectTab tab) =>
      _move(tab, state.room, state.floorId, state.focus, state.specialty);
  void locate(Observation n, ProjectTab tab) =>
      _move(tab, n.room, n.room.floorId, n, null);
  void focusNote(Observation n) =>
      _move(ProjectTab.tour, n.room, n.room.floorId, n, state.specialty);
  void chooseFloor(String floor) =>
      _move(ProjectTab.plan, null, floor, null, state.specialty);
  void chooseRoom(Room room) => _move(
    state.tab,
    state.tab == ProjectTab.plan && room == state.room ? null : room,
    room.floorId,
    null,
    state.specialty,
  );
  void filter(Specialty? specialty) =>
      _move(state.tab, state.room, state.floorId, null, specialty);
  void step(int delta) {
    final list = state.sequence;
    if (list.isEmpty) return;
    final index = state.focus == null
        ? (delta > 0 ? -1 : 0)
        : list.indexOf(state.focus!);
    final n = list[(index + delta) % list.length];
    focusNote(n);
  }
}
