import 'package:dartz/dartz.dart';
import '../error/failures.dart';

/// Base interface cho tất cả use cases
/// [Type] là kiểu dữ liệu trả về
/// [Params] là kiểu dữ liệu input parameters
abstract class UseCase<Type, Params> {
  Future<Either<Failure, Type>> call(Params params);
}

/// Class đại diện cho use case không cần parameters
class NoParams {
  const NoParams();
}
