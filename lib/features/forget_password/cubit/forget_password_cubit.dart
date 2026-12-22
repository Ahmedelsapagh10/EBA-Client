import 'package:flutter_bloc/flutter_bloc.dart';
import '../data/forget_password_repo.dart';
import 'forget_password_state.dart';

class ForgetPasswordCubit extends Cubit<ForgetPasswordState> {
  final ForgetPasswordRepo repo;

  ForgetPasswordCubit(this.repo) : super(ForgetPasswordInitial());

  Future<void> sendCode(String email) async {
    if (state is ForgetPasswordLoading) return;

    emit(ForgetPasswordLoading());
    final result = await repo.sendCode(email);
    if (isClosed || state is! ForgetPasswordLoading) return;

    result.fold(
      (failure) => emit(ForgetPasswordError('service_unavailable')),
      (response) => emit(ForgetPasswordCodeSent(email)),
    );
  }

  Future<void> verifyCode(String email, String code) async {
    if (state is ForgetPasswordLoading) return;

    emit(ForgetPasswordLoading());
    final result = await repo.verifyCode(email, code);
    if (isClosed || state is! ForgetPasswordLoading) return;

    result.fold(
      (failure) => emit(ForgetPasswordError('service_unavailable')),
      (response) => emit(ForgetPasswordCodeVerified(email, code)),
    );
  }

  Future<void> resetPassword(
    String email,
    String code,
    String newPassword,
    String confirmPassword,
  ) async {
    if (state is ForgetPasswordLoading) return;

    emit(ForgetPasswordLoading());
    final result = await repo.resetPassword(
      email,
      code,
      newPassword,
      confirmPassword,
    );
    if (isClosed || state is! ForgetPasswordLoading) return;

    result.fold(
      (failure) => emit(ForgetPasswordError('service_unavailable')),
      (response) => emit(ForgetPasswordSuccess('password_reset_success')),
    );
  }

  void reset() {
    emit(ForgetPasswordInitial());
  }
}
