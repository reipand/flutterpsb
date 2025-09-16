import 'package:apk_psb/models/user.dart';

class AuthRepo {
  static final AuthRepo _instance = AuthRepo._internal();
  factory AuthRepo() => _instance;
  AuthRepo._internal();

  final List<User> _users = [];
  User? _current;

  bool register(String username, String password) {
    if (_users.any((u) => u.username == username)) return false;
    _users.add(User(username: username, password: password));
    return true;
  }

  bool login(String username, String password) {
    final user = _users.firstWhere(
      (u) => u.username == username && u.password == password,
      orElse: () => User(username: '', password: ''),
    );
    if (user.username.isNotEmpty) {
      _current = user;
      return true;
    }
    return false;
  }

  User? currentUser() => _current;
  String? currentUsername() => _current?.username;

  void logout() => _current = null;

  /// Ganti password untuk user yang sedang login.
  /// Return:
  /// - 'ok' kalau sukses
  /// - 'wrong_old' kalau password lama salah
  /// - 'weak' kalau password baru terlalu pendek
  /// - 'not_logged_in' kalau tidak ada user login
  String updatePassword({
    required String oldPassword,
    required String newPassword,
  }) {
    if (_current == null) return 'not_logged_in';
    if (_current!.password != oldPassword) return 'wrong_old';
    if (newPassword.trim().length < 6) return 'weak';

    // update di current
    _current = User(username: _current!.username, password: newPassword.trim());

    // update di list user
    final idx =
        _users.indexWhere((u) => u.username == _current!.username);
    if (idx != -1) {
      _users[idx] = _current!;
    }

    return 'ok';
  }
}
