import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'dart:typed_data';

class ApiClient {
  ApiClient({String? baseUrl})
      : baseUrl = baseUrl ??
            const String.fromEnvironment(
              'API_BASE_URL',
              defaultValue: 'http://localhost:8000',
            ) {
    dio = Dio(
      BaseOptions(
        baseUrl: this.baseUrl,
        connectTimeout: const Duration(seconds: 8),
        receiveTimeout: const Duration(seconds: 8),
        headers: {'Content-Type': 'application/json'},
      ),
    );
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await storage.read(key: 'access_token');
          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          handler.next(options);
        },
        onError: (error, handler) async {
          final options = error.requestOptions;
          final status = error.response?.statusCode;
          final authPath = options.path.contains('/api/v1/auth/');
          if (status != 401 || authPath || options.extra['retried'] == true) {
            handler.next(error);
            return;
          }

          final access = await _refreshAccessToken();
          if (access == null) {
            handler.next(error);
            return;
          }
          options.extra['retried'] = true;
          options.headers['Authorization'] = 'Bearer $access';
          try {
            handler.resolve(await dio.fetch(options));
          } on DioException catch (retryError) {
            handler.reject(retryError);
          }
        },
      ),
    );
  }

  final String baseUrl;
  final FlutterSecureStorage storage = const FlutterSecureStorage();
  late final Dio dio;
  Future<String?>? _refreshing;

  Future<String?> _refreshAccessToken() {
    return _refreshing ??= _requestRefresh().whenComplete(() {
      _refreshing = null;
    });
  }

  Future<String?> _requestRefresh() async {
    final refresh = await storage.read(key: 'refresh_token');
    if (refresh == null || refresh.isEmpty) return null;
    try {
      final response = await dio.post(
        '/api/v1/auth/token/refresh/',
        data: {'refresh': refresh},
      );
      final data = Map<String, dynamic>.from(response.data as Map);
      final access = data['access'] as String;
      await storage.write(key: 'access_token', value: access);
      final rotatedRefresh = data['refresh'] as String?;
      if (rotatedRefresh != null) {
        await storage.write(key: 'refresh_token', value: rotatedRefresh);
      }
      return access;
    } on DioException {
      await logout();
      return null;
    }
  }

  Future<Map<String, dynamic>> login(String username, String password) async {
    final response = await dio.post(
      '/api/v1/auth/token/',
      data: {'username': username, 'password': password},
    );
    final data = Map<String, dynamic>.from(response.data as Map);
    await storage.write(key: 'access_token', value: data['access'] as String);
    await storage.write(key: 'refresh_token', value: data['refresh'] as String);
    return data;
  }

  Future<bool> logout() async {
    final refresh = await storage.read(key: 'refresh_token');
    var revoked = refresh == null || refresh.isEmpty;
    try {
      if (refresh != null && refresh.isNotEmpty) {
        await dio.post('/api/v1/auth/logout/', data: {'refresh': refresh});
        revoked = true;
      }
    } on DioException {
      revoked = false;
    } finally {
      await storage.delete(key: 'access_token');
      await storage.delete(key: 'refresh_token');
    }
    return revoked;
  }

  Future<bool> hasAccessToken() async =>
      (await storage.read(key: 'access_token'))?.isNotEmpty ?? false;

  Future<Map<String, dynamic>> health() async {
    final response = await dio.get('/api/health/');
    return Map<String, dynamic>.from(response.data as Map);
  }

  Future<List<dynamic>> getList(String path) async {
    final response = await dio.get(path);
    final data = response.data;
    if (data is Map && data['results'] is List) {
      return List<dynamic>.from(data['results'] as List);
    }
    if (data is List) return data;
    return [];
  }

  Future<Map<String, dynamic>> create(
      String path, Map<String, dynamic> data) async {
    final response = await dio.post(path, data: data);
    return Map<String, dynamic>.from(response.data as Map);
  }

  Future<Map<String, dynamic>> upload(
    String path,
    Map<String, dynamic> data,
    Uint8List bytes,
    String filename, {
    String fileField = 'proof',
    String method = 'POST',
  }) async {
    final fields = <String, dynamic>{...data};
    fields[fileField] = MultipartFile.fromBytes(bytes, filename: filename);
    final response = await dio.request(
      path,
      data: FormData.fromMap(fields),
      options: Options(
        method: method,
        contentType: Headers.multipartFormDataContentType,
      ),
    );
    return Map<String, dynamic>.from(response.data as Map);
  }

  Future<Map<String, dynamic>> getObject(String path) async {
    final response = await dio.get(path);
    return Map<String, dynamic>.from(response.data as Map);
  }

  Future<Map<String, dynamic>> currentUser() => getObject('/api/v1/auth/me/');

  Future<Map<String, dynamic>> postAction(
    String path,
    Map<String, dynamic> data,
  ) async {
    final response = await dio.post(path, data: data);
    return Map<String, dynamic>.from(response.data as Map);
  }
}
