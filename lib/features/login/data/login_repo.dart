import 'model/login_challenge.dart';

class LoginRepo {
  static const demoPhone = '0551234567';
  static const demoCode = '1234';

  const LoginRepo();

  LoginChallenge? requestDemoCode(String nationalNumber) =>
      nationalNumber == demoPhone.substring(1)
      ? LoginChallenge(nationalNumber)
      : null;

  bool verifyDemoCode(LoginChallenge challenge, String code) =>
      challenge.nationalNumber == demoPhone.substring(1) && code == demoCode;
}
