import 'package:dio/dio.dart';
import 'package:eba_client/config/routes/app_routes.dart';
import 'package:eba_client/core/api/app_interceptors.dart';
import 'package:eba_client/core/api/base_api_consumer.dart';
import 'package:eba_client/core/api/dio_consumer.dart';
import 'package:eba_client/core/api/end_points.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';
import 'package:eba_client/core/error/exceptions.dart';
import 'package:eba_client/core/notification_services/device_push_token_service.dart';
import 'package:eba_client/core/utils/app_strings.dart';
import 'package:eba_client/features/login/data/login_repo.dart';
import 'package:eba_client/features/login/data/model/login_challenge.dart';
import 'package:eba_client/features/login/data/model/login_model.dart';
import 'package:eba_client/injector.dart' as injector;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart' hide FormData, Response;
import 'package:shared_preferences/shared_preferences.dart';

class _FakeApi implements BaseApiConsumer {
  final List<_RecordedCall> calls = [];
  Future<dynamic> Function(String path, Map<String, dynamic>? body, bool form)?
  onPost;

  @override
  Future<dynamic> post(
    String path, {
    Map<String, dynamic>? body,
    bool formDataIsEnabled = false,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    calls.add(_RecordedCall(path, body, formDataIsEnabled));
    return onPost?.call(path, body, formDataIsEnabled);
  }

  @override
  Future<dynamic> get(
    String path, {
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) => throw UnimplementedError();

  @override
  Future<dynamic> put(
    String path, {
    bool formDataIsEnabled = false,
    Map<String, dynamic>? body,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) => throw UnimplementedError();

  @override
  Future<dynamic> delete(
    String path, {
    bool formDataIsEnabled = false,
    Map<String, dynamic>? body,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) => throw UnimplementedError();
}

class _RecordedCall {
  const _RecordedCall(this.path, this.body, this.formDataIsEnabled);
  final String path;
  final Map<String, dynamic>? body;
  final bool formDataIsEnabled;
}

class _FakeDevicePushTokenService extends DevicePushTokenService {
  _FakeDevicePushTokenService({this.deviceType = 'huawei', this.token = ''});
  final String deviceType;
  final String token;

  @override
  Future<String> getDeviceType() async => deviceType;

  @override
  Future<String> getDeviceToken() async => token;
}

class _CaptureHandler extends RequestInterceptorHandler {
  RequestOptions? nextOptions;

  @override
  void next(RequestOptions requestOptions) {
    nextOptions = requestOptions;
  }
}

class _CaptureErrorHandler extends ErrorInterceptorHandler {
  DioException? nextError;

  @override
  void next(DioException err) {
    nextError = err;
  }
}

Map<String, dynamic> _verifySuccessJson({String token = '247|secret-token'}) =>
    {
      'message': 'تم تسجيل الدخول بنجاح',
      'token': token,
      'id': 1,
      'name': 'eba EndUser',
      'image': null,
      'national_id': '840987212',
      'notification': 0,
      'dark_mode': 0,
      'language': 'ar',
      'mobile': '0550000000',
      'device': {'id': 1, 'name': 'huawei'},
      'success': true,
      'code': 200,
    };

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('LoginModel', () {
    test('round-trips JSON and never leaks token in toString', () {
      const secretToken = '247|very-secret-value';
      final model = LoginModel.fromJson(_verifySuccessJson(token: secretToken));

      expect(model.isAuthenticated, isTrue);
      expect(model.id, 1);
      expect(model.name, 'eba EndUser');
      expect(model.nationalId, '840987212');
      expect(model.notificationsEnabled, isFalse);
      expect(model.darkMode, isFalse);
      expect(model.language, 'ar');
      expect(model.mobile, '0550000000');
      expect(model.device, const AuthDevice(id: 1, name: 'huawei'));
      expect(model.toString(), isNot(contains(secretToken)));
      expect(LoginModel.fromJson(model.toJson()), model);
    });

    test('parses boolean flags and rejects blank token', () {
      final model = LoginModel.fromJson({
        ..._verifySuccessJson(token: '   '),
        'notification': true,
        'dark_mode': true,
      });

      expect(model.isAuthenticated, isFalse);
      expect(model.notificationsEnabled, isTrue);
      expect(model.darkMode, isTrue);
    });
  });

  group('LoginRepo validation and OTP APIs', () {
    test('normalizes Arabic/Persian digits and validates 9-digit 5XXXXXXX', () {
      final repo = LoginRepo();
      expect(repo.nationalNumber('550000000'), '550000000');
      expect(repo.nationalNumber('0550000000'), '550000000');
      expect(repo.nationalNumber('٠٥٥١٢٣٤٥٦٧'), '551234567');
      expect(repo.nationalNumber('۰۵۵۱۲۳۴۵۶۷'), '551234567');
      expect(repo.nationalNumber('455000000'), isNull);
      expect(repo.nationalNumber('55000000'), isNull);
      expect(repo.nationalNumber('5500000000'), isNull);
      expect(repo.nationalNumber('55abc4567'), isNull);
    });

    test(
      'requestCode and resendCode send multipart mobile with leading 0',
      () async {
        final api = _FakeApi()
          ..onPost = (path, body, form) async => {
            'message': 'تم إرسال الكود بنجاح',
            'success': true,
            'code': 200,
          };
        final repo = LoginRepo(api: api);

        final challenge = await repo.requestCode('550000000');
        expect(challenge?.nationalNumber, '550000000');
        expect(challenge?.apiMobile, '0550000000');
        expect(api.calls.last.path, EndPoints.requestCode.url);
        expect(api.calls.last.formDataIsEnabled, isTrue);
        expect(api.calls.last.body, {'mobile': '0550000000'});

        final resent = await repo.resendCode(challenge!);
        expect(resent?.apiMobile, '0550000000');
        expect(api.calls.last.path, EndPoints.resendCode.url);
      },
    );

    test(
      'requestCode returns null on 422 and throws on success:false',
      () async {
        final api = _FakeApi()
          ..onPost = (_, _, _) async => throw const ValidationException(
            'Validation error.',
            {'mobile': 'The selected mobile is invalid.'},
          );
        final repo = LoginRepo(api: api);
        expect(await repo.requestCode('550000000'), isNull);

        api.onPost = (_, _, _) async => {'message': 'Failed', 'success': false};
        expect(
          () => repo.requestCode('550000000'),
          throwsA(isA<FetchDataException>()),
        );
      },
    );

    test('requestCode throws unavailable when API is absent', () {
      expect(
        () => LoginRepo().requestCode('550000000'),
        throwsA(isA<ServerException>()),
      );
    });

    test(
      'verifyCode sends multipart payload with device and push token',
      () async {
        final api = _FakeApi()
          ..onPost = (path, body, form) async => _verifySuccessJson();
        final repo = LoginRepo(
          api: api,
          deviceTokenService: _FakeDevicePushTokenService(
            deviceType: 'huawei',
            token: 'hms-push-token',
          ),
        );

        final ok = await repo.verifyCode(
          const LoginChallenge('550000000'),
          '٥٥٥٥',
        );
        expect(ok, isTrue);
        expect(repo.signedIn, isTrue);
        expect(repo.session?.device?.id, 1);
        expect(api.calls.last.path, EndPoints.verifyCode.url);
        expect(api.calls.last.formDataIsEnabled, isTrue);
        expect(api.calls.last.body, {
          'mobile': '0550000000',
          'code': '5555',
          'device': 'huawei',
          'token': 'hms-push-token',
        });
      },
    );

    test('verifyCode handles invalid length, 422, and 400 safely', () async {
      final api = _FakeApi();
      final repo = LoginRepo(
        api: api,
        deviceTokenService: _FakeDevicePushTokenService(),
      );

      expect(
        await repo.verifyCode(const LoginChallenge('550000000'), '12'),
        isFalse,
      );
      expect(api.calls, isEmpty);

      api.onPost = (_, _, _) async => throw const ValidationException();
      expect(
        await repo.verifyCode(const LoginChallenge('550000000'), '1234'),
        isFalse,
      );
      expect(repo.signedIn, isFalse);

      api.onPost = (_, _, _) async => throw const BadRequestException();
      expect(
        await repo.verifyCode(const LoginChallenge('550000000'), '1234'),
        isFalse,
      );
      expect(repo.signedIn, isFalse);
    });

    test(
      'signOut posts device id as JSON and clears session even on error',
      () async {
        final api = _FakeApi()
          ..onPost = (path, body, form) async {
            if (path == EndPoints.verifyCode.url) return _verifySuccessJson();
            return {'message': 'تم تسجيل الخروج', 'success': true, 'code': 200};
          };
        final repo = LoginRepo(
          api: api,
          deviceTokenService: _FakeDevicePushTokenService(),
        );

        await repo.verifyCode(const LoginChallenge('550000000'), '5555');
        expect(repo.signedIn, isTrue);

        await repo.signOut();
        expect(repo.signedIn, isFalse);
        expect(repo.session, isNull);
        expect(api.calls.last.path, EndPoints.logout.url);
        expect(api.calls.last.formDataIsEnabled, isFalse);
        expect(api.calls.last.body, {'device': 1});

        // Verify local session is still cleared when logout endpoint fails.
        api.onPost = (path, body, form) async {
          if (path == EndPoints.verifyCode.url) return _verifySuccessJson();
          throw const InternalServerErrorException();
        };
        await repo.verifyCode(const LoginChallenge('550000000'), '5555');
        await repo.signOut();
        expect(repo.signedIn, isFalse);
      },
    );
  });

  group('AppInterceptors', () {
    test(
      'preserves multipart FormData Content-Type and sets JSON otherwise',
      () {
        final interceptor = AppInterceptors(LoginRepo());

        final formOptions = RequestOptions(
          path: 'verify',
          data: FormData.fromMap({'mobile': '0550000000'}),
        );
        final formHandler = _CaptureHandler();
        interceptor.onRequest(formOptions, formHandler);
        expect(
          formHandler.nextOptions?.headers.containsKey(AppStrings.contentType),
          isFalse,
        );

        final jsonOptions = RequestOptions(path: 'logout', data: {'device': 1});
        final jsonHandler = _CaptureHandler();
        interceptor.onRequest(jsonOptions, jsonHandler);
        expect(
          jsonHandler.nextOptions?.headers[AppStrings.contentType],
          AppStrings.applicationJson,
        );
      },
    );

    testWidgets('401 clears local session without calling POST logout', (
      tester,
    ) async {
      await tester.pumpWidget(
        GetMaterialApp(
          initialRoute: '/home',
          getPages: [
            GetPage(
              name: '/home',
              page: () => const Scaffold(body: Text('home')),
            ),
            GetPage(
              name: Routes.loginRoute,
              page: () => const Scaffold(body: Text('login')),
            ),
          ],
        ),
      );
      final api = _FakeApi()
        ..onPost = (path, body, form) async => _verifySuccessJson();
      final repo = LoginRepo(
        api: api,
        deviceTokenService: _FakeDevicePushTokenService(),
      );
      await repo.verifyCode(const LoginChallenge('550000000'), '5555');
      api.calls.clear();

      final interceptor = AppInterceptors(repo);
      final request = RequestOptions(path: 'notifications/list');
      final error = DioException(
        requestOptions: request,
        response: Response(requestOptions: request, statusCode: 401),
      );
      final handler = _CaptureErrorHandler();
      interceptor.onError(error, handler);
      await tester.pumpAndSettle();

      expect(repo.signedIn, isFalse);
      expect(api.calls, isEmpty);
      expect(handler.nextError, error);
      expect(find.text('login'), findsOneWidget);
    });

    test(
      '401 on logout request does not clear session via interceptor',
      () async {
        final api = _FakeApi()
          ..onPost = (path, body, form) async => _verifySuccessJson();
        final repo = LoginRepo(
          api: api,
          deviceTokenService: _FakeDevicePushTokenService(),
        );
        await repo.verifyCode(const LoginChallenge('550000000'), '5555');

        final interceptor = AppInterceptors(repo);
        final request = RequestOptions(path: 'logout');
        final error = DioException(
          requestOptions: request,
          response: Response(requestOptions: request, statusCode: 401),
        );
        final handler = _CaptureErrorHandler();
        interceptor.onError(error, handler);

        expect(repo.signedIn, isTrue);
        expect(handler.nextError, error);
      },
    );
  });

  test(
    'DI resolves LoginRepo and BaseApiConsumer without circular error',
    () async {
      addTearDown(() async => injector.serviceLocator.reset());
      await injector.setupDependencies();
      injector.registerRepositories();

      final loginRepo = injector.serviceLocator<LoginRepo>();
      final apiConsumer = injector.serviceLocator<BaseApiConsumer>();

      expect(loginRepo, isA<LoginRepo>());
      expect(apiConsumer, isA<BaseApiConsumer>());
    },
  );

  test(
    'DioConsumer keeps standard PrettyDioLogger output sanitized in debug mode',
    () async {
      addTearDown(() async => injector.serviceLocator.reset());
      await injector.setupDependencies();
      injector.registerRepositories();

      final consumer =
          injector.serviceLocator<BaseApiConsumer>() as DioConsumer;
      final loggers = consumer.client.interceptors
          .whereType<PrettyDioLogger>()
          .toList();

      expect(loggers, hasLength(1));
      expect(loggers.single.requestHeader, isFalse);
      expect(loggers.single.requestBody, isTrue);
      expect(loggers.single.responseBody, isTrue);

      final redacted = DioConsumer.sanitizeLogLine(
        '{"Authorization": "Bearer 99|secret-jwt", "token": "abc123", "mobile": "0550000000"}',
      );
      expect(redacted, isNot(contains('secret-jwt')));
      expect(redacted, isNot(contains('abc123')));
      expect(redacted, contains('0550000000'));
    },
  );

  test(
    'PrettyDioLogger prints the request Bearer token after the response body',
    () async {
      await injector.setupDependencies();
      addTearDown(() => injector.serviceLocator.reset());

      final messages = <String>[];
      final originalDebugPrint = debugPrint;
      debugPrint = (message, {wrapWidth}) => messages.add(message ?? '');
      addTearDown(() => debugPrint = originalDebugPrint);

      final consumer =
          injector.serviceLocator<BaseApiConsumer>() as DioConsumer;
      final logger = consumer.client.interceptors
          .whereType<PrettyDioLogger>()
          .single;

      final anonymous = RequestOptions(path: EndPoints.projectsUrl);
      logger.onResponse(
        Response(requestOptions: anonymous, statusCode: 200),
        ResponseInterceptorHandler(),
      );
      expect(messages.join('\n'), isNot(contains('Auth token')));

      messages.clear();
      const authorization = 'Bearer 17|fixture-credential';
      final authenticated = RequestOptions(
        path: EndPoints.projectsUrl,
        headers: {'authorization': authorization},
      );
      logger.onRequest(authenticated, _CaptureHandler());
      expect(messages.join('\n'), isNot(contains(authorization)));

      final response = Response(
        requestOptions: authenticated,
        statusCode: 200,
        data: {'result': 'fixture-data'},
      );
      logger.onResponse(response, ResponseInterceptorHandler());

      expect(messages.join('\n'), contains('fixture-data'));
      expect(messages.last, 'Auth token ║ $authorization');
    },
  );
}
