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
  forgotPassword('POST', 'auth/forgot-password'),
  verifyRecoveryCode('POST', 'auth/verify-code'),
  resetPassword('POST', 'auth/reset-password');

  const EndPoints([this.method, this.path]);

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

  static const baseUrl = String.fromEnvironment('EBA_API_BASE_URL');
  static bool get configured {
    final uri = Uri.tryParse(baseUrl);
    return uri != null &&
        uri.scheme == 'https' &&
        uri.host.isNotEmpty &&
        baseUrl.endsWith('/');
  }
}
