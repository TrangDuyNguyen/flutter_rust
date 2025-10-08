import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/note_entity.dart';
import '../../domain/repositories/note_repository.dart';
import '../datasources/note_rust_datasource.dart';

/// Repository Implementation - Data layer
/// Tuân thủ Dependency Inversion: phụ thuộc vào abstractions (interfaces)
/// Tuân thủ Single Responsibility: chỉ lo chuyển đổi data và xử lý errors
class NoteRepositoryImpl implements NoteRepository {
  final NoteDataSource dataSource;

  NoteRepositoryImpl(this.dataSource);

  @override
  Future<Either<Failure, bool>> initializeDatabase() async {
    try {
      final result = await dataSource.initializeDatabase();
      return Right(result);
    } catch (e) {
      return Left(InitializationFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<NoteEntity>>> getAllNotes() async {
    try {
      final notes = await dataSource.getAllNotes();
      // Convert models to entities
      return Right(notes.map((model) => model.toEntity()).toList());
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, int>> addNote({
    required String title,
    required String content,
  }) async {
    try {
      final id = await dataSource.addNote(title: title, content: content);
      return Right(id);
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, bool>> deleteNote(int id) async {
    try {
      final result = await dataSource.deleteNote(id);
      return Right(result);
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, bool>> updateNote({
    required int id,
    required String title,
    required String content,
  }) async {
    // TODO: Implement trong Rust nếu cần
    return const Left(DatabaseFailure('Update not implemented yet'));
  }
}
