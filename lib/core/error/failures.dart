import 'package:equatable/equatable.dart';

/// Base class cho tất cả failures trong app
abstract class Failure extends Equatable {
  final String message;

  const Failure(this.message);

  @override
  List<Object> get props => [message];
}

/// Failure khi database operations fail
class DatabaseFailure extends Failure {
  const DatabaseFailure(super.message);
}

/// Failure khi khởi tạo database fail
class InitializationFailure extends Failure {
  const InitializationFailure(super.message);
}
