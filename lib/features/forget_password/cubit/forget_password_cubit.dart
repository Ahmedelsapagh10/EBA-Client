import 'package:dartz/dartz.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/error/failures.dart';
import '../data/forget_password_repo.dart';
import '../data/model/forget_password_model.dart';
import 'forget_password_state.dart';

class ForgetPasswordCubit extends Cubit<ForgetPasswordState> {
  final ForgetPasswordRepo repo;
  ForgetPasswordCubit(this.repo) : super(ForgetPasswordInitial());

  Future<void> sendCode(String email) =>
      _run(() => repo.sendCode(email), ForgetPasswordCodeSent(email));
  Future<void> verifyCode(String email, String code) => _run(
    () => repo.verifyCode(email, code),
    ForgetPasswordCodeVerified(email, code),
  );
  Future<void> resetPassword(
    String email,
    String code,
    String newPassword,
    String confirmPassword,
  ) => _run(
    () => repo.resetPassword(email, code, newPassword, confirmPassword),
    ForgetPasswordSuccess('password_reset_success'),
  );

  Future<void> _run(
    Future<Either<Failure, ForgetPasswordResponse>> Function() action,
    ForgetPasswordState success,
  ) async {
    if (state is ForgetPasswordLoading) return;
    final pending = ForgetPasswordLoading();
    emit(pending);
    final result = await action();
    if (isClosed || !identical(state, pending)) return;
    emit(
      result.fold(
        (_) => ForgetPasswordError('service_unavailable'),
        (_) => success,
      ),
    );
  }

  void reset() => emit(ForgetPasswordInitial());
}
