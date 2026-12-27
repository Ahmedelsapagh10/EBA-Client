import '../data/model/inspection_project.dart';

enum ProjectsPageStatus { idle, loading, failed }

abstract class MainState {
  const MainState({
    this.portfolio,
    this.query = '',
    this.status,
    this.stageKey,
    this.stepStatus,
    this.unreadCount = 0,
    this.serverFiltered = false,
  });

  final Portfolio? portfolio;
  final String query;
  final InspectionStatus? status;
  final ProjectStageKey? stageKey;
  final ProjectStepStatus? stepStatus;
  final int unreadCount;
  final bool serverFiltered;

  bool get loading => this is MainLoading;
  bool get failed => this is MainError;
  bool get hasLocalFilters =>
      status != null || stageKey != null || stepStatus != null;
  bool get hasActiveFilters => query.trim().isNotEmpty || hasLocalFilters;

  List<InspectionProject> get visible {
    final projects = portfolio?.projects ?? const <InspectionProject>[];
    final filtered = projects.where((project) {
      if (status != null && status != project.status) return false;
      if (stageKey != null && project.currentStageKey != stageKey) {
        return false;
      }
      if (stepStatus != null && project.currentStepStatus != stepStatus) {
        return false;
      }
      return true;
    }).toList();
    if (serverFiltered) return filtered;
    final term = query.trim().toLowerCase();
    if (term.isEmpty) return filtered;
    return filtered
        .where(
          (project) => [
            project.id,
            project.name,
            project.location,
            project.districtName,
            project.address,
          ].whereType<String>().join(' ').toLowerCase().contains(term),
        )
        .toList();
  }
}

class MainInitial extends MainState {
  const MainInitial({
    super.query = '',
    super.status,
    super.stageKey,
    super.stepStatus,
    super.unreadCount = 0,
    super.serverFiltered = false,
  });
}

class MainLoading extends MainState {
  const MainLoading({
    super.portfolio,
    super.query = '',
    super.status,
    super.stageKey,
    super.stepStatus,
    super.unreadCount = 0,
    super.serverFiltered = false,
  });
}

class MainLoaded extends MainState {
  const MainLoaded({
    required Portfolio super.portfolio,
    super.query = '',
    super.status,
    super.stageKey,
    super.stepStatus,
    super.unreadCount = 0,
    super.serverFiltered = false,
    this.pageStatus = ProjectsPageStatus.idle,
  });

  final ProjectsPageStatus pageStatus;

  MainLoaded withPage(ProjectsPageStatus pageStatus, {Portfolio? portfolio}) =>
      MainLoaded(
        portfolio: portfolio ?? this.portfolio!,
        query: query,
        status: status,
        stageKey: stageKey,
        stepStatus: stepStatus,
        unreadCount: unreadCount,
        serverFiltered: serverFiltered,
        pageStatus: pageStatus,
      );
}

class MainError extends MainState {
  const MainError({
    this.message = 'service_unavailable',
    super.portfolio,
    super.query = '',
    super.status,
    super.stageKey,
    super.stepStatus,
    super.unreadCount = 0,
    super.serverFiltered = false,
  });

  final String message;
}
