import '../error/exceptions.dart';

// Logical operations. Only confirmed HTTP contracts get a method and path.
enum EndPoints {
  requestCode(method: 'POST', path: 'resend/code'),
  resendCode(method: 'POST', path: 'resend/code'),
  verifyCode(method: 'POST', path: 'verify'),
  logout(method: 'POST', path: 'logout'),
  projects(method: 'GET', path: 'projects/list'),
  unreadNotificationsCount(method: 'GET', path: 'notifications/un-read'),
  notifications(method: 'GET', path: 'notifications/list'),
  setNotificationRead(method: 'POST', path: 'notification/update-is-read'),
  markAllNotificationsRead,
  inspection(method: 'POST', path: 'project/details'),
  reportArchive,
  shareLink,
  catalog,
  quote,
  submitOrder(method: 'POST', path: 'project/registration'),
  paymentStatus,
  forgotPassword,
  verifyRecoveryCode,
  resetPassword;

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

  static const baseUrl = 'https://ebatest.dla.lat/api/end/user/mobile/';

  static String get projectsUrl => projects.url;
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
