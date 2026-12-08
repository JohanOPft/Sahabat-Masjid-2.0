import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../constants/api_constants.dart';
import '../storage/secure_storage.dart';
import 'dio_client.dart';

/// Interceptor:
/// 1. Inject Authorization header di setiap request
/// 2. Handle 401 → refresh token → retry request
/// 3. Kalau refresh gagal → force logout
class AuthInterceptor extends Interceptor {
  AuthInterceptor({required this.dio});
  final Dio dio;

  bool _isRefreshing = false;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    // Skip untuk endpoint auth
    final isAuthEndpoint = options.path.contains('/auth/token/');
    if (!isAuthEndpoint) {
      final access = await SecureStorage.instance.getAccessToken();
      if (access != null && access.isNotEmpty) {
        options.headers['Authorization'] = 'Bearer $access';
      }
    }
    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    if (err.response?.statusCode != 401) {
      return handler.next(err);
    }

    // Hindari loop refresh
    final path = err.requestOptions.path;
    if (path.contains(ApiConstants.refreshPath) ||
        path.contains(ApiConstants.loginPath)) {
      await _forceLogout();
      return handler.next(err);
    }

    if (_isRefreshing) {
      return handler.next(err);
    }

    _isRefreshing = true;
    try {
      final refresh = await SecureStorage.instance.getRefreshToken();
      if (refresh == null || refresh.isEmpty) {
        await _forceLogout();
        return handler.next(err);
      }

      // Panggil refresh dengan Dio baru (tanpa interceptor)
      final refreshDio = Dio(BaseOptions(baseUrl: ApiConstants.baseUrl));
      final res = await refreshDio.post(
        ApiConstants.refreshPath,
        data: {'refresh': refresh},
      );

      final newAccess = res.data['access'] as String?;
      if (newAccess == null) {
        await _forceLogout();
        return handler.next(err);
      }

      await SecureStorage.instance.saveAccessToken(newAccess);

      // Retry original request
      final opts = err.requestOptions;
      opts.headers['Authorization'] = 'Bearer $newAccess';
      final retryRes = await dio.fetch(opts);
      return handler.resolve(retryRes);
    } catch (e) {
      if (kDebugMode) debugPrint('[AuthInterceptor] refresh failed: $e');
      await _forceLogout();
      return handler.next(err);
    } finally {
      _isRefreshing = false;
    }
  }

  Future<void> _forceLogout() async {
    await SecureStorage.instance.clearAll();
    DioClient.onForceLogout?.call();
  }
}
