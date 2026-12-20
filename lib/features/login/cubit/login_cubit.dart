import '../../../core/error/exceptions.dart';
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

  Future<void> requestCode(String phone) async {
    if (state is! LoginPhoneEntry || state.busy) return;
    final number = _repo.nationalNumber(phone);
    if (number == null) {
      emit(const LoginPhoneEntry(issue: LoginIssue.invalidPhone));
      return;
    }
    final pending = LoginPhoneEntry(busy: true);
    emit(pending);
    try {
      final challenge = await _repo.requestCode(number);
      if (isClosed || !identical(state, pending)) return;
      if (challenge == null) {
        emit(const LoginPhoneEntry(issue: LoginIssue.unknownPhone));
      } else {
        _startResendTimer(challenge);
      }
    } on ServerException {
      if (!isClosed && identical(state, pending)) {
        emit(const LoginPhoneEntry(issue: LoginIssue.unavailable));
      }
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
      _feedback(current, LoginIssue.incompleteCode);
      return false;
    }
    emit(
      LoginCodeEntry(
        challenge: current.challenge,
        resendSeconds: current.resendSeconds,
        busy: true,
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
      _feedback(current, LoginIssue.incorrectCode);
    } on ServerException {
      _feedback(current, LoginIssue.unavailable);
    }
    return false;
  }

  bool _active(LoginCodeEntry attempt) {
    final latest = state;
    return !isClosed &&
        latest is LoginCodeEntry &&
        identical(latest.challenge, attempt.challenge);
  }

  void _feedback(LoginCodeEntry attempt, LoginIssue issue) {
    if (!_active(attempt)) return;
    emit(
      LoginCodeEntry(
        challenge: attempt.challenge,
        resendSeconds: (state as LoginCodeEntry).resendSeconds,
        issue: issue,
      ),
    );
  }

  Future<void> resendCode() async {
    final current = state;
    if (current is! LoginCodeEntry ||
        current.busy ||
        current.resendSeconds != 0) {
      return;
    }
    emit(
      LoginCodeEntry(
        challenge: current.challenge,
        resendSeconds: 0,
        busy: true,
      ),
    );
    try {
      final challenge = await _repo.resendCode(current.challenge);
      if (!_active(current)) return;
      if (challenge == null) {
        _feedback(current, LoginIssue.unknownPhone);
        return;
      }
      _startResendTimer(challenge);
    } on ServerException {
      _feedback(current, LoginIssue.unavailable);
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
      emit(
        LoginCodeEntry(
          challenge: challenge,
          resendSeconds: remaining,
          issue: current.issue,
          busy: current.busy,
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
