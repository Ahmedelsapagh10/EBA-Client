import '../../../core/api/base_api_consumer.dart';
import '../../../core/api/end_points.dart';
import '../../../core/error/exceptions.dart';
import '../../../core/notification_services/device_push_token_service.dart';
import '../../../core/preferences/preferences.dart';
import 'model/login_challenge.dart';
import 'model/login_model.dart';

class LoginRepo {
  LoginRepo({BaseApiConsumer? api, DevicePushTokenService? deviceTokenService})
    : _api = api,
      _deviceTokenService = deviceTokenService;

  final BaseApiConsumer? _api;
  final DevicePushTokenService? _deviceTokenService;

  LoginModel? _session;

  bool get signedIn => _session?.isAuthenticated ?? false;

  LoginModel? get session => _session;

  Future<void> restoreSession() async {
    final stored = await Preferences.instance.getUserModel();
    _session = stored.isAuthenticated ? stored : null;
  }

  String? nationalNumber(String phone) {
    final normalized = _normalizeDigits(phone).trim();
    final withoutLeadingZero = normalized.startsWith('0')
        ? normalized.substring(1)
        : normalized;
    if (!RegExp(r'^5[0-9]{8}$').hasMatch(withoutLeadingZero)) return null;
    return withoutLeadingZero;
  }

  Future<LoginChallenge?> requestCode(String nationalNumber) =>
      _sendOtp(EndPoints.requestCode, nationalNumber);

  Future<LoginChallenge?> resendCode(LoginChallenge challenge) =>
      _sendOtp(EndPoints.resendCode, challenge.nationalNumber);

  Future<LoginChallenge?> _sendOtp(
    EndPoints endpoint,
    String nationalNumber,
  ) async {
    final api = _api;
    if (api == null) throw endpoint.unavailable;
    final normalized = this.nationalNumber(nationalNumber);
    if (normalized == null) return null;
    final challenge = LoginChallenge(normalized);
    try {
      final response = await api.post(
        endpoint.url,
        body: {'mobile': challenge.apiMobile},
        formDataIsEnabled: true,
      );
      if (response is Map && _isSuccess(response['success'])) {
        return challenge;
      }
      throw FetchDataException(_extractMessage(response));
    } on ValidationException {
      return null;
    }
  }

  Future<bool> verifyCode(LoginChallenge challenge, String code) async {
    final api = _api;
    if (api == null) throw EndPoints.verifyCode.unavailable;
    final normalizedCode = _normalizeDigits(code).trim();
    if (!RegExp(r'^\d{4}$').hasMatch(normalizedCode)) return false;

    final tokenService = _deviceTokenService ?? DevicePushTokenService();
    final device = await tokenService.getDeviceType();
    final token = await tokenService.getDeviceToken();

    try {
      final response = await api.post(
        EndPoints.verifyCode.url,
        body: {
          'mobile': challenge.apiMobile,
          'code': normalizedCode,
          'device': device,
          'token': token,
        },
        formDataIsEnabled: true,
      );
      if (response is! Map) {
        throw const FetchDataException();
      }
      final model = LoginModel.fromJson(
        response is Map<String, dynamic>
            ? response
            : Map<String, dynamic>.from(response),
      );
      if (model.success && model.isAuthenticated) {
        _session = model;
        await Preferences.instance.saveUserModel(model);
        return true;
      }
      if (!model.success) return false;
      throw FetchDataException(model.message);
    } on ValidationException {
      return false;
    } on BadRequestException {
      return false;
    }
  }

  Future<void> clearLocalSession() async {
    _session = null;
    await Preferences.instance.clearUser();
  }

  Future<void> signOut() async {
    final api = _api;
    final deviceId = _session?.device?.id;
    try {
      if (api != null && signedIn && deviceId != null) {
        await api.post(EndPoints.logout.url, body: {'device': deviceId});
      }
    } on ServerException {
      // Clear local credentials even when remote logout fails.
    } finally {
      await clearLocalSession();
    }
  }

  static String _normalizeDigits(String input) =>
      input.replaceAllMapped(RegExp(r'[٠-٩۰-۹]'), (match) {
        final digit = match[0]!.codeUnitAt(0);
        return (digit >= 0x06F0 ? digit - 0x06F0 : digit - 0x0660).toString();
      });

  static bool _isSuccess(dynamic value) {
    if (value is bool) return value;
    if (value is num) return value != 0;
    if (value is String) {
      final normalized = value.trim().toLowerCase();
      return normalized == '1' || normalized == 'true';
    }
    return false;
  }

  static String? _extractMessage(dynamic response) =>
      response is Map ? response['message']?.toString() : null;
}
