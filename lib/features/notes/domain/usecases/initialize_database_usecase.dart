import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../repositories/note_repository.dart';

/// Use case để khởi tạo database
/// Tuân thủ Single Responsibility Principle (SOLID)
class InitializeDatabaseUseCase implements UseCase<bool, NoParams> {
  final NoteRepository repository;

  InitializeDatabaseUseCase(this.repository);

  @override
  Future<Either<Failure, bool>> call(NoParams params) async {
    return await repository.initializeDatabase();
  }
}
