import 'package:flutter/foundation.dart';
import '../core/storage/secure_storage.dart'; // Pastikan path ini benar
import '../models/user.dart';
import '../services/auth_service.dart';

enum AuthStatus { unknown, unauthenticated, authenticated }

class AuthProvider extends ChangeNotifier {
  AuthStatus _status = AuthStatus.unknown;
  User? _user;
  bool _isLoading = false;
  String? _errorMessage;

  AuthStatus get status => _status;
  User? get user => _user;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isLoggedIn => _status == AuthStatus.authenticated;

  // 1. METHOD INIT (Mencegah error 'init isn't defined')
  Future<void> init() async {
    final stored = await AuthService.instance.getStoredUser();
    final role = stored['role'];
    final id = int.tryParse(stored['id'] ?? '');

    if (role != null && role.isNotEmpty && id != null) {
      _user = User(
        id: id,
        username: stored['username'] ?? '',
        fullName: stored['full_name'] ?? '',
        email: stored['email'] ?? '',
        role: role,
        isActive: true,
      );
      _status = AuthStatus.authenticated;
    } else {
      _status = AuthStatus.unauthenticated;
    }
    notifyListeners();
  }

  Future<bool> login({
    required String username,
    required String password,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    // 🚧 MOCK LOGIN (HAPUS JIKA BACKEND SUDAH SIAP)
    if (username.toLowerCase() == 'takmir' || username.toLowerCase() == 'marbot') {
      await Future.delayed(const Duration(seconds: 1));
      final isTakmir = username.toLowerCase() == 'takmir';

      _user = User(
        id: isTakmir ? 1 : 2,
        username: username,
        fullName: isTakmir ? 'Ustadz Fadhil' : 'Pak Ahmad',
        email: '$username@alikhlas.org',
        role: username.toUpperCase(),
        isActive: true,
      );

      await SecureStorage.instance.saveTokens(access: 'mock_access', refresh: 'mock_refresh');
      await SecureStorage.instance.saveUser(
        id: _user!.id,
        username: _user!.username,
        fullName: _user!.fullName,
        email: _user!.email,
        role: _user!.role,
      );

      _status = AuthStatus.authenticated;
      _isLoading = false;
      notifyListeners();
      return true;
    }

    // Jika username bukan 'takmir' atau 'marbot', coba hit API asli
    try {
      final res = await AuthService.instance.login(
        username: username,
        password: password,
      );
      _user = res.user;
      _status = AuthStatus.authenticated;
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      _status = AuthStatus.unauthenticated;
      notifyListeners();
      return false;
    }
  }

  Future<void> logout() async {
    _isLoading = true;
    notifyListeners();
    try {
      await AuthService.instance.logout();
    } finally {
      _user = null;
      _status = AuthStatus.unauthenticated;
      _isLoading = false;
      _errorMessage = null;
      notifyListeners();
    }
  }

  // 2. METHOD FORCE LOGOUT (Mencegah error 'forceLogout isn't defined')
  void forceLogout() async {
    await SecureStorage.instance.clearAll();
    _user = null;
    _status = AuthStatus.unauthenticated;
    notifyListeners();
  }
}