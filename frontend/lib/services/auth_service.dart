import 'package:dio/dio.dart';
import '../core/constants/api_constants.dart';
import '../core/network/dio_client.dart';
import '../core/network/api_exception.dart';
import '../core/storage/secure_storage.dart';
import '../models/auth_response.dart';

class AuthService {
  AuthService._();
  static final AuthService instance = AuthService._();

  Dio get _dio => DioClient.instance.client;

  Future<AuthResponse> login({
    required String username,
    required String password,
  }) async {
    try {
      final res = await _dio.post(
        ApiConstants.loginPath,
        data: {'username': username, 'password': password},
      );

      final parsed = AuthResponse.fromJson(res.data as Map<String, dynamic>);

      await SecureStorage.instance.saveTokens(
        access: parsed.access,
        refresh: parsed.refresh,
      );
      await SecureStorage.instance.saveUser(
        id: parsed.user.id,
        username: parsed.user.username,
        fullName: parsed.user.fullName,
        email: parsed.user.email,
        role: parsed.user.role,
      );

      return parsed;
    } on DioException catch (e) {
      throw _mapDioError(e);
    }
  }

  Future<void> logout() async {
    try {
      final refresh = await SecureStorage.instance.getRefreshToken();
      if (refresh != null && refresh.isNotEmpty) {
        await _dio.post(ApiConstants.blacklistPath, data: {'refresh': refresh});
      }
    } catch (_) {
      // ignore
    } finally {
      await SecureStorage.instance.clearAll();
    }
  }

  // ============================================================
  // TAMBAHKAN METHOD INI: Ambil user dari secure storage saat init
  // ============================================================
  Future<Map<String, String?>> getStoredUser() =>
      SecureStorage.instance.getUser();

  ApiException _mapDioError(DioException e) {
    final statusCode = e.response?.statusCode;
    final data = e.response?.data;

    if (data is Map<String, dynamic>) {
      final detail = data['detail'];
      if (detail is String) {
        return ApiException(
          message: ApiException.mapDrfMessage(detail),
          statusCode: statusCode,
        );
      }
      final fieldErrors = <String, dynamic>{};
      data.forEach((k, v) {
        if (v is List) {
          fieldErrors[k] = v.map((e) => e.toString()).toList();
        }
      });
      if (fieldErrors.isNotEmpty) {
        final first = fieldErrors.values.first;
        final msg = (first is List && first.isNotEmpty)
            ? ApiException.mapDrfMessage(first.first.toString())
            : 'Data tidak valid.';
        return ApiException(
          message: msg,
          statusCode: statusCode,
          fieldErrors: fieldErrors,
        );
      }
    }

    if (e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.receiveTimeout) {
      return ApiException(
        message: 'Koneksi timeout. Periksa jaringan Anda.',
        statusCode: statusCode,
      );
    }
    if (e.type == DioExceptionType.connectionError) {
      return ApiException(
        message: 'Tidak dapat terhubung ke server.',
        statusCode: statusCode,
      );
    }

    return ApiException(
      message: 'Terjadi kesalahan. Coba lagi.',
      statusCode: statusCode,
    );
  }
}