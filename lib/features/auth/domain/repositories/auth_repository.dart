import 'package:dartz/dartz.dart';
import '../entities/user.dart';
import '../../../../core/error/failures.dart';

/// Auth Repository Interface (Contract)
///
/// This defines what operations are available for authentication.
/// The actual implementation will be in the data layer.
abstract class AuthRepository {
  /// Login with email and password
  Future<Either<Failure, User>> login({
    required String email,
    required String password,
  });

  /// Register a new user
  Future<Either<Failure, User>> register({
    required String name,
    required String email,
    required String password,
    required UserRole role,
    String? phone,
    int? experience,
    // Player fields
    double? height,
    double? weight,
    String? position,
    String? club,
    int? jerseyNumber,
    String? country,
    // Professional fields
    List<String>? certifications,
    String? associationId,
  });

  /// Logout current user
  Future<Either<Failure, void>> logout();

  /// Get current logged in user
  Future<Either<Failure, User>> getCurrentUser();

  /// Update user profile
  Future<Either<Failure, User>> updateProfile({
    required String userId,
    required Map<String, dynamic> updates,
  });

  /// Reset password
  Future<Either<Failure, void>> resetPassword({
    required String email,
  });
}
