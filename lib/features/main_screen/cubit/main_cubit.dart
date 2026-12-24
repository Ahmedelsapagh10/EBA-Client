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
    final trimmedSearch = nextQuery.trim();
    emit(
      MainLoading(
        portfolio: previous,
        query: nextQuery,
        status: nextStatus,
        unreadCount: state.unreadCount,
        serverFiltered: state.serverFiltered,
      ),
    );
    try {
      final result = await _repository.getProjects(
        language,
        search: trimmedSearch.isEmpty ? null : trimmedSearch,
      );
      final unread = await _fetchUnreadCount(language);
      if (isClosed || id != _generation) return;
      emit(
        MainLoaded(
          portfolio: result,
          query: state.query,
          status: state.status,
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
          unreadCount: state.unreadCount,
          serverFiltered: state.serverFiltered,
        ),
      );
    }
  }

  void search(String language, String query, {bool immediate = false}) {
    if (!_repository.supportsServerSearch) {
      filter(query, state.status);
      return;
    }
    _emitUpdatedQuery(query);
    if (immediate) {
      EasyDebounce.cancel(_searchDebounceTag);
      load(language, search: query);
      return;
    }
    EasyDebounce.debounce(_searchDebounceTag, searchDebounceDuration, () {
      if (isClosed) return;
      load(language, search: query);
    });
  }

  void _emitUpdatedQuery(String query) {
    final current = state;
    if (current is MainLoading) {
      emit(
        MainLoading(
          portfolio: current.portfolio,
          query: query,
          status: current.status,
          unreadCount: current.unreadCount,
          serverFiltered: current.serverFiltered,
        ),
      );
    } else if (current is MainError) {
      emit(
        MainError(
          message: current.message,
          portfolio: current.portfolio,
          query: query,
          status: current.status,
          unreadCount: current.unreadCount,
          serverFiltered: current.serverFiltered,
        ),
      );
    } else if (current is MainLoaded) {
      emit(
        MainLoaded(
          portfolio: current.portfolio!,
          query: query,
          status: current.status,
          unreadCount: current.unreadCount,
          serverFiltered: current.serverFiltered,
        ),
      );
    } else {
      emit(
        MainInitial(
          query: query,
          status: current.status,
          unreadCount: current.unreadCount,
          serverFiltered: current.serverFiltered,
        ),
      );
    }
  }

  Future<int> _fetchUnreadCount(String language) async {
    final repo = _notifications;
    if (repo == null) return 0;
    try {
      final items = await repo.getNotifications(language);
      return items.where((item) => !item.isRead).length;
    } on ServerException {
      return 0;
    }
  }

  Future<void> refreshUnreadCount(String language) async {
    final current = state;
    if (current is! MainLoaded) return;
    final generation = _generation;
    final unread = await _fetchUnreadCount(language);
    if (isClosed || generation != _generation || state is! MainLoaded) return;
    emit(
      MainLoaded(
        portfolio: state.portfolio!,
        query: state.query,
        status: state.status,
        unreadCount: unread,
        serverFiltered: state.serverFiltered,
      ),
    );
  }

  void filter(String query, InspectionStatus? status) {
    final current = state;
    final keepServerFiltered = current.serverFiltered && query == current.query;
    if (current is MainLoading) {
      emit(
        MainLoading(
          portfolio: current.portfolio,
          query: query,
          status: status,
          unreadCount: current.unreadCount,
          serverFiltered: keepServerFiltered,
        ),
      );
    } else if (current is MainError) {
      emit(
        MainError(
          message: current.message,
          portfolio: current.portfolio,
          query: query,
          status: status,
          unreadCount: current.unreadCount,
          serverFiltered: keepServerFiltered,
        ),
      );
    } else if (current is MainLoaded) {
      emit(
        MainLoaded(
          portfolio: current.portfolio!,
          query: query,
          status: status,
          unreadCount: current.unreadCount,
          serverFiltered: keepServerFiltered,
        ),
      );
    } else {
      emit(
        MainInitial(
          query: query,
          status: status,
          unreadCount: current.unreadCount,
          serverFiltered: keepServerFiltered,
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
