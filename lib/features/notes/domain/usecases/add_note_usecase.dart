import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../repositories/note_repository.dart';

/// Use case để thêm note mới
/// Tuân thủ Single Responsibility Principle (SOLID)
class AddNoteUseCase implements UseCase<int, AddNoteParams> {
  final NoteRepository repository;

  AddNoteUseCase(this.repository);

  @override
  Future<Either<Failure, int>> call(AddNoteParams params) async {
    // Validation logic có thể thêm ở đây
    if (params.title.trim().isEmpty) {
      return const Left(DatabaseFailure('Title cannot be empty'));
    }

    return await repository.addNote(
      title: params.title,
      content: params.content,
    );
  }
}

class AddNoteParams {
  final String title;
  final String content;

  const AddNoteParams({required this.title, required this.content});
}
