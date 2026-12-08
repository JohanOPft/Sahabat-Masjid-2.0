import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../constants/api_constants.dart';

class ApiClient {
  late final Dio dio;
  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  ApiClient() {
    dio = Dio(
      BaseOptions(
        baseUrl: ApiConstants.baseUrl,
        connectTimeout: const Duration(seconds: 10), // Timeout koneksi 10 detik
        receiveTimeout: const Duration(seconds: 10),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ),
    );

    // Menambahkan Interceptor untuk Penanganan JWT Token Otomatis
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          // Ambil token JWT dari Secure Storage HP
          String? accessToken = await _storage.read(key: 'jwt_token');
          if (accessToken != null && accessToken.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $accessToken';
          }
          return handler.next(options);
        },
        onError: (DioException error, handler) async {
          // Tangani jika token kadaluarsa (Status Code 401 Unauthorized)
          if (error.response?.statusCode == 401) {
            // Token kadaluarsa: Hapus token tersimpan
            await _storage.delete(key: 'jwt_token');
            await _storage.delete(key: 'refresh_token');
          }
          return handler.next(error);
        },
      ),
    );
  }

  // Helper method untuk menyimpan token setelah login berhasil
  Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
  }) async {
    await _storage.write(key: 'jwt_token', value: accessToken);
    await _storage.write(key: 'refresh_token', value: refreshToken);
  }
}
