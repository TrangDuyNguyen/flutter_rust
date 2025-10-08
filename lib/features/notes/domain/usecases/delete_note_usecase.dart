import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../repositories/note_repository.dart';

/// Use case để xóa note
/// Tuân thủ Single Responsibility Principle (SOLID)
class DeleteNoteUseCase implements UseCase<bool, int> {
  final NoteRepository repository;

  DeleteNoteUseCase(this.repository);

  @override
  Future<Either<Failure, bool>> call(int id) async {
    return await repository.deleteNote(id);
  }
}
