import 'package:dartz/dartz.dart';
import '../error/failures.dart';

/// Base class for all use cases
///
/// Each use case should implement this and define:
/// - T: The return type of the use case
/// - Params: The parameters required by the use case
abstract class UseCase<T, Params> {
  Future<Either<Failure, T>> call(Params params);
}

/// Use case with no parameters
abstract class UseCaseNoParams<T> {
  Future<Either<Failure, T>> call();
}
