import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../constants/api_constants.dart';
import 'auth_interceptor.dart';

/// Singleton Dio client
class DioClient {
  DioClient._();
  static final DioClient instance = DioClient._();

  late final Dio dio;
  bool _initialized = false;

  /// Callback global navigator — di-set dari main.dart
  /// Dipakai oleh AuthInterceptor untuk force-logout redirect.
  static void Function()? onForceLogout;

  Dio get client {
    if (!_initialized) {
      _init();
    }
    return dio;
  }

  void _init() {
    dio = Dio(
      BaseOptions(
        baseUrl: ApiConstants.baseUrl,
        connectTimeout: ApiConstants.connectTimeout,
        receiveTimeout: ApiConstants.receiveTimeout,
        headers: {'Accept': 'application/json'},
      ),
    );

    if (kDebugMode) {
      dio.interceptors.add(
        LogInterceptor(requestBody: true, responseBody: true),
      );
    }

    dio.interceptors.add(AuthInterceptor(dio: dio));
    _initialized = true;
  }
}