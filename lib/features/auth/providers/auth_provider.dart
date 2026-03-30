import 'package:flutter/material.dart';

import '../../../core/models/user_model.dart';
import '../../../core/services/auth_service.dart';

class AuthProvider extends ChangeNotifier {
  final AuthService _authService = AuthService();

  UserModel? _user;
  bool _isLoading = false;
  String? _error;

  UserModel? get user => _user;
  bool get isLoading => _isLoading;
  String? get error => _error;

  // ================= SIGN UP =================
  Future<bool> signUp({
    required String name,
    required String email,
    required String password,
    required String role,
  }) async {
    _setLoading(true);
    _error = null;

    try {
      final result = await _authService.signUp(
        name: name,
        email: email,
        password: password,
        role: role,
      );

      _user = result;
      return true;
    } catch (e) {
      _error = e.toString();
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // ================= LOGIN =================
  Future<bool> login({required String email, required String password}) async {
    _setLoading(true);
    _error = null;

    try {
      final result = await _authService.login(email: email, password: password);

      _user = result;

      return true;
    } catch (e) {
      _error = e.toString();
      return false;
    } finally {
      _setLoading(false); // 🔥 MUST ALWAYS RUN
    }
  }

  // ================= LOGOUT =================
  Future<void> logout() async {
    await _authService.logout();
    _user = null;
    notifyListeners();
  }

  // ================= SET USER =================
  void setUser(UserModel user) {
    _user = user;
    notifyListeners();
  }

  // ================= INTERNAL =================
  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }
}
