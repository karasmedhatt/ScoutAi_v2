import '../features/auth/domain/entities/user.dart';

class UserModel {
  final String id;
  final String name;
  final String email;
  final String? phone;
  final String? profileImage;
  final String? coverImage;
  final UserRole role;
  final int experience;

  final double? height; // in cm
  final double? weight; // in kg
  final String? position;
  final String? club;
  final int? jerseyNumber;
  final String? country;

  // Coach/Scout-specific fields
  final List<String>? certifications;
  final String? associationId;

  // Professional info
  final String? bio;
  final List<String>? skills;
  final List<String>? achievements;

  // Stats
  final int profileViews;
  final int connectionCount;
  final int postCount;
  final int reelCount;

  UserModel({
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

  // Helper method to get role display name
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

  // Helper method to get role badge color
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

  UserModel copyWith({
    String? id,
    String? name,
    String? email,
    String? phone,
    String? profileImage,
    String? coverImage,
    UserRole? role,
    int? experience,
    double? height,
    double? weight,
    String? position,
    String? club,
    int? jerseyNumber,
    String? country,
    List<String>? certifications,
    String? associationId,
    String? bio,
    List<String>? skills,
    List<String>? achievements,
    int? profileViews,
    int? connectionCount,
    int? postCount,
    int? reelCount,
  }) {
    return UserModel(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      profileImage: profileImage ?? this.profileImage,
      coverImage: coverImage ?? this.coverImage,
      role: role ?? this.role,
      experience: experience ?? this.experience,
      height: height ?? this.height,
      weight: weight ?? this.weight,
      position: position ?? this.position,
      club: club ?? this.club,
      jerseyNumber: jerseyNumber ?? this.jerseyNumber,
      country: country ?? this.country,
      certifications: certifications ?? this.certifications,
      associationId: associationId ?? this.associationId,
      bio: bio ?? this.bio,
      skills: skills ?? this.skills,
      achievements: achievements ?? this.achievements,
      profileViews: profileViews ?? this.profileViews,
      connectionCount: connectionCount ?? this.connectionCount,
      postCount: postCount ?? this.postCount,
      reelCount: reelCount ?? this.reelCount,
    );
  }

  // Convert UserModel to JSON for Supabase
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'phone': phone,
      'profile_image': profileImage,
      'cover_image': coverImage,
      'role': role.toString().split('.').last, // 'player', 'coach', 'scout'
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

  // Create UserModel from Supabase JSON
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

  // Helper to convert string to UserRole enum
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
