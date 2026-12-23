import 'package:dio/dio.dart';
import 'package:eba_client/core/api/base_api_consumer.dart';
import 'package:eba_client/core/api/end_points.dart';
import 'package:eba_client/core/error/exceptions.dart';
import 'package:eba_client/core/error/failures.dart';
import 'package:eba_client/features/forget_password/data/forget_password_repo.dart';
import 'package:flutter_test/flutter_test.dart';

class _RecoveryClient extends Fake implements BaseApiConsumer {
  _RecoveryClient({this.response = const {'success': true}});

  final Object response;
  final paths = <String>[];
  final bodies = <Map<String, dynamic>?>[];

  @override
  Future<dynamic> post(
    String path, {
    bool formDataIsEnabled = false,
    Map<String, dynamic>? body,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    paths.add(path);
    bodies.add(body);
    final result = response;
    if (result is Exception) throw result;
    return result;
  }
}

void main() {
  test(
    'email recovery posts each request to its own URL with its own body',
    () async {
      final client = _RecoveryClient();
      final repo = ForgetPasswordRepo(client);
      const email = 'tester@example.org';
      final results = [
        await repo.sendCode(email),
        await repo.verifyCode(email, 'test'),
        await repo.resetPassword(email, 'test', 'example', 'example'),
      ];
      final recoveryConfigured =
          EndPoints.configured &&
          EndPoints.forgotPassword.path != null &&
          EndPoints.verifyRecoveryCode.path != null &&
          EndPoints.resetPassword.path != null;
      for (final result in results) {
        expect(result.isRight(), recoveryConfigured);
      }
      expect(client.paths, [
        if (recoveryConfigured) ...[
          '${EndPoints.baseUrl}auth/forgot-password',
          '${EndPoints.baseUrl}auth/verify-code',
          '${EndPoints.baseUrl}auth/reset-password',
        ],
      ]);
      expect(client.bodies, [
        if (recoveryConfigured) ...[
          {'email': email},
          {'email': email, 'code': 'test'},
          {
            'email': email,
            'code': 'test',
            'new_password': 'example',
            'new_password_confirmation': 'example',
          },
        ],
      ]);
    },
  );

  test('each recovery request returns ServerFailure on an error', () async {
    const email = 'tester@example.org';
    for (final response in [
      {'success': false},
      ['unexpected response'],
      const FetchDataException(),
      const FormatException(),
    ]) {
      final repo = ForgetPasswordRepo(_RecoveryClient(response: response));
      final results = [
        await repo.sendCode(email),
        await repo.verifyCode(email, 'test'),
        await repo.resetPassword(email, 'test', 'example', 'example'),
      ];
      for (final result in results) {
        expect(
          result.fold((failure) => failure, (_) => null),
          isA<ServerFailure>(),
        );
      }
    }
  });
}
