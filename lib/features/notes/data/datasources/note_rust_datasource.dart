import 'package:path_provider/path_provider.dart';
import '../../../../bridge_generated.dart/api.dart' as rust_api;
import '../models/note_model.dart';

/// Interface cho data source - tuân thủ Dependency Inversion (SOLID)
abstract class NoteDataSource {
  Future<bool> initializeDatabase();
  Future<List<NoteModel>> getAllNotes();
  Future<int> addNote({required String title, required String content});
  Future<bool> deleteNote(int id);
}

/// Implementation sử dụng Rust backend
/// Tuân thủ Single Responsibility: chỉ lo giao tiếp với Rust
class NoteRustDataSource implements NoteDataSource {
  String? _dbPath;

  /// Lấy database path
  Future<String> _getDatabasePath() async {
    if (_dbPath != null) return _dbPath!;

    final directory = await getApplicationDocumentsDirectory();
    _dbPath = '${directory.path}/notes.db';
    return _dbPath!;
  }

  @override
  Future<bool> initializeDatabase() async {
    try {
      final path = await _getDatabasePath();
      final result = await rust_api.initDb(path: path);
      return result;
    } catch (e) {
      throw Exception('Failed to initialize database: $e');
    }
  }

  @override
  Future<List<NoteModel>> getAllNotes() async {
    try {
      final path = await _getDatabasePath();
      final rustNotes = await rust_api.getAllNotes(path: path);

      // Chuyển đổi từ Rust Note sang NoteModel
      return rustNotes.map((note) => NoteModel.fromRust(note)).toList();
    } catch (e) {
      throw Exception('Failed to get notes: $e');
    }
  }

  @override
  Future<int> addNote({required String title, required String content}) async {
    try {
      final path = await _getDatabasePath();
      final id = await rust_api.insertNote(
        path: path,
        title: title,
        content: content,
      );
      return id;
    } catch (e) {
      throw Exception('Failed to add note: $e');
    }
  }

  @override
  Future<bool> deleteNote(int id) async {
    try {
      final path = await _getDatabasePath();
      final result = await rust_api.deleteNote(path: path, id: id);
      return result;
    } catch (e) {
      throw Exception('Failed to delete note: $e');
    }
  }
}
