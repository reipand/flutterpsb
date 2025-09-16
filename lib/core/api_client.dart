import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'config.dart';

class ApiClient {
  static final ApiClient _i = ApiClient._();
  factory ApiClient() => _i;
  ApiClient._();

  final Dio dio = Dio(BaseOptions(
    baseUrl: AppConfig.baseUrl,
    connectTimeout: const Duration(seconds: 15),
    receiveTimeout: const Duration(seconds: 20),
    headers: {'Accept': 'application/json'},
  ));

  Future<void> attachAuth() async {
    final sp = await SharedPreferences.getInstance();
    final token = sp.getString('token');
    dio.interceptors.clear();
    dio.interceptors.add(InterceptorsWrapper(
      onRequest: (o, h) {
        if (token != null && token.isNotEmpty) {
          o.headers['Authorization'] = 'Bearer $token';
        }
        return h.next(o);
      },
    ));
  }

  Future<void> saveToken(String? token) async {
    final sp = await SharedPreferences.getInstance();
    if (token == null || token.isEmpty) {
      await sp.remove('token');
    } else {
      await sp.setString('token', token);
    }
    await attachAuth();
  }

  Future<String?> get token async {
    final sp = await SharedPreferences.getInstance();
    return sp.getString('token');
  }

  Future<void> logout() async => saveToken(null);
}
