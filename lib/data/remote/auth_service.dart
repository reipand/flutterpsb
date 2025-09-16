import 'package:dio/dio.dart';
import 'package:apk_psb/core/api_client.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  final _api = ApiClient();

  /// Register user baru
  Future<void> register({
    required String name,
    required String email,
    required String password,
  }) async {
    await _api.dio.post('/register', data: {
      'name': name,
      'email': email,
      'password': password,
    });
  }

  /// Login → simpan token + user
  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    final res = await _api.dio.post('/login', data: {
      'email': email,
      'password': password,
    });

    final token = res.data['token'] as String;
    final user = res.data['user'] as Map<String, dynamic>;

    // simpan token
    await _api.saveToken(token);

    // simpan user ke SharedPreferences
    final sp = await SharedPreferences.getInstance();
    await sp.setString('user_name', user['name'] ?? '');
    await sp.setString('user_email', user['email'] ?? '');

    return user;
  }

  /// Logout → hapus token + user
  Future<void> logout() async {
    try {
      await _api.dio.post('/logout');
    } catch (_) {}
    await _api.logout();

    final sp = await SharedPreferences.getInstance();
    await sp.remove('user_name');
    await sp.remove('user_email');
  }

  /// Ambil user yang tersimpan
  Future<Map<String, String?>> getUser() async {
    final sp = await SharedPreferences.getInstance();
    return {
      'name': sp.getString('user_name'),
      'email': sp.getString('user_email'),
    };
  }
}
