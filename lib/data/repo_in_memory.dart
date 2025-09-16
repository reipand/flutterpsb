import 'package:apk_psb/models/student_application.dart';

/// Penyimpanan sementara di memori (singleton)
class RepoInMemory {
  static final RepoInMemory _instance = RepoInMemory._internal();
  factory RepoInMemory() => _instance;
  RepoInMemory._internal();

  final List<StudentApplication> _items = [];

  List<StudentApplication> all() => List.unmodifiable(_items);
  void add(StudentApplication item) => _items.add(item);
  void clear() => _items.clear();
}
