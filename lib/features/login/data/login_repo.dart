import '../../../core/api/end_points.dart';
import '../../../core/preferences/preferences.dart';
import 'model/login_challenge.dart';

class LoginRepo {
  bool get signedIn => false;

  String? nationalNumber(String phone) {
    if (!RegExp(r'^0?5[0-9]{8}$').hasMatch(phone)) return null;
    return phone.replaceFirst(RegExp('^0'), '');
  }

  Future<LoginChallenge?> requestCode(String nationalNumber) async =>
      throw EndPoints.requestCode.unavailable;

  Future<LoginChallenge?> resendCode(LoginChallenge challenge) async =>
      throw EndPoints.resendCode.unavailable;

  Future<bool> verifyCode(LoginChallenge challenge, String code) async =>
      throw EndPoints.verifyCode.unavailable;

  Future<void> signOut() async {
    await Preferences.instance.clearUser();
  }
}
