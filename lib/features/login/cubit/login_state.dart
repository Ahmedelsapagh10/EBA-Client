import 'package:equatable/equatable.dart';

import '../data/model/login_challenge.dart';

enum LoginIssue { invalidPhone, unknownPhone, incompleteCode, incorrectCode }

sealed class LoginState extends Equatable {
  const LoginState();
}

final class LoginPhoneEntry extends LoginState {
  const LoginPhoneEntry({this.issue});

  final LoginIssue? issue;

  @override
  List<Object?> get props => [issue];
}

final class LoginCodeEntry extends LoginState {
  const LoginCodeEntry({
    required this.challenge,
    required this.resendSeconds,
    this.issue,
  });

  final LoginChallenge challenge;
  final int resendSeconds;
  final LoginIssue? issue;

  @override
  List<Object?> get props => [challenge, resendSeconds, issue];
}

final class LoginVerified extends LoginState {
  const LoginVerified();

  @override
  List<Object?> get props => [];
}
