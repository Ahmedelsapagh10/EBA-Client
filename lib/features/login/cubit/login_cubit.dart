import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/login_repo.dart';
import '../data/model/login_challenge.dart';
import 'login_state.dart';

class LoginCubit extends Cubit<LoginState> {
  LoginCubit(this._repo) : super(const LoginPhoneEntry());

  static const _resendDelay = 45;
  final LoginRepo _repo;
  Timer? _resendTimer;

  void requestCode(String phone) {
    if (state is! LoginPhoneEntry) return;

    if (!RegExp(r'^0?5[0-9]{8}$').hasMatch(phone)) {
      emit(const LoginPhoneEntry(issue: LoginIssue.invalidPhone));
      return;
    }

    final number = phone.startsWith('0') ? phone.substring(1) : phone;
    final challenge = _repo.requestDemoCode(number);
    if (challenge == null) {
      emit(const LoginPhoneEntry(issue: LoginIssue.unknownPhone));
      return;
    }

    _startResendTimer(challenge);
  }

  void editPhone() {
    if (state is! LoginCodeEntry) return;

    _resendTimer?.cancel();
    emit(const LoginPhoneEntry());
  }

  bool verifyCode(String code) {
    final current = state;
    if (current is! LoginCodeEntry) return false;

    if (code.length == LoginChallenge.codeLength &&
        _repo.verifyDemoCode(current.challenge, code)) {
      _resendTimer?.cancel();
      emit(const LoginVerified());
      return true;
    }

    emit(
      LoginCodeEntry(
        challenge: current.challenge,
        resendSeconds: current.resendSeconds,
        issue: code.length < LoginChallenge.codeLength
            ? LoginIssue.incompleteCode
            : LoginIssue.incorrectCode,
      ),
    );
    return false;
  }

  void resendCode() {
    final current = state;
    if (current is! LoginCodeEntry || current.resendSeconds != 0) return;

    final challenge = _repo.requestDemoCode(current.challenge.nationalNumber);
    if (challenge != null) _startResendTimer(challenge);
  }

  void _startResendTimer(LoginChallenge challenge) {
    _resendTimer?.cancel();
    emit(LoginCodeEntry(challenge: challenge, resendSeconds: _resendDelay));
    _resendTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      final current = state;
      if (current is! LoginCodeEntry) {
        timer.cancel();
        return;
      }

      final remaining = (_resendDelay - timer.tick).clamp(0, _resendDelay);
      if (remaining == 0) timer.cancel();
      emit(
        LoginCodeEntry(
          challenge: challenge,
          resendSeconds: remaining,
          issue: current.issue,
        ),
      );
    });
  }

  @override
  Future<void> close() {
    _resendTimer?.cancel();
    return super.close();
  }
}
