import 'package:scoutai/features/auth/domain/entities/user.dart';

/// User Model - Data Layer
///
/// Extends the domain User entity and adds JSON serialization
/// This is the data transfer object (DTO) for API communication
class UserModel extends User {
  const UserModel({
    required super.id,
    required super.name,
    required super.email,
    super.phone,
    super.profileImage,
    super.coverImage,
    required super.role,
    super.experience = 0,
    super.height,
    super.weight,
    super.position,
    super.club,
    super.jerseyNumber,
    super.country,
    super.certifications,
    super.associationId,
    super.bio,
    super.skills,
    super.achievements,
    super.profileViews = 0,
    super.connectionCount = 0,
    super.postCount = 0,
    super.reelCount = 0,
  });

  /// Convert from JSON to UserModel
  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as String,
      name: json['name'] as String,
      email: json['email'] as String,
      phone: json['phone'] as String?,
      profileImage: json['profile_image'] as String?,
      coverImage: json['cover_image'] as String?,
      role: _roleFromString(json['role'] as String),
      experience: json['experience'] as int? ?? 0,
      height: json['height'] != null
          ? (json['height'] is int
              ? (json['height'] as int).toDouble()
              : json['height'] as double?)
          : null,
      weight: json['weight'] != null
          ? (json['weight'] is int
              ? (json['weight'] as int).toDouble()
              : json['weight'] as double?)
          : null,
      position: json['position'] as String?,
      club: json['club'] as String?,
      jerseyNumber: json['jersey_number'] as int?,
      country: json['country'] as String?,
      certifications:
          (json['certifications'] as List<dynamic>?)?.cast<String>(),
      associationId: json['association_id'] as String?,
      bio: json['bio'] as String?,
      skills: (json['skills'] as List<dynamic>?)?.cast<String>(),
      achievements: (json['achievements'] as List<dynamic>?)?.cast<String>(),
      profileViews: json['profile_views'] as int? ?? 0,
      connectionCount: json['connection_count'] as int? ?? 0,
      postCount: json['post_count'] as int? ?? 0,
      reelCount: json['reel_count'] as int? ?? 0,
    );
  }

  /// Convert UserModel to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'phone': phone,
      'profile_image': profileImage,
      'cover_image': coverImage,
      'role': role.toString().split('.').last,
      'experience': experience,
      'height': height,
      'weight': weight,
      'position': position,
      'club': club,
      'jersey_number': jerseyNumber,
      'country': country,
      'certifications': certifications,
      'association_id': associationId,
      'bio': bio,
      'skills': skills,
      'achievements': achievements,
      'profile_views': profileViews,
      'connection_count': connectionCount,
      'post_count': postCount,
      'reel_count': reelCount,
    };
  }

  /// Convert domain User entity to UserModel
  factory UserModel.fromEntity(User user) {
    return UserModel(
      id: user.id,
      name: user.name,
      email: user.email,
      phone: user.phone,
      profileImage: user.profileImage,
      coverImage: user.coverImage,
      role: user.role,
      experience: user.experience,
      height: user.height,
      weight: user.weight,
      position: user.position,
      club: user.club,
      jerseyNumber: user.jerseyNumber,
      country: user.country,
      certifications: user.certifications,
      associationId: user.associationId,
      bio: user.bio,
      skills: user.skills,
      achievements: user.achievements,
      profileViews: user.profileViews,
      connectionCount: user.connectionCount,
      postCount: user.postCount,
      reelCount: user.reelCount,
    );
  }

  /// Helper to convert string to UserRole enum
  static UserRole _roleFromString(String role) {
    switch (role.toLowerCase()) {
      case 'player':
        return UserRole.player;
      case 'coach':
        return UserRole.coach;
      case 'scout':
        return UserRole.scout;
      case 'admin':
        return UserRole.admin;
      case 'academy':
        return UserRole.academy;
      default:
        return UserRole.player;
    }
  }
}
