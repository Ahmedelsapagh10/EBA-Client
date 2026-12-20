import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:eba_client/core/api/status_code.dart';
import 'package:eba_client/core/error/exceptions.dart';
import 'package:eba_client/core/preferences/preferences.dart';
import 'package:eba_client/core/api/app_interceptors.dart';
import 'package:eba_client/core/api/base_api_consumer.dart';
import 'package:eba_client/core/api/end_points.dart';
import 'package:eba_client/injector.dart' as injector;

class DioConsumer implements BaseApiConsumer {
  final Dio client;

  DioConsumer({required this.client}) {
    _configureClient();
    _addInterceptors();
  }

  void _configureClient() {
    client.options
      ..baseUrl = EndPoints.baseUrl
      ..responseType = ResponseType.plain
      ..followRedirects = false
      ..receiveTimeout = const Duration(minutes: 1)
      ..connectTimeout = const Duration(minutes: 1)
      ..sendTimeout = const Duration(minutes: 1)
      ..validateStatus = (status) =>
          status != null && status >= 200 && status < 300;
  }

  void _addInterceptors() {
    client.interceptors.add(injector.serviceLocator<AppInterceptors>());
  }

  @override
  Future<dynamic> get(
    String path, {
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    return _makeRequest(
      () async => client.get(
        path,
        queryParameters: queryParameters,
        options: options ?? await _getOptions(),
      ),
    );
  }

  @override
  Future<dynamic> post(
    String path, {
    Map<String, dynamic>? body,
    bool formDataIsEnabled = false,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    return _makeRequest(
      () async => client.post(
        path,
        data: formDataIsEnabled ? FormData.fromMap(body!) : body,
        queryParameters: queryParameters,
        options: options ?? await _getOptions(),
      ),
    );
  }

  @override
  Future<dynamic> put(
    String path, {
    bool formDataIsEnabled = false,
    Map<String, dynamic>? body,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    return _makeRequest(
      () async => client.put(
        path,
        data: formDataIsEnabled ? FormData.fromMap(body!) : body,
        queryParameters: queryParameters,
        options: options ?? await _getOptions(),
      ),
    );
  }

  @override
  Future<dynamic> delete(
    String path, {
    bool formDataIsEnabled = false,
    Map<String, dynamic>? body,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    return _makeRequest(
      () async => client.delete(
        path,
        data: formDataIsEnabled ? FormData.fromMap(body!) : body,
        queryParameters: queryParameters,
        options: options ?? await _getOptions(),
      ),
    );
  }

  Future<Options> _getOptions() async {
    final token = await _getToken();
    final lang = await Preferences.instance.getSavedLang();
    return Options(
      headers: {
        'Authorization': ?token,
        'Connection': 'keep-alive',
        'Accept': '*/*',
        'Accept-Language': lang,
      },
    );
  }

  Future<String?> _getToken() async {
    final userModel = await Preferences.instance.getUserModel();

    if (userModel.data != null) {
      return userModel.data?.accessToken;
    } else {
      return null;
    }
  }

  Future<dynamic> _makeRequest(Future<Response> Function() request) async {
    try {
      final response = await request();
      return _handleResponseAsJson(response);
    } on DioException catch (error) {
      _handleDioException(error);
    }
  }

  dynamic _handleResponseAsJson(Response<dynamic> response) {
    if (response.data != null) {
      return response.data is String
          ? jsonDecode(response.data as String)
          : response.data;
    } else {
      throw const FetchDataException();
    }
  }

  Never _handleDioException(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        throw const FetchDataException();
      case DioExceptionType.badResponse:
        switch (error.response?.statusCode) {
          case StatusCode.badRequest:
            throw const BadRequestException();
          case StatusCode.unautherized:
            throw const UnauthorizedException();
          case StatusCode.forbidden:
          case StatusCode.notFound:
            throw const NotFoundException();
          case StatusCode.conflict:
            throw const ConflictException();
          case StatusCode.internalServerError:
            throw const InternalServerErrorException();
          default:
            throw const FetchDataException();
        }
      case DioExceptionType.cancel:
        throw const FetchDataException();
      case DioExceptionType.unknown:
      default:
        throw const NoInternetConnectionException();
    }
  }
}
