import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/note_entity.dart';
import '../repositories/note_repository.dart';

/// Use case để lấy tất cả notes
/// Tuân thủ Single Responsibility Principle (SOLID)
class GetAllNotesUseCase implements UseCase<List<NoteEntity>, NoParams> {
  final NoteRepository repository;

  GetAllNotesUseCase(this.repository);

  @override
  Future<Either<Failure, List<NoteEntity>>> call(NoParams params) async {
    return await repository.getAllNotes();
  }
}
