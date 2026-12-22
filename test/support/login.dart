import 'package:eba_client/features/login/data/login_repo.dart';
import 'package:eba_client/features/login/data/model/login_challenge.dart';

import 'inspection_data.dart';

class InternalLogin extends LoginRepo {
  InternalLogin({this.acceptAny = true});

  // The strict mode also exercises unknown-number and incorrect-code states.
  final bool acceptAny;
  static String get phone => clientPhone;
  static const code = '1234';

  LoginChallenge? _challenge;
  bool _signedIn = false;
  @override
  bool get signedIn => _signedIn;

  @override
  String? nationalNumber(String phone) {
    if (acceptAny && RegExp(r'^[0-9]+$').hasMatch(phone)) {
      return super.nationalNumber(phone) ?? phone;
    }
    return super.nationalNumber(phone);
  }

  @override
  Future<LoginChallenge?> requestCode(String nationalNumber) async {
    if (nationalNumber.isEmpty ||
        (!acceptAny && nationalNumber != phone.substring(1))) {
      _challenge = null;
      return null;
    }
    return _challenge = LoginChallenge(nationalNumber);
  }

  @override
  Future<LoginChallenge?> resendCode(LoginChallenge challenge) async {
    if (!identical(_challenge, challenge)) return null;
    return requestCode(challenge.nationalNumber);
  }

  @override
  Future<bool> verifyCode(LoginChallenge challenge, String code) async {
    if (!identical(_challenge, challenge) ||
        code.length != LoginChallenge.codeLength ||
        !RegExp(r'^[0-9]+$').hasMatch(code) ||
        (!acceptAny && code != InternalLogin.code)) {
      return false;
    }
    _challenge = null;
    _signedIn = true;
    return true;
  }

  @override
  Future<void> signOut() async {
    _challenge = null;
    _signedIn = false;
  }
}
