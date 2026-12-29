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
  projectSpaces(method: 'GET', path: 'project-spaces'),
  projectTickets(method: 'POST', path: 'project/tickets'),
  floorPlan,
  createPartialInspectionReport(
    method: 'POST',
    path: 'create-partial-inspection-report-for-project/:project_uuid',
  ),
  reportArchive,
  shareLink,
  catalog(method: 'GET', path: 'packages'),
  packageCategories(method: 'GET', path: 'package-category/list'),
  services(method: 'GET', path: 'services'),
  purposeExaminations(method: 'GET', path: 'purpose-examinations'),
  countries(method: 'GET', path: 'countries'),
  regions(method: 'GET', path: 'regions'),
  cities(method: 'GET', path: 'cities'),
  districts(method: 'GET', path: 'districts'),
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
  static String get projectSpacesUrl => projectSpaces.url;
  static String get projectTicketsUrl => projectTickets.url;
  static String createPartialInspectionReportUrl(String projectUuid) =>
      createPartialInspectionReport.url.replaceFirst(
        ':project_uuid',
        Uri.encodeComponent(projectUuid),
      );
  static String get packagesUrl => catalog.url;
  static String get packageCategoriesUrl => packageCategories.url;
  static String get servicesUrl => services.url;
  static String get purposeExaminationsUrl => purposeExaminations.url;
  static String get countriesUrl => countries.url;
  static String get regionsUrl => regions.url;
  static String get citiesUrl => cities.url;
  static String get districtsUrl => districts.url;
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
