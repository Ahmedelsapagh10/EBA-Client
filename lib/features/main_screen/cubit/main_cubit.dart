import 'package:dartz/dartz.dart';
import '../../../core/error/failures.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/error/exceptions.dart';
import '../../login/data/login_repo.dart';
import '../data/main_repo.dart';
import '../data/model/inspection_project.dart';

class MainState {
  const MainState({
    this.portfolio,
    this.query = '',
    this.status,
    this.loading = false,
    this.failed = false,
  });
  final Portfolio? portfolio;
  final String query;
  final InspectionStatus? status;
  final bool loading, failed;
  List<InspectionProject> get visible {
    final term = query.trim().toLowerCase();
    return portfolio?.projects
            .where(
              (project) =>
                  (status == null || status == project.status) &&
                  '${project.name} ${project.location}'.toLowerCase().contains(
                    term,
                  ),
            )
            .toList() ??
        [];
  }
}

class MainCubit extends Cubit<MainState> {
  MainCubit(this._repository, this._login) : super(const MainState());
  final MainRepo _repository;
  final LoginRepo _login;
  int _generation = 0;
  bool _loadingNotifications = false;
  Future<void> load(String language, {bool reset = false}) async {
    final id = ++_generation;
    final previous = state.portfolio;
    emit(
      MainState(
        portfolio: previous,
        loading: true,
        query: reset ? '' : state.query,
        status: reset ? null : state.status,
      ),
    );
    try {
      final result = await _repository.getProjects(language);
      if (!isClosed && id == _generation) {
        emit(
          MainState(
            portfolio: result,
            query: state.query,
            status: state.status,
          ),
        );
      }
    } on ServerException {
      if (!isClosed && id == _generation) {
        emit(
          MainState(
            portfolio: previous,
            query: state.query,
            status: state.status,
            failed: true,
          ),
        );
      }
    }
  }

  void filter(String query, InspectionStatus? status) => emit(
    MainState(
      portfolio: state.portfolio,
      query: query,
      status: status,
      loading: state.loading,
      failed: state.failed,
    ),
  );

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
    _generation++;
    emit(const MainState());
    return _login.signOut();
  }
}
