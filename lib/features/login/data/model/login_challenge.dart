class LoginChallenge {
  const LoginChallenge(this.nationalNumber);

  static const codeLength = 4;
  static const countryCode = '+966';

  final String nationalNumber;

  String get displayNumber => '$countryCode $nationalNumber';
}
