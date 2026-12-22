import 'package:dartz/dartz.dart';

import '../../../core/api/base_api_consumer.dart';
import '../../../core/api/end_points.dart';
import '../../../core/error/exceptions.dart';
import '../../../core/error/failures.dart';
import 'model/forget_password_model.dart';

class ForgetPasswordRepo {
  final BaseApiConsumer dio;

  ForgetPasswordRepo(this.dio);

  Future<Either<Failure, ForgetPasswordResponse>> sendCode(String email) async {
    final request = SendCodeRequest(email: email);

    try {
      final response = await dio.post(
        EndPoints.forgotPasswordUrl,
        body: request.toJson(),
      );
      if (response is! Map<String, dynamic> || response['success'] != true) {
        return Left(ServerFailure());
      }
      return Right(ForgetPasswordResponse.fromJson(response));
    } on ServerException {
      return Left(ServerFailure());
    } on FormatException {
      return Left(ServerFailure());
    }
  }

  Future<Either<Failure, ForgetPasswordResponse>> verifyCode(
    String email,
    String code,
  ) async {
    final request = VerifyCodeRequest(email: email, code: code);

    try {
      final response = await dio.post(
        EndPoints.verifyRecoveryCodeUrl,
        body: request.toJson(),
      );
      if (response is! Map<String, dynamic> || response['success'] != true) {
        return Left(ServerFailure());
      }
      return Right(ForgetPasswordResponse.fromJson(response));
    } on ServerException {
      return Left(ServerFailure());
    } on FormatException {
      return Left(ServerFailure());
    }
  }

  Future<Either<Failure, ForgetPasswordResponse>> resetPassword(
    String email,
    String code,
    String newPassword,
    String confirmPassword,
  ) async {
    final request = ResetPasswordRequest(
      email: email,
      code: code,
      newPassword: newPassword,
      confirmPassword: confirmPassword,
    );

    try {
      final response = await dio.post(
        EndPoints.resetPasswordUrl,
        body: request.toJson(),
      );
      if (response is! Map<String, dynamic> || response['success'] != true) {
        return Left(ServerFailure());
      }
      return Right(ForgetPasswordResponse.fromJson(response));
    } on ServerException {
      return Left(ServerFailure());
    } on FormatException {
      return Left(ServerFailure());
    }
  }
}
