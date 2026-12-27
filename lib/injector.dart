import 'features/notifications/cubit/notifications_cubit.dart';
import 'features/notifications/data/notifications_repo.dart';
import 'features/project/cubit/project_cubit.dart';
import 'features/project/cubit/notes_cubit.dart';
import 'features/main_screen/data/model/inspection_project.dart';
import 'features/inspection_request/cubit/request_cubit.dart';
import 'features/inspection_request/data/request_repo.dart';
import 'package:dio/dio.dart';
import 'package:eba_client/config/themes/theme_cubit.dart';
import 'package:eba_client/features/login/cubit/login_cubit.dart';
import 'package:eba_client/features/login/data/login_repo.dart';
import 'package:eba_client/features/main_screen/cubit/main_cubit.dart';
import 'package:eba_client/features/forget_password/cubit/forget_password_cubit.dart';
import 'package:eba_client/features/forget_password/data/forget_password_repo.dart';
import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'core/api/app_interceptors.dart';
import 'core/api/base_api_consumer.dart';
import 'core/api/dio_consumer.dart';
import 'core/notification_services/device_push_token_service.dart';
import 'features/main_screen/data/main_repo.dart';

final serviceLocator = GetIt.instance;
void registerCubits() {
  serviceLocator.registerFactoryParam<ProjectCubit, InspectionProject, void>(
    (project, _) => ProjectCubit(serviceLocator(), project),
  );
  serviceLocator.registerFactory(NotesCubit.new);
  serviceLocator.registerFactoryParam<RequestCubit, Portfolio, void>(
    (portfolio, _) => RequestCubit(serviceLocator(), portfolio),
  );
  serviceLocator.registerFactory(() => LoginCubit(serviceLocator()));
  serviceLocator.registerFactory(
    () => MainCubit(serviceLocator(), serviceLocator(), serviceLocator()),
  );
  serviceLocator.registerFactory(
    () => NotificationsCubit(serviceLocator(), serviceLocator()),
  );
  serviceLocator.registerFactory(() => ThemeCubit());
  serviceLocator.registerFactory(() => ForgetPasswordCubit(serviceLocator()));
}

void registerRepositories({
  LoginRepo? login,
  MainRepo? projects,
  RequestRepo? requests,
  NotificationsRepo? notifications,
}) {
  serviceLocator.registerLazySingleton<LoginRepo>(
    () =>
        login ??
        LoginRepo(api: serviceLocator(), deviceTokenService: serviceLocator()),
  );
  serviceLocator.registerLazySingleton<MainRepo>(
    () => projects ?? MainRepo(api: serviceLocator(), login: serviceLocator()),
  );
  serviceLocator.registerLazySingleton<RequestRepo>(
    () => requests ?? RequestRepo(api: serviceLocator()),
  );
  serviceLocator.registerLazySingleton<NotificationsRepo>(
    () => notifications ?? NotificationsRepo(api: serviceLocator()),
  );
  serviceLocator.registerLazySingleton(
    () => ForgetPasswordRepo(serviceLocator()),
  );
}

Future<void> setupDependencies() async {
  await serviceLocator.reset();
  final sharedPreferences = await SharedPreferences.getInstance();
  serviceLocator.registerLazySingleton(() => sharedPreferences);

  serviceLocator.registerLazySingleton<DevicePushTokenService>(
    DevicePushTokenService.new,
  );
  serviceLocator.registerLazySingleton<BaseApiConsumer>(
    () => DioConsumer(client: serviceLocator()),
  );
  serviceLocator.registerLazySingleton(
    () => AppInterceptors.lazy(() => serviceLocator<LoginRepo>()),
  );

  serviceLocator.registerLazySingleton(
    () => Dio(
      BaseOptions(
        contentType: 'application/json',
        headers: {'Accept': 'application/json'},
      ),
    ),
  );
}
