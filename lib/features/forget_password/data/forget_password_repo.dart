import '../../../core/error/exceptions.dart';
import 'package:dartz/dartz.dart';

import '../../../core/api/base_api_consumer.dart';
import '../../../core/api/end_points.dart';
import '../../../core/error/failures.dart';
import 'model/forget_password_model.dart';

class ForgetPasswordRepo {
  final BaseApiConsumer dio;

  ForgetPasswordRepo(this.dio);

  Future<Either<Failure, ForgetPasswordResponse>> sendCode(String email) =>
      _submit(EndPoints.forgotPassword, SendCodeRequest(email: email).toJson());

  Future<Either<Failure, ForgetPasswordResponse>> verifyCode(
    String email,
    String code,
  ) => _submit(
    EndPoints.verifyRecoveryCode,
    VerifyCodeRequest(email: email, code: code).toJson(),
  );

  Future<Either<Failure, ForgetPasswordResponse>> resetPassword(
    String email,
    String code,
    String newPassword,
    String confirmPassword,
  ) => _submit(
    EndPoints.resetPassword,
    ResetPasswordRequest(
      email: email,
      code: code,
      newPassword: newPassword,
      confirmPassword: confirmPassword,
    ).toJson(),
  );

  Future<Either<Failure, ForgetPasswordResponse>> _submit(
    EndPoints endpoint,
    Map<String, dynamic> body,
  ) async {
    try {
      final result = await dio.post(endpoint.url, body: body);
      if (result is! Map<String, dynamic> || result['success'] != true) {
        return Left(ServerFailure());
      }
      return Right(ForgetPasswordResponse.fromJson(result));
    } on ServerException {
      return Left(ServerFailure());
    } on FormatException {
      return Left(ServerFailure());
    }
  }
}
