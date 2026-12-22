import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/error/exceptions.dart';
import '../data/login_repo.dart';
import '../data/model/login_challenge.dart';
import 'login_state.dart';

class LoginCubit extends Cubit<LoginState> {
  LoginCubit(this._repo) : super(const LoginPhoneEntry());

  static const _resendDelay = 45;
  final LoginRepo _repo;
  Timer? _resendTimer;

  Future<void> requestCode(String phone) async {
    if (state is! LoginPhoneEntry || state.busy) return;
    final number = _repo.nationalNumber(phone);
    if (number == null) {
      emit(const LoginPhoneError(LoginIssue.invalidPhone));
      return;
    }
    emit(const LoginPhoneLoading());
    try {
      final challenge = await _repo.requestCode(number);
      if (isClosed || state is! LoginPhoneLoading) return;
      if (challenge == null) {
        emit(const LoginPhoneError(LoginIssue.unknownPhone));
      } else {
        _startResendTimer(challenge);
      }
    } on ServerException {
      if (isClosed || state is! LoginPhoneLoading) return;
      emit(const LoginPhoneError(LoginIssue.unavailable));
    }
  }

  void editPhone() {
    if (state is! LoginCodeEntry) return;
    _resendTimer?.cancel();
    emit(const LoginPhoneEntry());
  }

  Future<bool> verifyCode(String code) async {
    final current = state;
    if (current is! LoginCodeEntry || current.busy) return false;
    if (code.length != LoginChallenge.codeLength) {
      emit(
        LoginCodeError(
          challenge: current.challenge,
          resendSeconds: current.resendSeconds,
          issue: LoginIssue.incompleteCode,
        ),
      );
      return false;
    }
    emit(
      LoginCodeLoading(
        challenge: current.challenge,
        resendSeconds: current.resendSeconds,
      ),
    );
    try {
      final verified = await _repo.verifyCode(current.challenge, code);
      if (!_active(current)) return false;
      if (verified && _repo.signedIn) {
        _resendTimer?.cancel();
        emit(const LoginVerified());
        return true;
      }
      final latest = state as LoginCodeEntry;
      emit(
        LoginCodeError(
          challenge: current.challenge,
          resendSeconds: latest.resendSeconds,
          issue: LoginIssue.incorrectCode,
        ),
      );
    } on ServerException {
      if (!_active(current)) return false;
      final latest = state as LoginCodeEntry;
      emit(
        LoginCodeError(
          challenge: current.challenge,
          resendSeconds: latest.resendSeconds,
          issue: LoginIssue.unavailable,
        ),
      );
    }
    return false;
  }

  bool _active(LoginCodeEntry attempt) {
    final latest = state;
    return !isClosed &&
        latest is LoginCodeEntry &&
        identical(latest.challenge, attempt.challenge);
  }

  Future<void> resendCode() async {
    final current = state;
    if (current is! LoginCodeEntry ||
        current.busy ||
        current.resendSeconds != 0) {
      return;
    }
    emit(LoginCodeLoading(challenge: current.challenge, resendSeconds: 0));
    try {
      final challenge = await _repo.resendCode(current.challenge);
      if (!_active(current)) return;
      if (challenge == null) {
        final latest = state as LoginCodeEntry;
        emit(
          LoginCodeError(
            challenge: current.challenge,
            resendSeconds: latest.resendSeconds,
            issue: LoginIssue.unknownPhone,
          ),
        );
        return;
      }
      _startResendTimer(challenge);
    } on ServerException {
      if (!_active(current)) return;
      final latest = state as LoginCodeEntry;
      emit(
        LoginCodeError(
          challenge: current.challenge,
          resendSeconds: latest.resendSeconds,
          issue: LoginIssue.unavailable,
        ),
      );
    }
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
      if (current is LoginCodeLoading) {
        emit(LoginCodeLoading(challenge: challenge, resendSeconds: remaining));
      } else if (current is LoginCodeError) {
        emit(
          LoginCodeError(
            challenge: challenge,
            resendSeconds: remaining,
            issue: current.issue!,
          ),
        );
      } else {
        emit(LoginCodeEntry(challenge: challenge, resendSeconds: remaining));
      }
    });
  }

  @override
  Future<void> close() {
    _resendTimer?.cancel();
    return super.close();
  }
}
