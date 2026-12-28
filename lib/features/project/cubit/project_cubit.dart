import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/error/exceptions.dart';
import '../../main_screen/data/main_repo.dart';
import '../../main_screen/data/model/inspection_project.dart';
import '../data/model/inspection.dart';
import 'project_state.dart';
import 'report.dart';

export 'project_state.dart';

class ProjectCubit extends Cubit<ProjectState> {
  ProjectCubit(this._repo, this.project) : super(const ProjectInitial());

  final MainRepo _repo;
  final InspectionProject project;
  int _version = 0;
  String _language = 'ar';
  Inspection? _sectionInspection;
  List<TourSpace>? _ticketSpaces;
  List<TourSpace>? _tourSpaces;
  final _loadingTabs = <ProjectTab>{};

  Future<void> load(
    String language, {
    ProjectTab initialTab = ProjectTab.overview,
  }) async {
    final id = ++_version;
    _language = language;
    _sectionInspection = null;
    _ticketSpaces = null;
    _tourSpaces = null;
    _loadingTabs.clear();
    emit(const ProjectLoading());
    try {
      final data = await _repo.getInspectionOverview(project.apiUuid, language);
      if (isClosed || id != _version) return;
      final deferred = _repo.supportsDeferredProjectData;
      final targetTab = !deferred && _canOpen(data, initialTab)
          ? initialTab
          : ProjectTab.overview;
      final initialRoom = targetTab == ProjectTab.tour
          ? data.defaultTourRoom
          : null;
      final scene = initialRoom?.tourSpace?.defaultImage;
      emit(
        ProjectLoaded(
          inspection: data,
          deferredProjectData: deferred,
          tab: targetTab,
          room: initialRoom,
          floorId: initialRoom?.floorId ?? data.rooms.firstOrNull?.floorId,
          activeImageId: scene?.imageId,
          cameraYaw: scene?.defaultView.yaw ?? 0,
          cameraPitch: scene?.defaultView.pitch ?? 0,
        ),
      );
      if (deferred && initialTab != ProjectTab.overview) await tab(initialTab);
    } on ServerException {
      if (isClosed || id != _version) return;
      emit(const ProjectError());
    }
  }

  bool _canOpen(Inspection data, ProjectTab tab) => switch (tab) {
    ProjectTab.overview => true,
    ProjectTab.notes => data.hasNotes,
    ProjectTab.tour => data.hasTour,
    ProjectTab.plan => data.hasFloorPlan,
  };

  bool _preparingPartialReport = false;
  Set<int>? _submittedReportTickets;
  String? _submittedReportMessage;

