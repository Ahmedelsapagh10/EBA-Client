import '../../features/notifications/cubit/notifications_cubit.dart';
import '../../features/notifications/presentation/screens/notifications_screen.dart';
import '../../features/project/cubit/report.dart';
import '../../features/project/presentation/screens/report_screen.dart';
import 'package:easy_localization/easy_localization.dart';
import '../../features/login/data/login_repo.dart';
import '../../features/inspection_request/cubit/request_cubit.dart';
import '../../features/inspection_request/presentation/screens/request_screen.dart';
import '../../features/main_screen/data/model/inspection_project.dart';
import '../../features/project/cubit/project_cubit.dart';
import '../../features/project/cubit/notes_cubit.dart';
import '../../features/project/presentation/screens/project_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:eba_client/features/forget_password/screens/forgot_password_email_screen.dart';
import 'package:eba_client/features/forget_password/screens/forgot_password_otp_screen.dart';
import 'package:eba_client/features/forget_password/screens/forgot_password_reset_screen.dart';
import 'package:eba_client/features/forget_password/cubit/forget_password_cubit.dart';
import 'package:eba_client/features/login/cubit/login_cubit.dart';
import 'package:eba_client/features/main_screen/cubit/main_cubit.dart';
import 'package:eba_client/features/main_screen/screens/main_screen.dart';
import 'package:eba_client/features/on_boarding/screen/onboarding_screen.dart';
import 'package:eba_client/features/splash/screens/splash_screen.dart';
import 'package:eba_client/injector.dart' as injector;
import '../../core/utils/app_strings.dart';
import 'package:page_transition/page_transition.dart';
import '../../features/login/presentation/screens/login_screen.dart';

class ProjectRouteArgs {
  const ProjectRouteArgs(this.project, {this.initialTab = ProjectTab.overview});

  final InspectionProject project;
  final ProjectTab initialTab;
}

class Routes {
  static const report = '/project/report';
  static const project = '/project';
  static const request = '/request';
  static const notifications = '/notifications';
  static const String initialRoute = '/';
  static const String loginRoute = '/login';
  static const String mainRoute = '/main';
  static const String forgotPasswordEmailRoute = '/forgot-password/email';
  static const String forgotPasswordOtpRoute = '/forgot-password/otp';
  static const String forgotPasswordResetRoute = '/forgot-password/reset';
  static const String onboardingPageScreenRoute = '/onboardingPageScreenRoute';
}

class AppRoutes {
  static Route onGenerateRoute(RouteSettings settings) {
    final locator = injector.serviceLocator;
    if ({
          Routes.report,
          Routes.project,
          Routes.request,
          Routes.notifications,
          Routes.mainRoute,
        }.contains(settings.name) &&
        !locator<LoginRepo>().signedIn) {
      return onGenerateRoute(const RouteSettings(name: Routes.loginRoute));
    }
    switch (settings.name) {
      case Routes.report:
        final report = settings.arguments;
        if (report is! Report) return undefinedRoute();
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => ReportScreen(report: report),
        );
      case Routes.project:
        final args = settings.arguments;
        final InspectionProject project;
        final ProjectTab initialTab;
        if (args is InspectionProject) {
          project = args;
          initialTab = ProjectTab.overview;
        } else if (args is ProjectRouteArgs) {
          project = args.project;
          initialTab = args.initialTab;
        } else {
          return undefinedRoute();
        }
        return MaterialPageRoute(
          settings: settings,
          builder: (context) {
            final language = context.locale.languageCode;
            return MultiBlocProvider(
              providers: [
                BlocProvider(
                  create: (_) =>
                      locator<ProjectCubit>(param1: project)
                        ..load(language, initialTab: initialTab),
                ),
                BlocProvider(create: (_) => locator<NotesCubit>()),
              ],
              child: ProjectScreen(initialTab: initialTab),
            );
          },
        );
      case Routes.notifications:
        final portfolio = settings.arguments;
        if (portfolio is! Portfolio) return undefinedRoute();
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (context) => BlocProvider(
            create: (_) =>
                locator<NotificationsCubit>()
                  ..load(context.locale.languageCode),
            child: NotificationsScreen(portfolio: portfolio),
          ),
        );
      case Routes.request:
        final portfolio = settings.arguments;
        if (portfolio is! Portfolio) return undefinedRoute();
        return MaterialPageRoute<Object?>(
          settings: settings,
          builder: (_) => BlocProvider(
            create: (_) => locator<RequestCubit>(param1: portfolio)..load(),
            child: const RequestScreen(),
          ),
        );
      case Routes.initialRoute:
        return MaterialPageRoute(builder: (_) => const SplashScreen());

      case Routes.loginRoute:
        return PageTransition(
          child: BlocProvider(
            create: (_) => injector.serviceLocator<LoginCubit>(),
            child: const LoginScreen(),
          ),
          opaque: true,
          type: PageTransitionType.fade,
          alignment: Alignment.center,
          duration: const Duration(milliseconds: 800),
        );

      case Routes.onboardingPageScreenRoute:
        return PageTransition(
          child: const OnBoardingScreen(),
          type: PageTransitionType.fade,
          alignment: Alignment.center,
          duration: const Duration(milliseconds: 800),
        );
      case Routes.mainRoute:
        return PageTransition(
          child: BlocProvider(
            create: (_) => injector.serviceLocator<MainCubit>(),
            child: const MainScreen(),
          ),
          opaque: true,
          type: PageTransitionType.fade,
          alignment: Alignment.center,
          duration: const Duration(milliseconds: 800),
        );
      case Routes.forgotPasswordEmailRoute:
        return PageTransition(
          child: BlocProvider(
            create: (_) => injector.serviceLocator<ForgetPasswordCubit>(),
            child: const ForgotPasswordEmailScreen(),
          ),
          type: PageTransitionType.rightToLeft,
          alignment: Alignment.center,
          duration: const Duration(milliseconds: 400),
        );
      case Routes.forgotPasswordOtpRoute:
        return PageTransition(
          child: BlocProvider(
            create: (_) => injector.serviceLocator<ForgetPasswordCubit>(),
            child: const ForgotPasswordOtpScreen(),
          ),
          type: PageTransitionType.rightToLeft,
          alignment: Alignment.center,
          duration: const Duration(milliseconds: 400),
          settings: settings,
        );
      case Routes.forgotPasswordResetRoute:
        return PageTransition(
          child: BlocProvider(
            create: (_) => injector.serviceLocator<ForgetPasswordCubit>(),
            child: const ForgotPasswordResetScreen(),
          ),
          type: PageTransitionType.rightToLeft,
          alignment: Alignment.center,
          duration: const Duration(milliseconds: 400),
          settings: settings,
        );
      default:
        return undefinedRoute();
    }
  }

  static Route<dynamic> undefinedRoute() {
    return MaterialPageRoute(
      builder: (context) =>
          const Scaffold(body: Center(child: Text(AppStrings.noRouteFound))),
    );
  }
}
