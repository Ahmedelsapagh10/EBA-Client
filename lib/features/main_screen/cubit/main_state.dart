import '../data/model/inspection_project.dart';

abstract class MainState {
  const MainState({
    this.portfolio,
    this.query = '',
    this.status,
    this.unreadCount = 0,
  });

  final Portfolio? portfolio;
  final String query;
  final InspectionStatus? status;
  final int unreadCount;

  bool get loading => this is MainLoading;
  bool get failed => this is MainError;

  List<InspectionProject> get visible {
    final term = query.trim().toLowerCase();
    return portfolio?.projects
            .where(
              (project) =>
                  (status == null || status == project.status) &&
                  [
                    project.id,
                    project.name,
                    project.location,
                    project.districtName,
                    project.address,
                  ].whereType<String>().join(' ').toLowerCase().contains(term),
            )
            .toList() ??
        [];
  }
}

class MainInitial extends MainState {
  const MainInitial({super.query = '', super.status, super.unreadCount = 0});
}

class MainLoading extends MainState {
  const MainLoading({
    super.portfolio,
    super.query = '',
    super.status,
    super.unreadCount = 0,
  });
}

class MainLoaded extends MainState {
  const MainLoaded({
    required Portfolio super.portfolio,
    super.query = '',
    super.status,
    super.unreadCount = 0,
  });
}

class MainError extends MainState {
  const MainError({
    this.message = 'service_unavailable',
    super.portfolio,
    super.query = '',
    super.status,
    super.unreadCount = 0,
  });

  final String message;
}
