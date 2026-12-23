class LoginChallenge {
  const LoginChallenge(this.nationalNumber);

  static const codeLength = 4;
  static const phoneLength = 9;
  static const fixedZeroPrefix = '0';
  static const countryCode = '+966';

  final String nationalNumber;

  String get apiMobile => '$fixedZeroPrefix$nationalNumber';

  String get displayNumber => '$countryCode $nationalNumber';
}
