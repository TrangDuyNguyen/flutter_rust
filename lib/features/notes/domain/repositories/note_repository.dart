import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/note_entity.dart';

/// Repository interface (Abstract) - Domain layer
/// Tuân thủ Dependency Inversion Principle (SOLID)
/// Data layer sẽ implement interface này
abstract class NoteRepository {
  /// Khởi tạo database
  Future<Either<Failure, bool>> initializeDatabase();

  /// Lấy tất cả notes
  Future<Either<Failure, List<NoteEntity>>> getAllNotes();

  /// Thêm note mới
  Future<Either<Failure, int>> addNote({
    required String title,
    required String content,
  });

  /// Xóa note theo id
  Future<Either<Failure, bool>> deleteNote(int id);

  /// Cập nhật note
  Future<Either<Failure, bool>> updateNote({
    required int id,
    required String title,
    required String content,
  });
}
