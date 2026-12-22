import '../data/model/inspection.dart';

enum ProjectTab { overview, notes, tour, plan }

abstract class ProjectState {
  const ProjectState({
    this.inspection,
    this.tab = ProjectTab.overview,
    this.floorId,
    this.room,
    this.focus,
    this.specialty,
  });

  final Inspection? inspection;
  final ProjectTab tab;
  final String? floorId;
  final Room? room;
  final Observation? focus;
  final Specialty? specialty;

  bool get loading => this is ProjectLoading;
  bool get failed => this is ProjectError;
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

class ProjectInitial extends ProjectState {
  const ProjectInitial();
}

class ProjectLoading extends ProjectState {
  const ProjectLoading();
}

class ProjectLoaded extends ProjectState {
  const ProjectLoaded({
    required Inspection super.inspection,
    super.tab = ProjectTab.overview,
    super.floorId,
    super.room,
    super.focus,
    super.specialty,
  });
}

class ProjectError extends ProjectState {
  const ProjectError([this.message = 'service_unavailable']);

  final String message;
}
