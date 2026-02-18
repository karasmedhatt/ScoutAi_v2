// repositories/auth_repository.dart
import 'package:scoutai/features/auth/domain/entities/user.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/user_model.dart';

class AuthRepository {
  final SupabaseClient _supabase;

  AuthRepository({required SupabaseClient supabase}) : _supabase = supabase;

  Future<UserModel?> getCurrentUser() async {
    try {
      final user = _supabase.auth.currentUser;
      if (user == null) return null;

      final response =
          await _supabase.from('users').select().eq('id', user.id).single();

      return UserModel.fromJson(response);
    } catch (e) {
      return null;
    }
  }

  Future<UserModel> register({
    required String name,
    required String email,
    required String password,
    required UserRole role,
    int experience = 0,
    String? phone,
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
      // 1. إنشاء حساب Auth
      final AuthResponse authResponse = await _supabase.auth.signUp(
        email: email,
        password: password,
        data: {
          'name': name,
          'role': role.name,
        },
      );

      final userId = authResponse.user!.id;

      // 2. إعداد بيانات المستخدم
      final userData = {
        'id': userId,
        'name': name,
        'email': email,
        'phone': phone,
        'role': role.name,
        'experience': experience,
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
      };

      // 3. إرسال البيانات
      await _supabase.from('users').insert(userData);

      // 4. إرجاع UserModel
      return UserModel.fromJson({
        'id': userId,
        'name': name,
        'email': email,
        'phone': phone,
        'role': role.name,
        'experience': experience,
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
        'created_at': DateTime.now().toIso8601String(),
        'updated_at': DateTime.now().toIso8601String(),
      });
    } on PostgrestException catch (e) {
      throw AuthException(e.message);
    } on AuthException catch (e) {
      throw AuthException(e.message);
    } catch (e) {
      throw AuthException('Registration failed: ${e.toString()}');
    }
  }

  Future<UserModel> login(String email, String password) async {
    try {
      final AuthResponse response = await _supabase.auth.signInWithPassword(
        email: email,
        password: password,
      );

      await _supabase
          .from('users')
          .update({'last_login_at': DateTime.now().toIso8601String()}).eq(
              'id', response.user!.id);

      return await getCurrentUser() as UserModel;
    } on PostgrestException catch (e) {
      throw AuthException(e.message);
    } on AuthException catch (e) {
      throw AuthException(e.message);
    }
  }

  Future<void> logout() async {
    await _supabase.auth.signOut();
  }

  Future<void> updateProfile(UserModel user) async {
    try {
      await _supabase.from('users').update(user.toJson()).eq('id', user.id);
    } catch (e) {
      throw Exception('Failed to update profile: $e');
    }
  }

  Future<void> requestPasswordReset(String email) async {
    await _supabase.auth.resetPasswordForEmail(email);
  }
}

class AuthException implements Exception {
  final String message;

  AuthException(this.message);

  @override
  String toString() => 'AuthException: $message';
}
