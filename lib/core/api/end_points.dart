import '../error/exceptions.dart';

// Logical operations. Only confirmed HTTP contracts get a method and path.
enum EndPoints {
  requestCode,
  resendCode,
  verifyCode,
  projects,
  notifications,
  inspection,
  reportArchive,
  shareLink,
  catalog,
  quote,
  submitOrder,
  paymentStatus,
  forgotPassword(method: 'POST', path: 'auth/forgot-password'),
  verifyRecoveryCode(method: 'POST', path: 'auth/verify-code'),
  resetPassword(method: 'POST', path: 'auth/reset-password');

  const EndPoints({this.method, this.path});

  final String? method;
  final String? path;

  ServerException get unavailable => ServerException('Unavailable API: $name');

  String get url {
    final route = path;
    if (!configured || route == null || route.isEmpty || method == null) {
      throw unavailable;
    }
    return '$baseUrl$route';
  }

  static const baseUrl = 'https://ebatest.dla.lat/api/mobile/';

  static String get forgotPasswordUrl => forgotPassword.url;
  static String get verifyRecoveryCodeUrl => verifyRecoveryCode.url;
  static String get resetPasswordUrl => resetPassword.url;

  static bool get configured {
    final uri = Uri.tryParse(baseUrl);
    return uri != null &&
        uri.scheme == 'https' &&
        uri.host.isNotEmpty &&
        baseUrl.endsWith('/');
  }
}
