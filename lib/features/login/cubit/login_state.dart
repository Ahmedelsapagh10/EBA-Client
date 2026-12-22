import 'package:equatable/equatable.dart';

import '../data/model/login_challenge.dart';

enum LoginIssue {
  unavailable,
  invalidPhone,
  unknownPhone,
  incompleteCode,
  incorrectCode,
}

sealed class LoginState extends Equatable {
  const LoginState({this.busy = false});
  final bool busy;
}

class LoginPhoneEntry extends LoginState {
  const LoginPhoneEntry({this.issue, super.busy});

  final LoginIssue? issue;

  @override
  List<Object?> get props => [issue, busy];
}

final class LoginPhoneLoading extends LoginPhoneEntry {
  const LoginPhoneLoading() : super(busy: true);
}

final class LoginPhoneError extends LoginPhoneEntry {
  const LoginPhoneError(LoginIssue issue) : super(issue: issue);
}

class LoginCodeEntry extends LoginState {
  const LoginCodeEntry({
    required this.challenge,
    required this.resendSeconds,
    this.issue,
    super.busy,
  });

  final LoginChallenge challenge;
  final int resendSeconds;
  final LoginIssue? issue;

  @override
  List<Object?> get props => [challenge, resendSeconds, issue, busy];
}

final class LoginCodeLoading extends LoginCodeEntry {
  const LoginCodeLoading({
    required super.challenge,
    required super.resendSeconds,
  }) : super(busy: true);
}

final class LoginCodeError extends LoginCodeEntry {
  const LoginCodeError({
    required super.challenge,
    required super.resendSeconds,
    required LoginIssue super.issue,
  });
}

final class LoginVerified extends LoginState {
  const LoginVerified();

  @override
  List<Object?> get props => [];
}
