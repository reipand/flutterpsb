import 'package:apk_psb/core/api_client.dart';
import 'package:dio/dio.dart';

class ApplicationService {
  final _api = ApiClient();

  /// Create new student application (🔑 siswa harus login)
  Future<bool> submit(Map<String, dynamic> payload) async {
    try {
      // pastikan token sudah otomatis terpasang via ApiClient.attachAuth()
      final res = await _api.dio.post('/applications', data: payload);
      return res.statusCode == 201;
    } on DioException catch (e) {
      print('Submit error: ${e.response?.data}');
      rethrow;
    }
  }

  /// Ambil Leaderboard (Top 10)
  Future<List<Map<String, dynamic>>> leaderboard() async {
    final res = await _api.dio.get('/leaderboard');
    if (res.data is List) {
      return List<Map<String, dynamic>>.from(res.data);
    }
    return [];
  }

  Future<bool> hasApplication() async {
    try {
      final res = await _api.dio.get('/my-pengumuman');
      // kalau sukses berarti sudah ada data aplikasi
      return res.statusCode == 200;
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        // kalau backend balikin 404 = belum ada pendaftaran
        return false;
      }
      rethrow;
    }
  }

  /// Get list of applications (admin only)
  Future<List<dynamic>> list({String? search}) async {
    final res = await _api.dio.get(
      '/applications',
      queryParameters: {
        if (search != null && search.isNotEmpty) 'search': search,
      },
    );

    if (res.data is Map && res.data['data'] is List) {
      return res.data['data'] as List<dynamic>;
    }
    if (res.data is List) {
      return res.data as List<dynamic>;
    }
    return [];
  }

  /// Get detail by ID (admin only)
  Future<Map<String, dynamic>?> detail(int id) async {
    try {
      final res = await _api.dio.get('/applications/$id');
      if (res.data is Map) {
        return res.data as Map<String, dynamic>;
      }
      return null;
    } on DioException catch (e) {
      print('Detail error: ${e.response?.data}');
      rethrow;
    }
  }

  /// Delete application by ID (admin only)
  Future<bool> delete(int id) async {
    try {
      final res = await _api.dio.delete('/applications/$id');
      return res.statusCode == 200;
    } on DioException catch (e) {
      print('Delete error: ${e.response?.data}');
      rethrow;
    }
  }

  /// 🔥 Get pengumuman untuk siswa login
  Future<Map<String, dynamic>?> myPengumuman() async {
    try {
      final res = await _api.dio.get('/my-pengumuman');
      if (res.statusCode == 200 && res.data is Map) {
        return res.data as Map<String, dynamic>;
      }
      return null;
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        return null; // belum daftar
      }
      rethrow;
    }
  }
}
