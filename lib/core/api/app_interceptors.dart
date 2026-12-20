import 'package:dio/dio.dart';
import 'package:get/get.dart';
import '../../features/login/data/login_repo.dart';
import '../utils/app_strings.dart';

class AppInterceptors extends Interceptor {
  AppInterceptors(this._login);
  final LoginRepo _login;
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    options.headers[AppStrings.contentType] = AppStrings.applicationJson;
    handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    final status = err.response?.statusCode;
    if ((status == 401 || status == 407) && _login.signedIn) {
      try {
        await _login.signOut();
      } finally {
        Get.offAllNamed('/');
        handler.next(err);
      }
      return;
    }
    handler.next(err);
  }
}
