import 'package:dio/dio.dart';
import 'package:eba_client/core/api/base_api_consumer.dart';
import 'package:eba_client/core/api/end_points.dart';
import 'package:eba_client/features/forget_password/data/forget_password_repo.dart';
import 'package:flutter_test/flutter_test.dart';

class _RecoveryClient extends Fake implements BaseApiConsumer {
  final paths = <String>[];

  @override
  Future<dynamic> post(
    String path, {
    bool formDataIsEnabled = false,
    Map<String, dynamic>? body,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    paths.add(path);
    return {'success': true};
  }
}

void main() {
  test(
    'email recovery requires a configured base URL and uses its own paths',
    () async {
      final client = _RecoveryClient();
      final repo = ForgetPasswordRepo(client);
      const email = 'tester@example.org';
      final results = [
        await repo.sendCode(email),
        await repo.verifyCode(email, 'test'),
        await repo.resetPassword(email, 'test', 'example', 'example'),
      ];
      for (final result in results) {
        expect(result.isRight(), EndPoints.configured);
      }
      expect(client.paths, [
        if (EndPoints.configured) ...[
          '${EndPoints.baseUrl}auth/forgot-password',
          '${EndPoints.baseUrl}auth/verify-code',
          '${EndPoints.baseUrl}auth/reset-password',
        ],
      ]);
    },
  );
}
