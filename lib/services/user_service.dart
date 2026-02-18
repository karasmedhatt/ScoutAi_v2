import 'package:scoutai/features/auth/domain/entities/user.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/user_model.dart';

class UserService {
  final SupabaseClient _supabase = Supabase.instance.client;

  // Get user profile by ID
  Future<UserModel?> getUserProfile(String userId) async {
    try {
      final response =
          await _supabase.from('users').select().eq('id', userId).single();

      return UserModel.fromJson(response);
    } catch (e) {
      print('Error fetching user profile: $e');
      return null;
    }
  }

  // Get current user's full profile
  Future<UserModel?> getCurrentUserProfile() async {
    final currentUser = _supabase.auth.currentUser;
    if (currentUser == null) return null;

    return getUserProfile(currentUser.id);
  }

  // Update user profile
  Future<bool> updateUserProfile(
      String userId, Map<String, dynamic> updates) async {
    try {
      await _supabase.from('users').update(updates).eq('id', userId);

      return true;
    } catch (e) {
      print('Error updating user profile: $e');
      return false;
    }
  }

  // Search users by name or email
  Future<List<UserModel>> searchUsers(String query) async {
    try {
      final response = await _supabase
          .from('users')
          .select()
          .or('name.ilike.%$query%,email.ilike.%$query%')
          .limit(20);

      return (response as List)
          .map((json) => UserModel.fromJson(json))
          .toList();
    } catch (e) {
      print('Error searching users: $e');
      return [];
    }
  }

  // Get users by role
  Future<List<UserModel>> getUsersByRole(UserRole role) async {
    try {
      final roleString = role.toString().split('.').last;
      final response = await _supabase
          .from('users')
          .select()
          .eq('role', roleString)
          .order('created_at', ascending: false)
          .limit(50);

      return (response as List)
          .map((json) => UserModel.fromJson(json))
          .toList();
    } catch (e) {
      print('Error fetching users by role: $e');
      return [];
    }
  }

  // Increment profile views
  Future<void> incrementProfileViews(String userId) async {
    try {
      await _supabase
          .rpc('increment_profile_views', params: {'user_id': userId});
    } catch (e) {
      print('Error incrementing profile views: $e');
    }
  }
}
