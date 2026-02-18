import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/user.dart';
import '../repositories/auth_repository.dart';

/// Register Use Case
///
/// Handles the business logic for user registration
class RegisterUseCase implements UseCase<User, RegisterParams> {
  final AuthRepository repository;

  RegisterUseCase(this.repository);

  @override
  Future<Either<Failure, User>> call(RegisterParams params) async {
    return await repository.register(
      name: params.name,
      email: params.email,
      password: params.password,
      role: params.role,
      phone: params.phone,
      experience: params.experience,
      height: params.height,
      weight: params.weight,
      position: params.position,
      club: params.club,
      jerseyNumber: params.jerseyNumber,
      country: params.country,
      certifications: params.certifications,
      associationId: params.associationId,
    );
  }
}

/// Register Parameters
class RegisterParams extends Equatable {
  final String name;
  final String email;
  final String password;
  final UserRole role;
  final String? phone;
  final int? experience;
  final double? height;
  final double? weight;
  final String? position;
  final String? club;
  final int? jerseyNumber;
  final String? country;
  final List<String>? certifications;
  final String? associationId;

  const RegisterParams({
    required this.name,
    required this.email,
    required this.password,
    required this.role,
    this.phone,
    this.experience,
    this.height,
    this.weight,
    this.position,
    this.club,
    this.jerseyNumber,
    this.country,
    this.certifications,
    this.associationId,
  });

  @override
  List<Object?> get props => [
        name,
        email,
        password,
        role,
        phone,
        experience,
        height,
        weight,
        position,
        club,
        jerseyNumber,
        country,
        certifications,
        associationId,
      ];
}
