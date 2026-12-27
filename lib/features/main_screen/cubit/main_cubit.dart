import 'package:dartz/dartz.dart';
import 'package:easy_debounce/easy_debounce.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/error/exceptions.dart';
import '../../../core/error/failures.dart';
import '../../login/data/login_repo.dart';
import '../../notifications/data/notifications_repo.dart';
import '../data/main_repo.dart';
import '../data/model/inspection_project.dart';
import 'main_state.dart';

export 'main_state.dart';

class MainCubit extends Cubit<MainState> {
  MainCubit(
    this._repository,
    this._login, [
    this._notifications,
    this.searchDebounceDuration = const Duration(milliseconds: 400),
  ]) : super(const MainInitial());

  final MainRepo _repository;
  final LoginRepo _login;
  final NotificationsRepo? _notifications;
  final Duration searchDebounceDuration;
  int _generation = 0;
  String? _loadedSearch;
  bool _loadingNotifications = false;

  String get _searchDebounceTag => 'projects_search_${identityHashCode(this)}';

  Future<void> load(
    String language, {
    bool reset = false,
    String? search,
  }) async {
    EasyDebounce.cancel(_searchDebounceTag);
    final id = ++_generation;
    final previous = state.portfolio;
    final nextQuery = reset ? '' : (search ?? state.query);
    final nextStatus = reset ? null : state.status;
    final nextStageKey = reset ? null : state.stageKey;
    final nextStepStatus = reset ? null : state.stepStatus;
    final trimmedSearch = nextQuery.trim();
    emit(
      MainLoading(
        portfolio: previous,
        query: nextQuery,
        status: nextStatus,
        stageKey: nextStageKey,
        stepStatus: nextStepStatus,
        unreadCount: state.unreadCount,
        serverFiltered: state.serverFiltered,
      ),
    );
    try {
      final result = await _repository.getProjects(
        language,
        search: trimmedSearch.isEmpty ? null : trimmedSearch,
      );
      if (isClosed || id != _generation) return;
      final unread = await _fetchUnreadCount(language);
      if (isClosed || id != _generation) return;
      _loadedSearch = trimmedSearch.isEmpty ? null : trimmedSearch;
      emit(
        MainLoaded(
          portfolio: result,
          query: state.query,
          status: state.status,
          stageKey: state.stageKey,
          stepStatus: state.stepStatus,
          unreadCount: unread,
          serverFiltered: _repository.supportsServerSearch,
        ),
      );
    } on ServerException {
      if (isClosed || id != _generation) return;
      emit(
        MainError(
          portfolio: previous,
          query: state.query,
          status: state.status,
          stageKey: state.stageKey,
          stepStatus: state.stepStatus,
          unreadCount: state.unreadCount,
          serverFiltered: state.serverFiltered,
        ),
      );
    }
  }

  Future<void> loadMore(String language) async {
    final current = state;
    if (isClosed ||
        current is! MainLoaded ||
        current.pageStatus == ProjectsPageStatus.loading) {
      return;
    }
    final portfolio = current.portfolio!;
    final page = portfolio.nextPage;
    if (page == null) return;

    final generation = _generation;
    emit(current.withPage(ProjectsPageStatus.loading));
    try {
      final result = await _repository.getProjectsPage(
        language,
        search: _loadedSearch,
        page: page,
      );
      if (isClosed || generation != _generation) return;
      final latest = state as MainLoaded;
      final seen = {for (final project in portfolio.projects) project.id};
      emit(
        latest.withPage(
          ProjectsPageStatus.idle,
          portfolio: Portfolio(
            name: portfolio.name,
            phone: portfolio.phone,
            projects: [
              ...portfolio.projects,
              for (final project in result.projects)
                if (seen.add(project.id)) project,
            ],
            stats: portfolio.stats ?? result.stats,
            nextPage: result.nextPage,
            resultCount: result.resultCount ?? portfolio.resultCount,
          ),
        ),
      );
    } on ServerException {
      if (isClosed || generation != _generation) return;
      emit((state as MainLoaded).withPage(ProjectsPageStatus.failed));
    }
  }

  void search(String language, String query, {bool immediate = false}) {
    if (!_repository.supportsServerSearch) {
      filter(query, state.status);
      return;
    }
    if (immediate) {
      load(language, search: query);
      return;
    }
    final changed = query.trim() != state.query.trim();
    if (changed) _generation++;
    _emitWithFilters(query: query, searching: changed);
    EasyDebounce.debounce(_searchDebounceTag, searchDebounceDuration, () {
      if (isClosed) return;
      load(language, search: query);
    });
  }

