import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_datasource.dart';

/// Implementation of AuthRepository
///
/// This is the bridge between the domain layer and data layer
/// Handles error conversion and data transformation
class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource remoteDataSource;

  AuthRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Either<Failure, User>> login({
    required String email,
    required String password,
  }) async {
    try {
      final userModel = await remoteDataSource.login(
        email: email,
        password: password,
      );
      return Right(userModel);
    } catch (e) {
      return Left(_handleException(e));
    }
  }

  @override
  Future<Either<Failure, User>> register({
    required String name,
    required String email,
    required String password,
    required UserRole role,
    String? phone,
    int? experience,
    double? height,
    double? weight,
    String? position,
    String? club,
    int? jerseyNumber,
    String? country,
    List<String>? certifications,
    String? associationId,
  }) async {
    try {
      final userModel = await remoteDataSource.register(
        name: name,
        email: email,
        password: password,
        role: role,
        phone: phone,
        experience: experience,
        height: height,
        weight: weight,
        position: position,
        club: club,
        jerseyNumber: jerseyNumber,
        country: country,
        certifications: certifications,
        associationId: associationId,
      );
      return Right(userModel);
    } catch (e) {
      return Left(_handleException(e));
    }
  }

  @override
  Future<Either<Failure, void>> logout() async {
    try {
      await remoteDataSource.logout();
      return const Right(null);
    } catch (e) {
      return Left(_handleException(e));
    }
  }

  @override
  Future<Either<Failure, User>> getCurrentUser() async {
    try {
      final userModel = await remoteDataSource.getCurrentUser();
      return Right(userModel);
    } catch (e) {
      return Left(_handleException(e));
    }
  }

  @override
  Future<Either<Failure, User>> updateProfile({
    required String userId,
    required Map<String, dynamic> updates,
  }) async {
    try {
      final userModel = await remoteDataSource.updateProfile(
        userId: userId,
        updates: updates,
      );
      return Right(userModel);
    } catch (e) {
      return Left(_handleException(e));
    }
  }

  @override
  Future<Either<Failure, void>> resetPassword({
    required String email,
  }) async {
    try {
      await remoteDataSource.resetPassword(email: email);
      return const Right(null);
    } catch (e) {
      return Left(_handleException(e));
    }
  }

  /// Handle exceptions and convert to Failures
  Failure _handleException(dynamic exception) {
    final errorMessage = exception.toString();

    if (errorMessage.contains('Authentication failed') ||
        errorMessage.contains('Invalid login credentials') ||
        errorMessage.contains('User not found')) {
      return AuthFailure(errorMessage);
    }

    if (errorMessage.contains('Network') ||
        errorMessage.contains('connection')) {
      return NetworkFailure(errorMessage);
    }

    if (errorMessage.contains('not found') ||
        errorMessage.contains('No user')) {
      return NotFoundFailure(errorMessage);
    }

    if (errorMessage.contains('Permission') ||
        errorMessage.contains('denied')) {
      return PermissionFailure(errorMessage);
    }

    // Default to server failure
    return ServerFailure(errorMessage);
  }
}
