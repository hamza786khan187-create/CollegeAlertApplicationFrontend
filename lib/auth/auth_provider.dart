import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_model.dart';
import '../../services/api_service.dart';

/// Simple auth/session provider.
///
/// NOTE: The backend does not (yet) expose a dedicated /api/auth/login
/// endpoint, so this performs a lightweight client-side check against
/// GET /api/users matching email + password. For a production app you
/// should add a proper login endpoint on the backend that verifies a
/// hashed password and returns a token.
class AuthProvider extends ChangeNotifier {
  UserModel? _currentUser;
  bool _isLoading = false;

  UserModel? get currentUser => _currentUser;
  bool get isLoggedIn => _currentUser != null;
  bool get isLoading => _isLoading;

  static const _prefsKey = 'logged_in_user';

  Future<void> loadSession() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_prefsKey);
    if (raw != null) {
      try {
        _currentUser = UserModel.fromJson(jsonDecode(raw));
        notifyListeners();
      } catch (_) {
        await prefs.remove(_prefsKey);
      }
    }
  }

  Future<String?> login(String email, String password) async {
    _isLoading = true;
    notifyListeners();
    try {
      final users = await ApiService.getUsers();
      final match = users.where(
        (u) => u.email.toLowerCase() == email.toLowerCase() && u.password == password,
      );
      if (match.isEmpty) {
        return 'Invalid email or password';
      }
      _currentUser = match.first;
      await _persistSession(_currentUser!);
      return null; // success
    } on ApiException catch (e) {
      return e.message;
    } catch (e) {
      return 'Something went wrong. Please try again.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<String?> register({
    required String name,
    required String email,
    required String password,
    String? studentId,
    String? department,
    String? phone,
  }) async {
    _isLoading = true;
    notifyListeners();
    try {
      final newUser = UserModel(
        userId: 0,
        name: name,
        email: email,
        password: password,
        studentId: studentId,
        department: department,
        phone: phone,
      );
      final created = await ApiService.createUser(newUser);
      _currentUser = created;
      await _persistSession(created);
      return null;
    } on ApiException catch (e) {
      return e.message;
    } catch (e) {
      return 'Something went wrong. Please try again.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> updateProfile(UserModel updated) async {
    _currentUser = updated;
    await _persistSession(updated);
    notifyListeners();
  }

  Future<void> _persistSession(UserModel user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefsKey, jsonEncode(user.toJson()));
  }

  Future<void> logout() async {
    _currentUser = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_prefsKey);
    notifyListeners();
  }
}