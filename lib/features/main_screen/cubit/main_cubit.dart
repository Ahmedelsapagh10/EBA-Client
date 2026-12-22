import 'package:dartz/dartz.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/error/exceptions.dart';
import '../../../core/error/failures.dart';
import '../../login/data/login_repo.dart';
import '../data/main_repo.dart';
import '../data/model/inspection_project.dart';
import 'main_state.dart';

export 'main_state.dart';

class MainCubit extends Cubit<MainState> {
  MainCubit(this._repository, this._login) : super(const MainInitial());

  final MainRepo _repository;
  final LoginRepo _login;
  int _generation = 0;
  bool _loadingNotifications = false;

  Future<void> load(String language, {bool reset = false}) async {
    final id = ++_generation;
    final previous = state.portfolio;
    final nextQuery = reset ? '' : state.query;
    final nextStatus = reset ? null : state.status;
    emit(
      MainLoading(portfolio: previous, query: nextQuery, status: nextStatus),
    );
    try {
      final result = await _repository.getProjects(language);
      if (isClosed || id != _generation) return;
      emit(
        MainLoaded(portfolio: result, query: state.query, status: state.status),
      );
    } on ServerException {
      if (isClosed || id != _generation) return;
      emit(
        MainError(
          portfolio: previous,
          query: state.query,
          status: state.status,
        ),
      );
    }
  }

  void filter(String query, InspectionStatus? status) {
    final current = state;
    if (current is MainLoading) {
      emit(
        MainLoading(portfolio: current.portfolio, query: query, status: status),
      );
    } else if (current is MainError) {
      emit(
        MainError(
          message: current.message,
          portfolio: current.portfolio,
          query: query,
          status: status,
        ),
      );
    } else if (current is MainLoaded) {
      emit(
        MainLoaded(portfolio: current.portfolio!, query: query, status: status),
      );
    } else {
      emit(MainInitial(query: query, status: status));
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
    _generation++;
    emit(const MainInitial());
    return _login.signOut();
  }
}
