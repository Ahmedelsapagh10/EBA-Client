import '../data/model/inspection.dart';

enum ProjectTab { overview, notes, tour, plan }

abstract class ProjectState {
  const ProjectState({
    this.inspection,
    this.deferredProjectData = false,
    this.tab = ProjectTab.overview,
    this.floorId,
    this.room,
    this.focus,
    this.specialty,
    this.specialtyKey,
    this.activeImageId,
    this.cameraYaw = 0,
    this.cameraPitch = 0,
    this.cameraRevision = 0,
  });

  final Inspection? inspection;
  final bool deferredProjectData;
  final ProjectTab tab;
  final String? floorId;
  final Room? room;
  final Observation? focus;
  final Specialty? specialty;
  final String? specialtyKey;
  final int? activeImageId;
  final double cameraYaw;
  final double cameraPitch;
  final int cameraRevision;

  bool get loading => this is ProjectLoading;
  bool get failed => this is ProjectError;

  bool get canOpenNotes => deferredProjectData || inspection?.hasNotes == true;
  bool get canOpenTour => deferredProjectData || inspection?.hasTour == true;
  bool get canOpenPlan => inspection?.hasFloorPlan == true;
  bool get available => canOpenNotes || canOpenTour || canOpenPlan;

  bool isTabEnabled(ProjectTab target) => switch (target) {
    ProjectTab.overview => true,
    ProjectTab.notes => canOpenNotes,
    ProjectTab.tour => canOpenTour,
    ProjectTab.plan => canOpenPlan,
  };

  TourSceneImage? get activeScene => room?.tourSpace?.imageById(activeImageId);

  List<Observation> get sequence =>
      inspection?.notes.where((n) {
        if (specialtyKey != null && specialtyKey!.isNotEmpty) {
          return n.specialtyKey == specialtyKey;
        }
        return specialty == null || specialty == n.specialty;
      }).toList() ??
      [];

  List<Observation> get tourSequence {
    final items = sequence;
    if (inspection?.usesReal360Tour != true) return items;
    final pinned = items
        .where((n) => n.point360 != null && (n.room.tourSpace?.has360 ?? false))
        .toList();
    final rest = items.where((n) => !pinned.contains(n)).toList();
    return [...pinned, ...rest];
  }

  List<Observation> get spatialNotes => sequence
      .where((n) => room != null ? n.room == room : n.room.floorId == floorId)
      .toList();

  List<Observation> get activeScenePinnedNotes {
    final scene = activeScene;
    if (scene == null) return const [];
    return spatialNotes
        .where(
          (n) => n.point360 != null && n.point360!.imageId == scene.imageId,
        )
        .toList();
  }
}

class ProjectInitial extends ProjectState {
  const ProjectInitial();
}

class ProjectLoading extends ProjectState {
  const ProjectLoading();
}

class ProjectLoaded extends ProjectState {
  const ProjectLoaded({
    required Inspection super.inspection,
    super.deferredProjectData,
    super.tab = ProjectTab.overview,
    super.floorId,
    super.room,
    super.focus,
    super.specialty,
    super.specialtyKey,
    super.activeImageId,
    super.cameraYaw = 0,
    super.cameraPitch = 0,
    super.cameraRevision = 0,
  });
}

class ProjectTabLoading extends ProjectLoaded {
  const ProjectTabLoading({required super.inspection, required super.tab})
    : super(deferredProjectData: true);
}

class ProjectTabError extends ProjectLoaded {
  const ProjectTabError({required super.inspection, required super.tab})
    : super(deferredProjectData: true);
}

class ProjectTourEmpty extends ProjectLoaded {
  const ProjectTourEmpty({required super.inspection})
    : super(tab: ProjectTab.tour, deferredProjectData: true);
}

class ProjectError extends ProjectState {
  const ProjectError([this.message = 'service_unavailable']);

  final String message;
}
