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

final class LoginPhoneEntry extends LoginState {
  const LoginPhoneEntry({this.issue, super.busy});

  final LoginIssue? issue;

  @override
  List<Object?> get props => [issue, busy];
}

final class LoginCodeEntry extends LoginState {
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

final class LoginVerified extends LoginState {
  const LoginVerified();

  @override
  List<Object?> get props => [];
}
