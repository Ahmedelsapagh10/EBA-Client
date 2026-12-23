import 'package:dio/dio.dart';
import 'package:get/get.dart' hide FormData;

import '../../config/routes/app_routes.dart';
import '../../features/login/data/login_repo.dart';
import '../utils/app_strings.dart';
import 'end_points.dart';

class AppInterceptors extends Interceptor {
  AppInterceptors(LoginRepo login) : _resolveLogin = (() => login);

  AppInterceptors.lazy(this._resolveLogin);

  final LoginRepo Function() _resolveLogin;
  bool _handlingUnauthorized = false;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    if (options.data is! FormData) {
      options.headers[AppStrings.contentType] = AppStrings.applicationJson;
    }
    handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    final status = err.response?.statusCode;
    final logoutPath = EndPoints.logout.path;
    final isLogoutRequest =
        logoutPath != null && err.requestOptions.path.endsWith(logoutPath);
    if ((status == 401 || status == 407) &&
        !_handlingUnauthorized &&
        !isLogoutRequest) {
      final login = _resolveLogin();
      if (login.signedIn) {
        _handlingUnauthorized = true;
        try {
          await login.clearLocalSession();
        } finally {
          _handlingUnauthorized = false;
          Get.offAllNamed(Routes.loginRoute);
          handler.next(err);
        }
        return;
      }
    }
    handler.next(err);
  }
}
