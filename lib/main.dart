import 'features/login/data/login_repo.dart';
import 'features/main_screen/data/main_repo.dart';
import 'features/inspection_request/data/request_repo.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'app.dart';
import 'core/initialization/app_initializer.dart';
import 'core/utils/restart_app_class.dart';
import 'features/notifications/data/notifications_repo.dart';
import 'fake/local_notifications.dart';
import 'fake/local_portfolio.dart';
import 'fake/login.dart';

Future<void> main() {
  final portfolio = LocalPortfolio();
  return startClient(
    login: InternalLogin(
      acceptAny: !const bool.fromEnvironment('EBA_STRICT_LOGIN'),
    ),
    projects: portfolio,
    requests: LocalRequests(portfolio),
    notifications: LocalNotifications(),
  );
}

Future<void> startClient({
  LoginRepo? login,
  MainRepo? projects,
  RequestRepo? requests,
  NotificationsRepo? notifications,
}) async {
  await initializeApp(
    login: login,
    projects: projects,
    requests: requests,
    notifications: notifications,
  );
  runApp(
    EasyLocalization(
      supportedLocales: const [Locale('ar', ''), Locale('en', '')],
      path: 'assets/lang',
      saveLocale: true,
      startLocale: const Locale('ar', ''),
      fallbackLocale: const Locale('ar', ''),
      child: HotRestartController(
        child: ScreenUtilInit(
          designSize: const Size(360, 690),
          minTextAdapt: true,
          splitScreenMode: true,
          builder: (ctx, child) {
            return const MyApp();
          },
        ),
      ),
    ),
  );
}
