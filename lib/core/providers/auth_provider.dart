import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import '../constants/api_constants.dart';
import '../models/user_model.dart';

class AuthProvider extends ChangeNotifier {
  UserModel? _user;
  String? _token;
  bool _loading = true;

  UserModel? get user => _user;
  String? get token => _token;
  bool get loading => _loading;
  bool get isLoggedIn => _user != null && _token != null;

  AuthProvider() {
    _loadFromStorage();
  }

  Future<void> _loadFromStorage() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final userJson = prefs.getString('medsecure_user');
      final savedToken = prefs.getString('medsecure_token');
      if (userJson != null && savedToken != null) {
        _user = UserModel.fromJson(jsonDecode(userJson));
        _token = savedToken;
      }
    } catch (_) {}
    _loading = false;
    notifyListeners();
  }

  Future<Map<String, dynamic>> login(String email, String password) async {
    try {
      final res = await http.post(
        Uri.parse(ApiConstants.login),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': email, 'password': password}),
      );
      final data = jsonDecode(res.body);
      if (!res.statusCode.toString().startsWith('2')) {
        return {'success': false, 'error': data['message'] ?? 'Login failed'};
      }
      await _saveSession(data);
      return {'success': true};
    } catch (e) {
      return {'success': false, 'error': 'Network error. Check your connection.'};
    }
  }

  Future<Map<String, dynamic>> register(
      String name, String email, String phone, String password) async {
    try {
      final res = await http.post(
        Uri.parse(ApiConstants.register),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'name': name,
          'email': email,
          'phone': phone,
          'password': password,
        }),
      );
      final data = jsonDecode(res.body);
      if (!res.statusCode.toString().startsWith('2')) {
        return {
          'success': false,
          'error': data['message'] ?? 'Registration failed'
        };
      }
      await _saveSession(data);
      return {'success': true};
    } catch (e) {
      return {'success': false, 'error': 'Network error. Check your connection.'};
    }
  }

  Future<void> _saveSession(Map<String, dynamic> data) async {
    final prefs = await SharedPreferences.getInstance();
    _user = UserModel.fromJson(data);
    _token = data['token'];
    await prefs.setString('medsecure_user', jsonEncode(_user!.toJson()));
    await prefs.setString('medsecure_token', _token!);
    notifyListeners();
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('medsecure_user');
    await prefs.remove('medsecure_token');
    _user = null;
    _token = null;
    notifyListeners();
  }

  void updateUser(UserModel updatedUser) {
    _user = updatedUser;
    notifyListeners();
  }

  Map<String, String> get authHeaders => {
        'Authorization': 'Bearer $_token',
        'Content-Type': 'application/json',
      };
}

// Simple InheritedWidget scope to pass AuthProvider down the tree
class AuthProviderScope extends InheritedNotifier<AuthProvider> {
  const AuthProviderScope({
    super.key,
    required AuthProvider authProvider,
    required super.child,
  }) : super(notifier: authProvider);

  static AuthProvider of(BuildContext context) {
    final scope =
        context.dependOnInheritedWidgetOfExactType<AuthProviderScope>();
    assert(scope != null, 'AuthProviderScope not found in widget tree');
    return scope!.notifier!;
  }
}
