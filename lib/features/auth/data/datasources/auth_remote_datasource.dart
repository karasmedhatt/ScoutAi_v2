import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/user_model.dart';
import '../../domain/entities/user.dart';

/// Auth Remote Data Source Interface
abstract class AuthRemoteDataSource {
  /// Login with email and password
  Future<UserModel> login({
    required String email,
    required String password,
  });

  /// Register a new user
  Future<UserModel> register({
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
  });

  /// Logout current user
  Future<void> logout();

  /// Get current user
  Future<UserModel> getCurrentUser();

  /// Update user profile
  Future<UserModel> updateProfile({
    required String userId,
    required Map<String, dynamic> updates,
  });

  /// Reset password
  Future<void> resetPassword({required String email});
}

/// Implementation of Auth Remote Data Source using Supabase
class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final SupabaseClient supabase;

  AuthRemoteDataSourceImpl({required this.supabase});

  @override
  Future<UserModel> login({
    required String email,
    required String password,
  }) async {
    try {
      // Sign in with Supabase Auth
      final response = await supabase.auth.signInWithPassword(
        email: email,
        password: password,
      );

      if (response.user == null) {
        throw Exception('Login failed: No user returned');
      }

      // Fetch user profile from database
      final userData = await supabase
          .from('users')
          .select()
          .eq('id', response.user!.id)
          .single();

      // Update last login
      await supabase
          .from('users')
          .update({'last_login_at': DateTime.now().toIso8601String()}).eq(
              'id', response.user!.id);

      return UserModel.fromJson(userData);
    } on AuthException catch (e) {
      throw Exception('Authentication failed: ${e.message}');
    } on PostgrestException catch (e) {
      throw Exception('Database error: ${e.message}');
    } catch (e) {
      throw Exception('Login failed: ${e.toString()}');
    }
  }

  @override
  Future<UserModel> register({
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
      // 1. Create Auth account
      final authResponse = await supabase.auth.signUp(
        email: email,
        password: password,
        data: {
          'name': name,
          'role': role.toString().split('.').last,
        },
      );

      if (authResponse.user == null) {
        throw Exception('Registration failed: No user created');
      }

      final userId = authResponse.user!.id;

      // 2. Prepare user data
      final userData = {
        'id': userId,
        'name': name,
        'email': email,
        'phone': phone,
        'role': role.toString().split('.').last,
        'experience': experience ?? 0,
        'height': height,
        'weight': weight,
        'position': position,
        'club': club,
        'jersey_number': jerseyNumber,
        'country': country,
        'certifications': certifications,
        'association_id': associationId,
        'is_active': role == UserRole.player,
        'is_approved': role == UserRole.player,
        'profile_views': 0,
        'connection_count': 0,
        'post_count': 0,
        'reel_count': 0,
      };

      // 3. Insert into database
      await supabase.from('users').insert(userData);

      // 4. Return UserModel
      return UserModel.fromJson(userData);
    } on AuthException catch (e) {
      throw Exception('Authentication failed: ${e.message}');
    } on PostgrestException catch (e) {
      throw Exception('Database error: ${e.message}');
    } catch (e) {
      throw Exception('Registration failed: ${e.toString()}');
    }
  }

  @override
  Future<void> logout() async {
    try {
      await supabase.auth.signOut();
    } catch (e) {
      throw Exception('Logout failed: ${e.toString()}');
    }
  }

  @override
  Future<UserModel> getCurrentUser() async {
    try {
      final user = supabase.auth.currentUser;
      if (user == null) {
        throw Exception('No user logged in');
      }

      final userData =
          await supabase.from('users').select().eq('id', user.id).single();

      return UserModel.fromJson(userData);
    } on PostgrestException catch (e) {
      throw Exception('Database error: ${e.message}');
    } catch (e) {
      throw Exception('Failed to get current user: ${e.toString()}');
    }
  }

  @override
  Future<UserModel> updateProfile({
    required String userId,
    required Map<String, dynamic> updates,
  }) async {
    try {
      await supabase.from('users').update(updates).eq('id', userId);

      final userData =
          await supabase.from('users').select().eq('id', userId).single();

      return UserModel.fromJson(userData);
    } on PostgrestException catch (e) {
      throw Exception('Database error: ${e.message}');
    } catch (e) {
      throw Exception('Failed to update profile: ${e.toString()}');
    }
  }

  @override
  Future<void> resetPassword({required String email}) async {
    try {
      await supabase.auth.resetPasswordForEmail(email);
    } on AuthException catch (e) {
      throw Exception('Password reset failed: ${e.message}');
    } catch (e) {
      throw Exception('Password reset failed: ${e.toString()}');
    }
  }
}
