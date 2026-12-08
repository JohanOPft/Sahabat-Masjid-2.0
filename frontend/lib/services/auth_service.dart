import 'package:dio/dio.dart';

import '../core/constants/api_constants.dart';
import '../core/network/api_exception.dart';
import '../core/network/dio_client.dart';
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
        data: {
          'username': username,
          'password': password,
        },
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
        await _dio.post(
          ApiConstants.blacklistPath,
          data: {'refresh': refresh},
        );
      }
    } catch (_) {
      // Tetap lanjut hapus token lokal meski request gagal
    } finally {
      await SecureStorage.instance.clearAll();
    }
  }

  ApiException _mapDioError(DioException e) {
    if (e.response != null && e.response?.data is Map<String, dynamic>) {
      final data = e.response!.data as Map<String, dynamic>;
      final detail =
          data['detail'] ?? data['message'] ?? 'Gagal melakukan otentikasi';
      return ApiException(
        message: detail.toString(),
        statusCode: e.response?.statusCode,
      );
    }
    return  ApiException(
      message: 'Gagal terhubung ke server. Periksa koneksi internet Anda.',
    );
  }
}
