import 'package:flutter/material.dart';

import '../core/storage/secure_storage.dart';
import '../models/user.dart';
import '../services/auth_service.dart';

class AuthProvider extends ChangeNotifier {
  User? _user;
  bool _isLoading = false;
  String? _errorMessage;

  User? get user => _user;
  bool get isLoading => _isLoading;
  bool get isLoggedIn => _user != null;
  String? get errorMessage => _errorMessage;

  AuthProvider() {
    checkAuthStatus();
  }

  Future<void> checkAuthStatus() async {
    try {
      final stored = await SecureStorage.instance.getUser();
      if (stored['id'] != null && stored['id']!.isNotEmpty) {
        _user = User(
          id: int.tryParse(stored['id'] ?? '0') ?? 0,
          username: stored['username'] ?? '',
          email: stored['email'] ?? '',
          fullName: stored['full_name'] ?? '',
          role: stored['role'] ?? 'MARBOT',
          isActive: true,
        );
      }
    } catch (_) {
      _user = null;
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

    try {
      final res = await AuthService.instance.login(
        username: username,
        password: password,
      );
      _user = res.user;
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> logout() async {
    await AuthService.instance.logout();
    _user = null;
    notifyListeners();
  }
}
