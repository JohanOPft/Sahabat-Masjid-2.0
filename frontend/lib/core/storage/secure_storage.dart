import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SecureStorage {
  SecureStorage._();
  static final SecureStorage instance = SecureStorage._();

  final FlutterSecureStorage _storage = const FlutterSecureStorage(
    aOptions: AndroidOptions(),
    webOptions: WebOptions(
      dbName: 'sahabat_masjid_db',
      publicKey: 'sahabat_masjid_key',
    ),
  );

  static const _keyAccess = 'jwt_access';
  static const _keyRefresh = 'jwt_refresh';
  static const _keyUserId = 'user_id';
  static const _keyUsername = 'username';
  static const _keyFullName = 'full_name';
  static const _keyEmail = 'email';
  static const _keyRole = 'role';

  Future<void> saveTokens({
    required String access,
    required String refresh,
  }) async {
    await _storage.write(key: _keyAccess, value: access);
    await _storage.write(key: _keyRefresh, value: refresh);
  }

  Future<String?> getAccessToken() => _storage.read(key: _keyAccess);
  Future<String?> getRefreshToken() => _storage.read(key: _keyRefresh);

  Future<void> saveAccessToken(String access) =>
      _storage.write(key: _keyAccess, value: access);

  Future<void> saveUser({
    required int id,
    required String username,
    required String fullName,
    required String email,
    required String role,
  }) async {
    await _storage.write(key: _keyUserId, value: id.toString());
    await _storage.write(key: _keyUsername, value: username);
    await _storage.write(key: _keyFullName, value: fullName);
    await _storage.write(key: _keyEmail, value: email);
    await _storage.write(key: _keyRole, value: role);
  }

  Future<Map<String, String?>> getUser() async {
    return {
      'id': await _storage.read(key: _keyUserId),
      'username': await _storage.read(key: _keyUsername),
      'full_name': await _storage.read(key: _keyFullName),
      'email': await _storage.read(key: _keyEmail),
      'role': await _storage.read(key: _keyRole),
    };
  }

  Future<void> clearAll() => _storage.deleteAll();
}
