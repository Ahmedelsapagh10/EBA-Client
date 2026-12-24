import '../data/model/inspection_project.dart';

abstract class MainState {
  const MainState({
    this.portfolio,
    this.query = '',
    this.status,
    this.unreadCount = 0,
    this.serverFiltered = false,
  });

  final Portfolio? portfolio;
  final String query;
  final InspectionStatus? status;
  final int unreadCount;
  final bool serverFiltered;

  bool get loading => this is MainLoading;
  bool get failed => this is MainError;

  List<InspectionProject> get visible {
    final projects = portfolio?.projects ?? const <InspectionProject>[];
    final byStatus = status == null
        ? projects
        : projects.where((project) => project.status == status).toList();
    if (serverFiltered) return byStatus;
    final term = query.trim().toLowerCase();
    if (term.isEmpty) return byStatus;
    return byStatus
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
    super.unreadCount = 0,
    super.serverFiltered = false,
  });
}

class MainLoading extends MainState {
  const MainLoading({
    super.portfolio,
    super.query = '',
    super.status,
    super.unreadCount = 0,
    super.serverFiltered = false,
  });
}

class MainLoaded extends MainState {
  const MainLoaded({
    required Portfolio super.portfolio,
    super.query = '',
    super.status,
    super.unreadCount = 0,
    super.serverFiltered = false,
  });
}

class MainError extends MainState {
  const MainError({
    this.message = 'service_unavailable',
    super.portfolio,
    super.query = '',
    super.status,
    super.unreadCount = 0,
    super.serverFiltered = false,
  });

  final String message;
}