  void selectStage(ProjectStageKey? stageKey) {
    _emitWithFilters(stageKey: stageKey, updateStageKey: true);
  }

  void selectStepStatus(ProjectStepStatus? stepStatus) {
    _emitWithFilters(stepStatus: stepStatus, updateStepStatus: true);
  }

  Future<int> _fetchUnreadCount(String language) async {
    final repo = _notifications;
    if (repo == null) return 0;
    try {
      return await repo.getUnreadCount(language);
    } on ServerException {
      return 0;
    }
  }

  Future<void> refreshUnreadCount(String language) async {
    final current = state;
    if (current is! MainLoaded) return;
    final generation = _generation;
    final unread = await _fetchUnreadCount(language);
    final latest = state;
    if (isClosed || generation != _generation || latest is! MainLoaded) return;
    emit(
      MainLoaded(
        portfolio: latest.portfolio!,
        query: latest.query,
        status: latest.status,
        stageKey: latest.stageKey,
        stepStatus: latest.stepStatus,
        unreadCount: unread,
        serverFiltered: latest.serverFiltered,
        pageStatus: latest.pageStatus,
      ),
    );
  }

  void filter(String query, InspectionStatus? status) {
    final keepServerFiltered = state.serverFiltered && query == state.query;
    _emitWithFilters(
      query: query,
      status: status,
      updateStatus: true,
      serverFiltered: keepServerFiltered,
    );
  }

  void _emitWithFilters({
    String? query,
    InspectionStatus? status,
    bool updateStatus = false,
    ProjectStageKey? stageKey,
    bool updateStageKey = false,
    ProjectStepStatus? stepStatus,
    bool updateStepStatus = false,
    bool? serverFiltered,
    bool searching = false,
  }) {
    final current = state;
    final nextQuery = query ?? current.query;
    final nextStatus = updateStatus ? status : current.status;
    final nextStageKey = updateStageKey ? stageKey : current.stageKey;
    final nextStepStatus = updateStepStatus ? stepStatus : current.stepStatus;
    final nextServerFiltered = serverFiltered ?? current.serverFiltered;
    if (current is MainLoading || searching) {
      emit(
        MainLoading(
          portfolio: current.portfolio,
          query: nextQuery,
          status: nextStatus,
          stageKey: nextStageKey,
          stepStatus: nextStepStatus,
          unreadCount: current.unreadCount,
          serverFiltered: nextServerFiltered,
        ),
      );
    } else if (current is MainError) {
      emit(
        MainError(
          message: current.message,
          portfolio: current.portfolio,
          query: nextQuery,
          status: nextStatus,
          stageKey: nextStageKey,
          stepStatus: nextStepStatus,
          unreadCount: current.unreadCount,
          serverFiltered: nextServerFiltered,
        ),
      );
    } else if (current is MainLoaded) {
      emit(
        MainLoaded(
          portfolio: current.portfolio!,
          query: nextQuery,
          status: nextStatus,
          stageKey: nextStageKey,
          stepStatus: nextStepStatus,
          unreadCount: current.unreadCount,
          serverFiltered: nextServerFiltered,
          pageStatus: current.pageStatus,
        ),
      );
    } else {
      emit(
        MainInitial(
          query: nextQuery,
          status: nextStatus,
          stageKey: nextStageKey,
          stepStatus: nextStepStatus,
          unreadCount: current.unreadCount,
          serverFiltered: nextServerFiltered,
        ),
      );
    }
  }

  Future<Either<Failure, List<String>>?> loadNotifications(
    String language,
  ) async {
    if (_loadingNotifications || state.portfolio == null) return null;
    final generation = _generation;
    _loadingNotifications = true;
    try {
      final alerts = await _repository.getNotifications(language);
      if (isClosed || generation != _generation) return null;
      return Right(alerts);
    } on ServerException {
      if (isClosed || generation != _generation) return null;
      return Left(ServerFailure());
    } finally {
      _loadingNotifications = false;
    }
  }

  Future<void> logout() {
    EasyDebounce.cancel(_searchDebounceTag);
    _generation++;
    _notifications?.reset();
    emit(const MainInitial());
    return _login.signOut();
  }

  @override
  Future<void> close() {
    EasyDebounce.cancel(_searchDebounceTag);
    return super.close();
  }
}