  Future<PartialReportResponse> preparePartialReport(
    Set<String> selectedCodes,
    String language,
  ) async {
    final inspection = state.inspection;
    if (isClosed || inspection == null || _preparingPartialReport) {
      return const PartialReportResponse();
    }

    final selected = inspection.notes
        .where((note) => selectedCodes.contains(note.code))
        .toList();
    if (selected.isEmpty ||
        selected.length != selectedCodes.length ||
        selected.any((note) => note.ticketId == null)) {
      throw const FetchDataException();
    }

    final ticketIds = selected.map((note) => note.ticketId!).toSet();
    final submitted = _submittedReportTickets;
    final version = _version;
    _preparingPartialReport = true;
    try {
      final isNewSubmission =
          submitted == null ||
          submitted.length != ticketIds.length ||
          !submitted.containsAll(ticketIds);
      if (isNewSubmission) {
        final created = await _repo.createPartialInspectionReport(
          project.apiUuid,
          ticketIds,
          language: language,
        );
        if (isClosed || version != _version) {
          return const PartialReportResponse();
        }
        _submittedReportTickets = ticketIds;
        _submittedReportMessage = created.message;
        if (created.urls.isNotEmpty) {
          return created;
        }
        if (created.hasFilesField && created.message != null) {
          return created;
        }
      }
      if (isClosed || version != _version) {
        return const PartialReportResponse();
      }
      final urls = await _repo.getPartialInspectionReportUrls(
        project.apiUuid,
        language,
      );
      if (isClosed || version != _version) {
        return const PartialReportResponse();
      }
      return PartialReportResponse(
        urls: urls,
        message: urls.isEmpty ? _submittedReportMessage : null,
      );
    } finally {
      _preparingPartialReport = false;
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
      final link =
          project.shareLink ?? await _repo.getShareLink(project.apiUuid);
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
        project.apiUuid,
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
        project: data.project,
        summary: data.summary,
        technicalDetails: data.technicalDetails,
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
    Specialty? specialty, {
    String? specialtyKey,
    bool preserveSpecialtyKey = true,
    int? imageId,
    double? yaw,
    double? pitch,
    bool bumpCamera = false,
    Inspection? inspection,
  }) {
    final data = inspection ?? state.inspection;
    if (data == null ||
        (!_canOpen(data, tab) &&
            !(state.deferredProjectData && tab == ProjectTab.notes))) {
      return;
    }
    if (tab == ProjectTab.tour && room == null) {
      room =
          data.rooms.where((r) => r.floorId == floorId).firstOrNull ??
          data.defaultTourRoom;
      if (room == null) return;
    }

    final scene = _resolveScene(room, imageId: imageId, focus: focus);
    final resolvedYaw =
        yaw ??
        (focus?.point360 != null && focus?.point360?.imageId == scene?.imageId
            ? focus!.point360!.yaw
            : scene?.defaultView.yaw ?? state.cameraYaw);
    final resolvedPitch =
        pitch ??
        (focus?.point360 != null && focus?.point360?.imageId == scene?.imageId
            ? focus!.point360!.pitch
            : scene?.defaultView.pitch ?? state.cameraPitch);
    final roomChanged = room?.id != state.room?.id;
    final imageChanged = scene?.imageId != state.activeImageId;

    emit(
      ProjectLoaded(
        inspection: data,
        deferredProjectData: state.deferredProjectData,
        tab: tab,
        room: room,
        floorId: room?.floorId ?? floorId,
        focus: focus,
        specialty: specialty,
        specialtyKey: preserveSpecialtyKey ? state.specialtyKey : specialtyKey,
        activeImageId: scene?.imageId,
        cameraYaw: resolvedYaw,
        cameraPitch: resolvedPitch,
        cameraRevision: (bumpCamera || roomChanged || imageChanged)
            ? state.cameraRevision + 1
            : state.cameraRevision,
      ),
    );
  }

  TourSceneImage? _resolveScene(
    Room? room, {
    int? imageId,
    Observation? focus,
  }) {
    final space = room?.tourSpace;
    if (space == null || !space.has360) return null;
    if (imageId != null) return space.imageById(imageId);
    final focusImageId = focus?.point360?.imageId;
    if (focusImageId != null &&
        space.images.any((img) => img.imageId == focusImageId)) {
      return space.imageById(focusImageId);
    }
    if (room?.id == state.room?.id && state.activeImageId != null) {
      return space.imageById(state.activeImageId);
    }
    return space.defaultImage;
  }

  Future<void> tab(ProjectTab target) async {
    final data = _sectionInspection ?? state.inspection;
    if (isClosed || data == null) return;

    final deferredTab =
        state.deferredProjectData &&
        (target == ProjectTab.notes || target == ProjectTab.tour);
    final needsLoad =
        deferredTab &&
        (target == ProjectTab.notes
            ? _ticketSpaces == null
            : _tourSpaces == null);
    if (!needsLoad) {
      _showTab(target, data);
      return;
    }

    final alreadyLoading = !_loadingTabs.add(target);
    if (state is! ProjectTabLoading || state.tab != target) {
      emit(ProjectTabLoading(inspection: data, tab: target));
    }
    if (alreadyLoading) return;

    final version = _version;
    try {
      final spaces = target == ProjectTab.notes
          ? await _repo.getProjectTickets(project.apiUuid, _language)
          : await _repo.getProjectSpaces(project.apiUuid, _language);
      if (isClosed || version != _version) return;
      if (target == ProjectTab.notes) {
        _ticketSpaces = spaces;
      } else {
        _tourSpaces = spaces;
      }

      final bundle = InspectionSpacesBundle.fromSpaces(
        _tourSpaces ?? const [],
        ticketSpaces: _ticketSpaces,
      );
      final updated = Inspection(
        rooms: bundle.rooms,
        notes: bundle.notes,
        project: data.project,
        summary: data.summary,
        technicalDetails: data.technicalDetails,
        inspectionArchive: data.inspectionArchive,
        confirmationArchive: data.confirmationArchive,
      );
      _sectionInspection = updated;
      if (state.tab == target) _showTab(target, updated);
    } on ServerException {
      if (isClosed || version != _version || state.tab != target) return;
      emit(ProjectTabError(inspection: data, tab: target));
    } finally {
      if (version == _version) _loadingTabs.remove(target);
    }
  }

  Future<void> retryTour() {
    _tourSpaces = null;
    return tab(ProjectTab.tour);
  }

  void _showTab(ProjectTab target, Inspection data) {
    if (target == ProjectTab.tour && _tourSpaces?.isEmpty == true) {
      emit(ProjectTourEmpty(inspection: data));
      return;
    }
    final room = data.byRoom[state.room?.id];
    final focus = data.notes
        .where((note) => note.code == state.focus?.code)
        .firstOrNull;
    _move(
      target,
      room,
      state.floorId,
      focus,
      state.specialty,
      inspection: data,
      bumpCamera: target == ProjectTab.tour && state.tab != ProjectTab.tour,
    );
  }

  Future<void> locate(Observation n, ProjectTab tab) async {
    if (state.deferredProjectData &&
        tab == ProjectTab.tour &&
        _tourSpaces == null) {
      await this.tab(tab);
      if (isClosed || state.tab != tab || _tourSpaces?.isNotEmpty != true) {
        return;
      }
    }
    final data = state.inspection;
    if (data == null || !_canOpen(data, tab)) return;
    n = data.notes.where((note) => note.code == n.code).firstOrNull ?? n;
    _move(
      tab,
      n.room,
      n.room.floorId,
      n,
      null,
      specialtyKey: null,
      preserveSpecialtyKey: false,
      imageId: n.point360?.imageId,
      yaw: n.point360?.yaw,
      pitch: n.point360?.pitch,
      bumpCamera: true,
    );
  }

  void focusNote(Observation n) {
    final data = state.inspection;
    if (data == null || !data.hasTour) return;
    _move(
      ProjectTab.tour,
      n.room,
      n.room.floorId,
      n,
      state.specialty,
      imageId: n.point360?.imageId,
      yaw: n.point360?.yaw,
      pitch: n.point360?.pitch,
      bumpCamera: true,
    );
  }

  void openConnection(TourConnection connection, {bool reverse = false}) {
    final data = state.inspection;
    if (data == null || !data.hasTour) return;
    final targetSpaceUid = reverse
        ? connection.sourceSpaceUid
        : connection.targetSpaceUid;
    final targetImageId = reverse
        ? connection.sourceImageId
        : connection.targetImageId;
    final targetRoom =
        data.bySpaceUid[targetSpaceUid] ??
        (targetImageId > 0 ? data.roomByImageId(targetImageId) : null);
    if (targetRoom == null || targetRoom.tourSpace?.has360 != true) return;
    final targetScene = targetRoom.tourSpace!.imageById(
      targetImageId > 0 ? targetImageId : null,
    );
    final targetView = reverse
        ? (targetScene?.defaultView ?? const TourViewAngle(yaw: 0, pitch: 0))
        : connection.targetView;
    _move(
      ProjectTab.tour,
      targetRoom,
      targetRoom.floorId,
      null,
      state.specialty,
      imageId: targetScene?.imageId,
      yaw: targetView.yaw,
      pitch: targetView.pitch,
      bumpCamera: true,
    );
  }

  void selectSceneImage(int imageId) {
    final room = state.room;
    final scene = room?.tourSpace?.imageById(imageId);
    if (room == null || scene == null) return;
    _move(
      ProjectTab.tour,
      room,
      room.floorId,
      null,
      state.specialty,
      imageId: scene.imageId,
      yaw: scene.defaultView.yaw,
      pitch: scene.defaultView.pitch,
      bumpCamera: true,
    );
  }

  void resetCamera() {
    final room = state.room;
    final scene = state.activeScene;
    if (room == null || scene == null) return;
    _move(
      state.tab,
      room,
      room.floorId,
      state.focus,
      state.specialty,
      imageId: scene.imageId,
      yaw: scene.defaultView.yaw,
      pitch: scene.defaultView.pitch,
      bumpCamera: true,
    );
  }

  void chooseFloor(String floor) =>
      _move(ProjectTab.plan, null, floor, null, state.specialty);

  void chooseRoom(Room room) {
    final data = state.inspection;
    if (data == null) return;
    final nextRoom = state.tab == ProjectTab.plan && room == state.room
        ? null
        : room;
    final defaultScene = nextRoom?.tourSpace?.defaultImage;
    _move(
      state.tab,
      nextRoom,
      room.floorId,
      null,
      state.specialty,
      imageId: defaultScene?.imageId,
      yaw: defaultScene?.defaultView.yaw,
      pitch: defaultScene?.defaultView.pitch,
      bumpCamera: state.tab == ProjectTab.tour,
    );
  }

  void filter(Specialty? specialty) => _move(
    state.tab,
    state.room,
    state.floorId,
    null,
    specialty,
    specialtyKey: null,
    preserveSpecialtyKey: false,
  );

  void filterSpecialtyKey(String? key) => _move(
    state.tab,
    state.room,
    state.floorId,
    null,
    null,
    specialtyKey: key,
    preserveSpecialtyKey: false,
  );

  void step(int delta) {
    final list = state.tab == ProjectTab.tour
        ? state.tourSequence
        : state.sequence;
    if (list.isEmpty) return;
    final index = state.focus == null
        ? (delta > 0 ? -1 : 0)
        : list.indexOf(state.focus!);
    final n = list[(index + delta) % list.length];
    focusNote(n);
  }
}
