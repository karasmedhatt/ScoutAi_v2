import 'package:scoutai/features/auth/domain/entities/user.dart';
import 'package:supabase_flutter/supabase_flutter.dart' as auth;
import '../models/user_model.dart';

class SupabaseAuthService {
  final auth.SupabaseClient _supabase = auth.Supabase.instance.client;

  // Get current user
  auth.User? get currentUser => _supabase.auth.currentUser;

  // Check if user is logged in
  bool get isLoggedIn => currentUser != null;

  // Sign up with email and password
  Future<Map<String, dynamic>> signUp({
    required String email,
    required String password,
    required String name,
    required UserRole role,
    int? experience,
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
      // 1. إنشاء المستخدم مع إرسال كل البيانات في metadata
      final authResponse = await _supabase.auth.signUp(
        email: email,
        password: password,
        data: {
          'name': name,
          'role': role.toString().split('.').last, // 'player', 'coach', 'scout'
          'experience': experience?.toString() ?? '0',
          // إضافة الحقول الاختيارية فقط لو موجودة
          if (phone != null && phone.isNotEmpty) 'phone': phone,
          if (height != null) 'height': height.toString(),
          if (weight != null) 'weight': weight.toString(),
          if (position != null && position.isNotEmpty) 'position': position,
          if (club != null && club.isNotEmpty) 'club': club,
          if (jerseyNumber != null) 'jersey_number': jerseyNumber.toString(),
          if (country != null && country.isNotEmpty) 'country': country,
          if (certifications != null && certifications.isNotEmpty)
            'certifications': certifications.join(','),
          if (associationId != null && associationId.isNotEmpty)
            'association_id': associationId,
        },
      );

      if (authResponse.user == null) {
        return {
          'success': false,
          'error': 'Failed to create account. Please try again.',
        };
      }

      final userId = authResponse.user!.id;

      await Future.delayed(const Duration(milliseconds: 1000));

      UserModel? userProfile;

      try {
        final userData =
            await _supabase.from('users').select().eq('id', userId).single();

        userProfile = UserModel.fromJson(userData);
        print('✅ User profile loaded from trigger');
      } catch (e) {
        // 4. لو الـ trigger فشل، اعمل INSERT يدوي
        print('⚠️ Trigger failed, creating profile manually: $e');

        try {
          final userModel = UserModel(
            id: userId,
            name: name,
            email: email,
            role: role,
            experience: experience ?? 0,
            phone: phone,
            height: height,
            weight: weight,
            position: position,
            club: club,
            jerseyNumber: jerseyNumber,
            country: country,
            certifications: certifications,
            associationId: associationId,
          );

          // INSERT يدوي
          await _supabase.from('users').insert(userModel.toJson());

          print('✅ User profile created manually');

          // جيب الـ profile اللي اتعمل
          final userData =
              await _supabase.from('users').select().eq('id', userId).single();

          userProfile = UserModel.fromJson(userData);
        } catch (insertError) {
          print('❌ Manual insert failed: $insertError');

          // حاول تمسح الـ auth user لأن الـ profile فشل
          try {
            await _supabase.auth.admin.deleteUser(userId);
          } catch (_) {
            // If delete fails, at least we tried
          }

          return {
            'success': false,
            'error': 'Failed to create user profile. Please try again.',
          };
        }
      }

      return {
        'success': true,
        'user': authResponse.user,
        'userData': userProfile,
      };
    } on auth.AuthException catch (e) {
      return {
        'success': false,
        'error': e.message,
      };
    } catch (e) {
      return {
        'success': false,
        'error': 'An unexpected error occurred: ${e.toString()}',
      };
    }
  }

  // Sign in with email and password
  Future<Map<String, dynamic>> signIn({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _supabase.auth.signInWithPassword(
        email: email,
        password: password,
      );

      if (response.user == null) {
        return {
          'success': false,
          'error': 'Invalid email or password.',
        };
      }

      // جلب بيانات المستخدم من جدول users
      try {
        final userData = await _supabase
            .from('users')
            .select()
            .eq('id', response.user!.id)
            .single();

        return {
          'success': true,
          'user': response.user,
          'userData': UserModel.fromJson(userData),
        };
      } catch (e) {
        return {
          'success': true,
          'user': response.user,
          'warning': 'Signed in but could not load profile',
        };
      }
    } on auth.AuthException catch (e) {
      return {
        'success': false,
        'error': e.message,
      };
    } catch (e) {
      return {
        'success': false,
        'error': 'An unexpected error occurred: ${e.toString()}',
      };
    }
  }

  // Sign in with Google
  Future<Map<String, dynamic>> signInWithGoogle() async {
    try {
      final response = await _supabase.auth.signInWithOAuth(
        auth.OAuthProvider.google,
        redirectTo: 'io.supabase.scoutai://login-callback/',
      );

      return {
        'success': response,
      };
    } catch (e) {
      return {
        'success': false,
        'error': 'Failed to sign in with Google: ${e.toString()}',
      };
    }
  }

  // Sign in with Apple
  Future<Map<String, dynamic>> signInWithApple() async {
    try {
      final response = await _supabase.auth.signInWithOAuth(
        auth.OAuthProvider.apple,
        redirectTo: 'io.supabase.scoutai://login-callback/',
      );

      return {
        'success': response,
      };
    } catch (e) {
      return {
        'success': false,
        'error': 'Failed to sign in with Apple: ${e.toString()}',
      };
    }
  }

  // Get user profile data
  Future<UserModel?> getUserProfile(String userId) async {
    try {
      final userData =
          await _supabase.from('users').select().eq('id', userId).single();

      return UserModel.fromJson(userData);
    } catch (e) {
      print('Error fetching user profile: $e');
      return null;
    }
  }

  // Sign out
  Future<void> signOut() async {
    await _supabase.auth.signOut();
  }

  // Reset password
  Future<Map<String, dynamic>> resetPassword(String email) async {
    try {
      await _supabase.auth.resetPasswordForEmail(email);
      return {
        'success': true,
      };
    } on auth.AuthException catch (e) {
      return {
        'success': false,
        'error': e.message,
      };
    } catch (e) {
      return {
        'success': false,
        'error': 'Failed to send reset email: ${e.toString()}',
      };
    }
  }

  // Listen to auth state changes
  Stream<auth.AuthState> get authStateChanges =>
      _supabase.auth.onAuthStateChange;
}
