import 'package:equatable/equatable.dart';

/// User Role enum
enum UserRole { player, coach, scout, admin, academy }

/// Pure Domain Entity - User
/// No framework dependencies, no JSON serialization
/// This represents the business domain model
class User extends Equatable {
  final String id;
  final String name;
  final String email;
  final String? phone;
  final String? profileImage;
  final String? coverImage;
  final UserRole role;
  final int experience;

  // Player-specific fields
  final double? height;
  final double? weight;
  final String? position;
  final String? club;
  final int? jerseyNumber;
  final String? country;

  // Professional fields (Coach/Scout/Academy)
  final List<String>? certifications;
  final String? associationId;

  // Profile info
  final String? bio;
  final List<String>? skills;
  final List<String>? achievements;

  // Stats
  final int profileViews;
  final int connectionCount;
  final int postCount;
  final int reelCount;

  const User({
    required this.id,
    required this.name,
    required this.email,
    this.phone,
    this.profileImage,
    this.coverImage,
    required this.role,
    this.experience = 0,
    this.height,
    this.weight,
    this.position,
    this.club,
    this.jerseyNumber,
    this.country,
    this.certifications,
    this.associationId,
    this.bio,
    this.skills,
    this.achievements,
    this.profileViews = 0,
    this.connectionCount = 0,
    this.postCount = 0,
    this.reelCount = 0,
  });

  /// Get role display name
  String get roleDisplayName {
    switch (role) {
      case UserRole.player:
        return 'Player';
      case UserRole.coach:
        return 'Coach';
      case UserRole.scout:
        return 'Scout';
      case UserRole.admin:
        return 'Admin';
      case UserRole.academy:
        return 'Academy';
    }
  }

  /// Get role badge color
  String get roleBadgeColor {
    switch (role) {
      case UserRole.player:
        return '#2196F3'; // Blue
      case UserRole.coach:
        return '#FF9800'; // Orange
      case UserRole.scout:
        return '#9C27B0'; // Purple
      case UserRole.admin:
        return '#F44336'; // Red
      case UserRole.academy:
        return '#4CAF50'; // Green
    }
  }

  @override
  List<Object?> get props => [
        id,
        name,
        email,
        phone,
        profileImage,
        coverImage,
        role,
        experience,
        height,
        weight,
        position,
        club,
        jerseyNumber,
        country,
        certifications,
        associationId,
        bio,
        skills,
        achievements,
        profileViews,
        connectionCount,
        postCount,
        reelCount,
      ];
}
